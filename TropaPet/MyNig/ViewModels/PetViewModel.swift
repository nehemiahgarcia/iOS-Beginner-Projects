import Combine
import Foundation
import SwiftUI

enum CleaningTool: String, Identifiable {
    case soap
    case towel

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .soap: "🧼"
        case .towel: "🧽"
        }
    }
}

@MainActor
final class PetViewModel: ObservableObject {
    @Published private(set) var state: PetState
    @Published private(set) var reactionAdjustments: [String: ReactionImageAdjustment]
    @Published var currentRoom: Room = .hall
    @Published var previousRoom: Room?
    @Published var activeShopCategory: ShopCategory = .foods
    @Published var presentedSheet: SheetDestination?
    @Published var alert: GameAlert?
    @Published var bannerText: String?
    @Published var floatingCoinText: String?
    @Published var floatingStatsText: String?
    @Published var petBubbleText: String?
    @Published var isHappyFlash = false
    @Published var showCleaningBubbles = false
    @Published var isShowering = false
    @Published var isWet = false

    @Published var currentlyDraggingFood: FoodItem?
    @Published var dragLocation: CGPoint = .zero
    @Published var isFoodNearMouth = false
    @Published private(set) var mouthDropZone: CGRect = .zero
    @Published private(set) var petInteractionZone: CGRect = .zero

    @Published var activeCleaningTool: CleaningTool?
    @Published var toolDragLocation: CGPoint = .zero
    @Published var isDraggingBall = false
    @Published var ballDragLocation: CGPoint = .zero

    private let petStateKey = "tropa_pet_state_v2"
    private let legacyPetStateKey = "my_nig_pet_state_v1"
    private let adjustmentKey = "tropa_pet_reaction_adjustments_v2"
    private let legacyAdjustmentKey = "my_nig_reaction_adjustments_v1"
    private var rapidTapDates: [Date] = []
    private var lastSoapCleanDate = Date.distantPast
    private var didSoapCleanThisDrag = false
    private var roomHistory: [Room] = []

    init() {
        state = Self.loadPetState(primaryKey: petStateKey, legacyKey: legacyPetStateKey)
        reactionAdjustments = Self.loadAdjustments(primaryKey: adjustmentKey, legacyKey: legacyAdjustmentKey)
        applyOfflineDecay()
        evaluateAchievementsAndSave()
    }

    var currentImageName: String {
        if state.isSleeping { return "sleeping" }
        if state.isChewing { return "chewing" }
        if state.isFeeding || isFoodNearMouth { return "eating_open" }
        if state.cleanliness < 25 { return "dirty" }
        if state.hunger < 25 || state.health < 25 { return "hungry_sad" }
        if state.energy < 25 { return "sleepy" }
        if state.isAnnoyed { return "annoyed" }
        if isHappyFlash || state.happiness > 84 { return "happy" }
        return "normal"
    }

    var selectedTheme: ThemeItem {
        ThemeCatalog.item(for: state.selectedThemeId)
    }

    var canClaimDailyReward: Bool {
        guard let lastDailyRewardDate = state.lastDailyRewardDate else { return true }
        return !Calendar.current.isDateInToday(lastDailyRewardDate)
    }

    var canPlayMiniGames: Bool {
        !state.isSleeping && state.energy >= 10 && state.health > 10
    }

    var inventoryEntries: [(food: FoodItem, count: Int)] {
        FoodCatalog.all.compactMap { food in
            let count = state.inventory[food.id, default: 0]
            return count > 0 ? (food, count) : nil
        }
    }

    func saveAll() {
        saveState()
        saveAdjustments()
    }

    func isRoomLocked(_ room: Room) -> Bool {
        false
    }

    func goToNextRoom() {
        go(to: currentRoom.next)
    }

    func goToPreviousRoom() {
        go(to: currentRoom.previous)
    }

    func go(to room: Room) {
        setRoom(room, recordHistory: true)
    }

    func goBack() {
        while let destination = roomHistory.popLast() {
            guard destination != currentRoom else { continue }
            setRoom(destination, recordHistory: false)
            return
        }

        if currentRoom != .hall {
            setRoom(.hall, recordHistory: false)
        }
    }

    func syncMusicForCurrentState() {
        guard SoundManager.shared.musicEnabled else {
            SoundManager.shared.stopMusic()
            return
        }

        if state.isSleeping {
            SoundManager.shared.stopMusic()
        } else {
            SoundManager.shared.playMusic(named: "bg_main.mp3")
        }
    }

    private func setRoom(_ room: Room, recordHistory: Bool) {
        guard room != currentRoom else { return }

        if recordHistory {
            if roomHistory.last != currentRoom {
                roomHistory.append(currentRoom)
            }
            if roomHistory.count > 12 {
                roomHistory.removeFirst(roomHistory.count - 12)
            }
        }

        previousRoom = currentRoom
        currentRoom = room
        cancelFoodDrag()
        finishToolDrag()
        SoundManager.playTransition()
    }

    func updateInteractionZones(stageFrame: CGRect) {
        guard stageFrame.width > 10, stageFrame.height > 10 else { return }

        let petCenter = CGPoint(x: stageFrame.midX, y: stageFrame.minY + stageFrame.height * 0.50)
        let newMouth = CGRect(
            x: petCenter.x - 60,
            y: petCenter.y + 20,
            width: 120,
            height: 90
        )
        let newPet = CGRect(
            x: petCenter.x - min(150, stageFrame.width * 0.34),
            y: petCenter.y - min(150, stageFrame.height * 0.28),
            width: min(300, stageFrame.width * 0.68),
            height: min(300, stageFrame.height * 0.60)
        )

        if mouthDropZone != newMouth { mouthDropZone = newMouth }
        if petInteractionZone != newPet { petInteractionZone = newPet }
    }

    func handleTimerTick() {
        applyStateChange { pet in
            pet.hunger -= pet.isSleeping ? 1 : 2
            pet.happiness -= pet.isSleeping ? 0 : 1
            pet.cleanliness -= pet.isSleeping ? 0 : 2
            pet.energy += pet.isSleeping ? 5 : -1

            if pet.hunger < 20 {
                pet.health -= 1
            }

            if pet.cleanliness < 20 {
                pet.happiness -= 1
            }

            if pet.health < 30 {
                pet.happiness -= 1
            }
        }
    }

    func showAlert(_ message: String) {
        alert = GameAlert(message: message)
    }

    func showPlaceholder(_ featureName: String) {
        showPetToast("\(featureName) soon")
    }

    func petTapped() {
        if state.isSleeping {
            toggleSleep()
            return
        }

        let now = Date()
        rapidTapDates.append(now)
        rapidTapDates = rapidTapDates.filter { now.timeIntervalSince($0) < 1.4 }

        guard rapidTapDates.count >= 5 else {
            showPetToast(["Hi!", "Kumusta?", "Tropa!"].randomElement() ?? "Hi!")
            return
        }
        rapidTapDates.removeAll()

        applyStateChange { pet in
            pet.isAnnoyed = true
            pet.happiness -= 3
        }
        showPetToast(["Tama na!", "Ano ba?"].randomElement() ?? "Tama na!")

        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            await MainActor.run {
                self?.applyStateChange { pet in
                    pet.isAnnoyed = false
                }
            }
        }
    }

    @discardableResult
    func beginFoodDrag(_ food: FoodItem, at location: CGPoint) -> Bool {
        guard !state.isSleeping else {
            showPetToast("Wake me first")
            return false
        }

        guard state.inventory[food.id, default: 0] > 0 else {
            showPetToast("No more \(food.name)")
            return false
        }

        guard !state.isChewing else { return false }
        currentlyDraggingFood = food
        dragLocation = location
        isFoodNearMouth = false
        return true
    }

    func updateFoodDrag(location: CGPoint) {
        guard currentlyDraggingFood != nil else { return }
        dragLocation = location

        let near = mouthDropZone.insetBy(dx: -18, dy: -18).contains(location)
        guard near != isFoodNearMouth else { return }
        isFoodNearMouth = near
        setTransientFeeding(near)
    }

    func endFoodDrag(_ food: FoodItem, at location: CGPoint) {
        guard currentlyDraggingFood?.id == food.id else {
            cancelFoodDrag()
            return
        }

        if mouthDropZone.contains(location) {
            feed(food)
        } else {
            cancelFoodDrag()
        }
    }

    func cancelFoodDrag() {
        currentlyDraggingFood = nil
        dragLocation = .zero
        isFoodNearMouth = false
        if state.isFeeding && !state.isChewing {
            setTransientFeeding(false)
        }
    }

    func feed(_ food: FoodItem) {
        guard !state.isSleeping else {
            cancelFoodDrag()
            showPetToast("Wake me first")
            return
        }

        guard state.inventory[food.id, default: 0] > 0 else {
            cancelFoodDrag()
            showPetToast("No more \(food.name)")
            return
        }

        guard !state.isChewing else { return }

        let summary = food.floatingEffectSummary
        cancelFoodDrag()
        SoundManager.playEat()

        applyStateChange { pet in
            pet.inventory[food.id, default: 0] -= 1
            if pet.inventory[food.id, default: 0] <= 0 {
                pet.inventory.removeValue(forKey: food.id)
            }

            pet.hunger += food.hungerEffect
            pet.happiness += food.happinessEffect
            pet.health += food.healthEffect
            pet.energy += food.energyEffect
            pet.cleanliness += food.cleanlinessEffect
            pet.xp += 3
            pet.totalFeedCount += 1
            pet.isSleeping = false
            pet.isFeeding = false
            pet.isChewing = true
            pet.isAnnoyed = false
        }

        showFloatingStats(summary)
        showPetToast(["Yum!", "Sarap!", "Isa pa!"].randomElement() ?? "Yum!")
        SoundManager.playChew()

        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 800_000_000)
            await MainActor.run {
                self?.applyStateChange { pet in
                    pet.isChewing = false
                }
                self?.showHappyBriefly(duration: 1.0)
                SoundManager.playHappy()
            }
        }
    }

    func buyFood(_ food: FoodItem) {
        guard state.coins >= food.price else {
            showPetToast("Not enough coins")
            return
        }

        applyStateChange { pet in
            pet.coins -= food.price
            pet.inventory[food.id, default: 0] += 1
        }
        showPetToast("Bought \(food.name)")
        SoundManager.playBuy()
    }

    func beginToolDrag(_ tool: CleaningTool, at location: CGPoint) {
        guard !state.isSleeping else {
            showPetToast("Wake me first")
            return
        }
        activeCleaningTool = tool
        toolDragLocation = location
        didSoapCleanThisDrag = false
        if tool == .soap {
            SoundManager.playBubble()
        }
    }

    func updateToolDrag(location: CGPoint) {
        guard activeCleaningTool != nil else { return }
        toolDragLocation = location

        if activeCleaningTool == .soap, petInteractionZone.contains(location) {
            showCleaningBubbles = true
            let now = Date()
            guard now.timeIntervalSince(lastSoapCleanDate) > 0.38 else { return }
            lastSoapCleanDate = now
            didSoapCleanThisDrag = true
            SoundManager.playBubble()
            applyStateChange { pet in
                pet.cleanliness += 4
                pet.happiness += 1
                pet.xp += 1
            }
            showPetToast(["Fresh na!", "Okay na, ang linis!"].randomElement() ?? "Fresh na!", duration: 0.9)
        }
    }

    func finishToolDrag() {
        if activeCleaningTool == .soap, didSoapCleanThisDrag {
            applyStateChange { pet in
                pet.totalCleanCount += 1
            }
            showHappyBriefly(duration: 1.0)
        }

        if activeCleaningTool == .towel, petInteractionZone.contains(toolDragLocation) {
            useTowel()
        }

        activeCleaningTool = nil
        toolDragLocation = .zero
        didSoapCleanThisDrag = false

        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 600_000_000)
            await MainActor.run {
                if self?.isShowering == false {
                    self?.showCleaningBubbles = false
                }
            }
        }
    }

    func cleanWithSoap() {
        startCleaningAnimation()
        SoundManager.playBubble()
        applyStateChange { pet in
            pet.cleanliness += 15
            pet.happiness += 2
            pet.xp += 2
            pet.totalCleanCount += 1
        }
        showPetToast("Fresh na!")
        showHappyBriefly()
    }

    func takeShower() {
        guard !state.isSleeping else {
            showPetToast("Wake me first")
            return
        }

        isShowering = true
        isWet = true
        showCleaningBubbles = true
        SoundManager.playShower()
        applyStateChange { pet in
            pet.cleanliness += 30
            pet.happiness += 5
            pet.xp += 3
            pet.totalCleanCount += 1
        }
        showPetToast("Okay na, ang linis!")
        showHappyBriefly()

        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            await MainActor.run {
                self?.isShowering = false
                self?.showCleaningBubbles = false
            }
        }
    }

    func useTowel() {
        guard !state.isSleeping else {
            showPetToast("Wake me first")
            return
        }

        isWet = false
        showCleaningBubbles = false
        SoundManager.playBubble()
        applyStateChange { pet in
            if pet.cleanliness > 70 {
                pet.happiness += 3
            } else {
                pet.cleanliness += 5
            }
            pet.totalCleanCount += 1
        }
        showPetToast("Fresh na!")
        showHappyBriefly()
    }

    func toggleSleep() {
        let willSleep = !state.isSleeping
        applyStateChange { pet in
            pet.isSleeping = willSleep
            pet.isFeeding = false
            pet.isChewing = false
            pet.isAnnoyed = false
        }
        cancelFoodDrag()
        finishToolDrag()

        if willSleep {
            showPetToast(["Zzz...", "Good night!"].randomElement() ?? "Zzz...")
            SoundManager.playSleep()
            SoundManager.shared.stopMusic()
        } else {
            showPetToast("Good morning!")
            syncMusicForCurrentState()
        }
    }

    func beginBallDrag(at location: CGPoint) {
        guard !state.isSleeping else {
            showPetToast("Wake me first")
            return
        }
        isDraggingBall = true
        ballDragLocation = location
    }

    func updateBallDrag(location: CGPoint) {
        guard isDraggingBall else { return }
        ballDragLocation = location
    }

    func endBallDrag(at location: CGPoint) {
        let hitPet = petInteractionZone.insetBy(dx: -35, dy: -35).contains(location)
        isDraggingBall = false
        ballDragLocation = .zero
        if hitPet {
            playBall()
        }
    }

    func playBall() {
        guard !state.isSleeping else {
            showPetToast("Wake me first")
            return
        }

        if state.energy < 8 {
            showPetToast("Antok pa")
        }

        applyStateChange { pet in
            pet.happiness += state.energy < 8 ? 2 : 7
            pet.energy -= state.energy < 8 ? 1 : 4
            pet.cleanliness -= 3
            pet.xp += state.energy < 8 ? 1 : 3
        }
        showPetToast(["Nice!", "Again!", "Galing!"].randomElement() ?? "Nice!")
        showHappyBriefly()
        SoundManager.playHappy()
    }

    func buyShopItem(_ item: ShopItem) {
        guard !state.purchasedItemIds.contains(item.id) else {
            showPetToast("Already owned")
            return
        }

        guard state.coins >= item.price else {
            showPetToast("Not enough coins")
            return
        }

        applyStateChange { pet in
            pet.coins -= item.price
            pet.purchasedItemIds.append(item.id)
        }
        showPetToast("Bought \(item.name)")
        SoundManager.playBuy()
    }

    func toggleAccessory(_ item: ShopItem) {
        guard item.isAccessory else { return }
        guard state.purchasedItemIds.contains(item.id) else {
            showPetToast("Buy \(item.name) first")
            return
        }

        applyStateChange { pet in
            if pet.selectedAccessoryIds.contains(item.id) {
                pet.selectedAccessoryIds.removeAll { $0 == item.id }
            } else {
                pet.selectedAccessoryIds.append(item.id)
            }
        }
        SoundManager.playEquip()
    }

    func clearAccessories() {
        let hadAccessories = !state.selectedAccessoryIds.isEmpty
        applyStateChange { pet in
            pet.selectedAccessoryIds.removeAll()
        }
        if hadAccessories {
            showPetToast("Accessories cleared")
            SoundManager.playEquip()
        }
    }

    func buyOrSelectTheme(_ theme: ThemeItem) {
        if state.unlockedThemeIds.contains(theme.id) {
            applyStateChange { pet in
                pet.selectedThemeId = theme.id
            }
            showPetToast("Theme selected")
            SoundManager.playEquip()
            return
        }

        guard state.coins >= theme.price else {
            showPetToast("Not enough coins")
            return
        }

        applyStateChange { pet in
            pet.coins -= theme.price
            pet.unlockedThemeIds.append(theme.id)
            pet.selectedThemeId = theme.id
        }
        showPetToast("Unlocked \(theme.name)")
        SoundManager.playBuy()
    }

    func usePotion(_ potion: PotionItem) {
        guard state.coins >= potion.price else {
            showPetToast("Not enough coins")
            return
        }

        applyStateChange { pet in
            pet.coins -= potion.price

            switch potion.id {
            case "health":
                pet.health += 30
            case "energy":
                pet.energy += 30
            case "happy":
                pet.happiness += 30
            case "clean":
                pet.cleanliness += 30
            case "hunger":
                pet.hunger += 30
            case "max":
                pet.health += 30
                pet.energy += 30
                pet.happiness += 30
                pet.cleanliness += 30
                pet.hunger += 30
            default:
                break
            }
            pet.xp += 4
        }
        showHappyBriefly()
        showPetToast("Used \(potion.name)")
        SoundManager.playBuy()
    }

    func applyMiniGameReward(coins: Int, happiness: Int, energyCost: Int, cleanlinessCost: Int, xp: Int) {
        guard !state.isSleeping else {
            showPetToast("Wake me first")
            return
        }

        let tired = state.energy < 10
        let rewardCoins = tired ? max(1, coins / 2) : coins
        let rewardXP = tired ? max(1, xp / 2) : xp

        applyStateChange { pet in
            pet.coins += rewardCoins
            pet.happiness += tired ? max(1, happiness / 2) : happiness
            pet.energy -= tired ? max(1, energyCost / 2) : energyCost
            pet.cleanliness -= cleanlinessCost
            pet.xp += rewardXP
            pet.totalMiniGamesPlayed += 1
            pet.totalCoinsEarned += rewardCoins
        }
        showFloatingCoins(rewardCoins)
        showFloatingStats("+\(rewardXP) XP")
        showHappyBriefly()
        showPetToast(tired ? "Tired bonus" : "Galing!")
        SoundManager.playCoin()
    }

    func claimDailyReward() {
        guard canClaimDailyReward else {
            showPetToast("Already claimed")
            return
        }

        let calendar = Calendar.current
        let now = Date()
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now) ?? now
        let keepsStreak = state.lastDailyRewardDate.map { calendar.isDate($0, inSameDayAs: yesterday) } ?? false
        let nextStreak = keepsStreak ? state.dailyRewardStreak + 1 : 1
        let reward = min(20 + nextStreak * 5, 100)

        applyStateChange { pet in
            pet.dailyRewardStreak = nextStreak
            pet.lastDailyRewardDate = now
            pet.coins += reward
            pet.totalCoinsEarned += reward
        }
        showFloatingCoins(reward)
        showPetToast("+\(reward) coins")
        SoundManager.playCoin()
    }

    func evaluateAchievementsAndSave() {
        applyStateChange { _ in }
    }

    func resetProgress() {
        state = PetState()
        saveState()
        showAlert("Progress reset.")
    }

    func adjustment(for imageName: String) -> ReactionImageAdjustment {
        reactionAdjustments[imageName] ?? imageAdjustments[imageName] ?? .init()
    }

    func setAdjustment(
        for imageName: String,
        scale: CGFloat? = nil,
        xOffset: CGFloat? = nil,
        yOffset: CGFloat? = nil,
        cropTop: CGFloat? = nil,
        cropBottom: CGFloat? = nil,
        cropLeft: CGFloat? = nil,
        cropRight: CGFloat? = nil
    ) {
        var current = adjustment(for: imageName)
        if let scale { current.scale = scale }
        if let xOffset { current.xOffset = xOffset }
        if let yOffset { current.yOffset = yOffset }
        if let cropTop { current.cropTop = cropTop }
        if let cropBottom { current.cropBottom = cropBottom }
        if let cropLeft { current.cropLeft = cropLeft }
        if let cropRight { current.cropRight = cropRight }
        reactionAdjustments[imageName] = current
        saveAdjustments()
    }

    func resetAdjustment(for imageName: String) {
        reactionAdjustments[imageName] = imageAdjustments[imageName] ?? .init()
        saveAdjustments()
    }

    private func setTransientFeeding(_ isFeeding: Bool) {
        var updated = state
        updated.isFeeding = isFeeding
        state = updated
    }

    private func applyStateChange(_ changes: (inout PetState) -> Void) {
        var updated = state
        changes(&updated)
        updated.clampStats()

        var didLevelUp = false
        while updated.xp >= updated.xpNeeded {
            updated.xp -= updated.xpNeeded
            updated.level += 1
            updated.coins += 25
            updated.happiness += 10
            applyLevelUnlocks(to: &updated)
            didLevelUp = true
        }

        let newlyUnlocked = newlyUnlockedAchievements(for: updated)
        for achievement in newlyUnlocked {
            updated.achievementsUnlocked.append(achievement.id)
            updated.coins += achievement.rewardCoins
        }

        updated.clampStats()
        updated.lastSavedDate = Date()
        state = updated
        saveState()

        if didLevelUp {
            SoundManager.playLevelUp()
            showHappyBriefly()
            showBanner("Level Up! Level \(updated.level)")
        } else if let achievement = newlyUnlocked.first {
            SoundManager.playAchievement()
            showBanner("Achievement: \(achievement.title) +\(achievement.rewardCoins)")
        }
    }

    private func applyOfflineDecay() {
        let elapsedMinutes = max(0, Int(Date().timeIntervalSince(state.lastSavedDate) / 60))
        guard elapsedMinutes > 0 else {
            saveState()
            return
        }

        var updated = state
        let cappedMinutes = min(elapsedMinutes, 60 * 24 * 30)

        for minute in 0..<cappedMinutes {
            updated.hunger -= updated.isSleeping ? 1 : 2
            updated.happiness -= updated.isSleeping ? 0 : 1
            updated.cleanliness -= updated.isSleeping ? 0 : 2
            updated.energy += updated.isSleeping ? 3 : -1

            if updated.hunger < 20 && minute % 3 == 0 {
                updated.health -= 1
            }

            if updated.cleanliness < 20 {
                updated.happiness -= 1
            }

            updated.clampStats()
        }

        updated.lastSavedDate = Date()
        updated.isFeeding = false
        updated.isChewing = false
        updated.isAnnoyed = false
        state = updated
        saveState()
    }

    private func applyLevelUnlocks(to pet: inout PetState) {
        if pet.level >= 6 && !pet.unlockedThemeIds.contains("rainbow_room") {
            pet.unlockedThemeIds.append("rainbow_room")
        }
    }

    private func newlyUnlockedAchievements(for pet: PetState) -> [Achievement] {
        AchievementCatalog.all.filter { achievement in
            guard !pet.achievementsUnlocked.contains(achievement.id) else { return false }

            switch achievement.id {
            case "first_meal":
                return pet.totalFeedCount >= 1
            case "clean_freak":
                return pet.totalCleanCount >= 10
            case "gamer":
                return pet.totalMiniGamesPlayed >= 5
            case "rich_pet":
                return pet.coins >= 500
            case "level_5":
                return pet.level >= 5
            case "healthy_buddy":
                return pet.health >= 100 && pet.hunger > 80
            case "full_energy":
                return pet.energy >= 100
            case "collector":
                return pet.purchasedItemIds.count >= 5
            default:
                return false
            }
        }
    }

    private func startCleaningAnimation() {
        showCleaningBubbles = true
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            await MainActor.run {
                if self?.isShowering == false {
                    self?.showCleaningBubbles = false
                }
            }
        }
    }

    private func showHappyBriefly(duration: Double = 1.4) {
        isHappyFlash = true
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            await MainActor.run {
                self?.isHappyFlash = false
            }
        }
    }

    private func showFloatingCoins(_ coins: Int) {
        floatingCoinText = "+\(coins)"
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_300_000_000)
            await MainActor.run {
                self?.floatingCoinText = nil
            }
        }
    }

    private func showFloatingStats(_ text: String) {
        floatingStatsText = text
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            await MainActor.run {
                if self?.floatingStatsText == text {
                    self?.floatingStatsText = nil
                }
            }
        }
    }

    private func showPetToast(_ text: String, duration: Double = 1.5) {
        petBubbleText = text
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            await MainActor.run {
                if self?.petBubbleText == text {
                    self?.petBubbleText = nil
                }
            }
        }
    }

    private func showBanner(_ text: String) {
        bannerText = text
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            await MainActor.run {
                if self?.bannerText == text {
                    self?.bannerText = nil
                }
            }
        }
    }

    private func persistableState() -> PetState {
        var saved = state
        saved.isFeeding = false
        saved.isChewing = false
        saved.isAnnoyed = false
        saved.clampStats()
        return saved
    }

    private func saveState() {
        guard let data = try? JSONEncoder().encode(persistableState()) else { return }
        UserDefaults.standard.set(data, forKey: petStateKey)
    }

    private func saveAdjustments() {
        guard let data = try? JSONEncoder().encode(reactionAdjustments) else { return }
        UserDefaults.standard.set(data, forKey: adjustmentKey)
    }

    private static func loadPetState(primaryKey: String, legacyKey: String) -> PetState {
        for key in [primaryKey, legacyKey] {
            guard let data = UserDefaults.standard.data(forKey: key),
                  var saved = try? JSONDecoder().decode(PetState.self, from: data) else {
                continue
            }
            saved.isFeeding = false
            saved.isChewing = false
            saved.isAnnoyed = false
            saved.clampStats()
            return saved
        }
        return PetState()
    }

    private static func loadAdjustments(primaryKey: String, legacyKey: String) -> [String: ReactionImageAdjustment] {
        for key in [primaryKey, legacyKey] {
            guard let data = UserDefaults.standard.data(forKey: key),
                  let saved = try? JSONDecoder().decode([String: ReactionImageAdjustment].self, from: data) else {
                continue
            }
            return imageAdjustments.merging(saved) { _, saved in saved }
        }
        return imageAdjustments
    }
}
