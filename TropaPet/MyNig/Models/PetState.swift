import CoreGraphics
import Foundation
import SwiftUI

enum Room: String, CaseIterable, Codable, Identifiable {
    case hall
    case kitchen
    case bathroom
    case bedroom
    case gameRoom
    case shop
    case closet
    case lab

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hall: "Hall"
        case .kitchen: "Kitchen"
        case .bathroom: "Bathroom"
        case .bedroom: "Bedroom"
        case .gameRoom: "Game Room"
        case .shop: "Shop"
        case .closet: "Closet"
        case .lab: "Lab"
        }
    }

    var requiredLevel: Int {
        1
    }

    var showsBackButton: Bool {
        switch self {
        case .shop, .closet, .lab:
            true
        case .hall, .kitchen, .bathroom, .bedroom, .gameRoom:
            false
        }
    }

    var next: Room {
        let rooms = Self.allCases
        guard let index = rooms.firstIndex(of: self) else { return .hall }
        return rooms[(index + 1) % rooms.count]
    }

    var previous: Room {
        let rooms = Self.allCases
        guard let index = rooms.firstIndex(of: self) else { return .hall }
        return rooms[(index - 1 + rooms.count) % rooms.count]
    }

    var baseColors: [Color] {
        switch self {
        case .hall:
            [Color(red: 1.0, green: 0.76, blue: 0.54), Color(red: 1.0, green: 0.43, blue: 0.31)]
        case .kitchen:
            [Color(red: 1.0, green: 0.91, blue: 0.52), Color(red: 1.0, green: 0.65, blue: 0.36)]
        case .bathroom:
            [Color(red: 0.74, green: 0.95, blue: 1.0), Color(red: 0.40, green: 0.72, blue: 0.96)]
        case .bedroom:
            [Color(red: 0.83, green: 0.74, blue: 1.0), Color(red: 0.35, green: 0.38, blue: 0.78)]
        case .gameRoom:
            [Color(red: 0.63, green: 0.93, blue: 0.78), Color(red: 0.32, green: 0.69, blue: 0.94)]
        case .shop:
            [Color(red: 1.0, green: 0.83, blue: 0.82), Color(red: 0.94, green: 0.55, blue: 0.63)]
        case .closet:
            [Color(red: 1.0, green: 0.78, blue: 0.92), Color(red: 0.66, green: 0.57, blue: 0.95)]
        case .lab:
            [Color(red: 0.70, green: 0.98, blue: 0.86), Color(red: 0.29, green: 0.77, blue: 0.77)]
        }
    }
}

struct PetState: Codable, Equatable {
    var hunger: Int
    var happiness: Int
    var energy: Int
    var cleanliness: Int
    var health: Int
    var coins: Int
    var gems: Int
    var level: Int
    var xp: Int
    var isSleeping: Bool
    var isFeeding: Bool
    var isChewing: Bool
    var isAnnoyed: Bool
    var selectedAccessoryIds: [String]
    var purchasedItemIds: [String]
    var unlockedThemeIds: [String]
    var selectedThemeId: String
    var inventory: [String: Int]
    var achievementsUnlocked: [String]
    var dailyRewardStreak: Int
    var lastDailyRewardDate: Date?
    var lastSavedDate: Date
    var totalFeedCount: Int
    var totalCleanCount: Int
    var totalMiniGamesPlayed: Int
    var totalCoinsEarned: Int

    init() {
        hunger = 80
        happiness = 80
        energy = 80
        cleanliness = 80
        health = 100
        coins = 100
        gems = 0
        level = 1
        xp = 0
        isSleeping = false
        isFeeding = false
        isChewing = false
        isAnnoyed = false
        selectedAccessoryIds = []
        purchasedItemIds = []
        unlockedThemeIds = ["classic_orange"]
        selectedThemeId = "classic_orange"
        inventory = [
            "burger": 2,
            "water": 2,
            "rice": 1,
            "siomai": 1
        ]
        achievementsUnlocked = []
        dailyRewardStreak = 0
        lastDailyRewardDate = nil
        lastSavedDate = Date()
        totalFeedCount = 0
        totalCleanCount = 0
        totalMiniGamesPlayed = 0
        totalCoinsEarned = 0
    }

    var xpNeeded: Int {
        max(level, 1) * 50
    }

    mutating func clampStats() {
        hunger = hunger.clamped(to: 0...100)
        happiness = happiness.clamped(to: 0...100)
        energy = energy.clamped(to: 0...100)
        cleanliness = cleanliness.clamped(to: 0...100)
        health = health.clamped(to: 0...100)
        coins = max(coins, 0)
        gems = max(gems, 0)
        level = max(level, 1)
        xp = max(xp, 0)
        inventory = inventory.filter { $0.value > 0 }
    }

    enum CodingKeys: String, CodingKey {
        case hunger, happiness, energy, cleanliness, health, coins, gems, level, xp
        case isSleeping, isFeeding, isChewing, isAnnoyed
        case selectedAccessoryIds, purchasedItemIds, unlockedThemeIds, selectedThemeId
        case inventory, foodInventory, achievementsUnlocked
        case dailyRewardStreak, lastDailyRewardDate, lastSavedDate
        case totalFeedCount, totalCleanCount, totalMiniGamesPlayed, totalCoinsEarned
    }

    init(from decoder: Decoder) throws {
        let defaults = PetState()
        let container = try decoder.container(keyedBy: CodingKeys.self)

        hunger = try container.decodeIfPresent(Int.self, forKey: .hunger) ?? defaults.hunger
        happiness = try container.decodeIfPresent(Int.self, forKey: .happiness) ?? defaults.happiness
        energy = try container.decodeIfPresent(Int.self, forKey: .energy) ?? defaults.energy
        cleanliness = try container.decodeIfPresent(Int.self, forKey: .cleanliness) ?? defaults.cleanliness
        health = try container.decodeIfPresent(Int.self, forKey: .health) ?? defaults.health
        coins = try container.decodeIfPresent(Int.self, forKey: .coins) ?? defaults.coins
        gems = try container.decodeIfPresent(Int.self, forKey: .gems) ?? defaults.gems
        level = try container.decodeIfPresent(Int.self, forKey: .level) ?? defaults.level
        xp = try container.decodeIfPresent(Int.self, forKey: .xp) ?? defaults.xp
        isSleeping = try container.decodeIfPresent(Bool.self, forKey: .isSleeping) ?? defaults.isSleeping
        isFeeding = try container.decodeIfPresent(Bool.self, forKey: .isFeeding) ?? false
        isChewing = try container.decodeIfPresent(Bool.self, forKey: .isChewing) ?? false
        isAnnoyed = try container.decodeIfPresent(Bool.self, forKey: .isAnnoyed) ?? false
        selectedAccessoryIds = try container.decodeIfPresent([String].self, forKey: .selectedAccessoryIds) ?? defaults.selectedAccessoryIds
        purchasedItemIds = try container.decodeIfPresent([String].self, forKey: .purchasedItemIds) ?? defaults.purchasedItemIds
        unlockedThemeIds = try container.decodeIfPresent([String].self, forKey: .unlockedThemeIds) ?? defaults.unlockedThemeIds
        selectedThemeId = try container.decodeIfPresent(String.self, forKey: .selectedThemeId) ?? defaults.selectedThemeId
        let savedInventory = try container.decodeIfPresent([String: Int].self, forKey: .inventory)
        let oldInventory = try container.decodeIfPresent([String: Int].self, forKey: .foodInventory)
        inventory = savedInventory ?? oldInventory ?? defaults.inventory
        achievementsUnlocked = try container.decodeIfPresent([String].self, forKey: .achievementsUnlocked) ?? defaults.achievementsUnlocked
        dailyRewardStreak = try container.decodeIfPresent(Int.self, forKey: .dailyRewardStreak) ?? defaults.dailyRewardStreak
        lastDailyRewardDate = try container.decodeIfPresent(Date.self, forKey: .lastDailyRewardDate)
        lastSavedDate = try container.decodeIfPresent(Date.self, forKey: .lastSavedDate) ?? defaults.lastSavedDate
        totalFeedCount = try container.decodeIfPresent(Int.self, forKey: .totalFeedCount) ?? defaults.totalFeedCount
        totalCleanCount = try container.decodeIfPresent(Int.self, forKey: .totalCleanCount) ?? defaults.totalCleanCount
        totalMiniGamesPlayed = try container.decodeIfPresent(Int.self, forKey: .totalMiniGamesPlayed) ?? defaults.totalMiniGamesPlayed
        totalCoinsEarned = try container.decodeIfPresent(Int.self, forKey: .totalCoinsEarned) ?? defaults.totalCoinsEarned
        clampStats()
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(hunger, forKey: .hunger)
        try container.encode(happiness, forKey: .happiness)
        try container.encode(energy, forKey: .energy)
        try container.encode(cleanliness, forKey: .cleanliness)
        try container.encode(health, forKey: .health)
        try container.encode(coins, forKey: .coins)
        try container.encode(gems, forKey: .gems)
        try container.encode(level, forKey: .level)
        try container.encode(xp, forKey: .xp)
        try container.encode(isSleeping, forKey: .isSleeping)
        try container.encode(isFeeding, forKey: .isFeeding)
        try container.encode(isChewing, forKey: .isChewing)
        try container.encode(isAnnoyed, forKey: .isAnnoyed)
        try container.encode(selectedAccessoryIds, forKey: .selectedAccessoryIds)
        try container.encode(purchasedItemIds, forKey: .purchasedItemIds)
        try container.encode(unlockedThemeIds, forKey: .unlockedThemeIds)
        try container.encode(selectedThemeId, forKey: .selectedThemeId)
        try container.encode(inventory, forKey: .inventory)
        try container.encode(achievementsUnlocked, forKey: .achievementsUnlocked)
        try container.encode(dailyRewardStreak, forKey: .dailyRewardStreak)
        try container.encodeIfPresent(lastDailyRewardDate, forKey: .lastDailyRewardDate)
        try container.encode(lastSavedDate, forKey: .lastSavedDate)
        try container.encode(totalFeedCount, forKey: .totalFeedCount)
        try container.encode(totalCleanCount, forKey: .totalCleanCount)
        try container.encode(totalMiniGamesPlayed, forKey: .totalMiniGamesPlayed)
        try container.encode(totalCoinsEarned, forKey: .totalCoinsEarned)
    }
}

struct ReactionImageAdjustment: Codable, Equatable {
    var scale: CGFloat
    var xOffset: CGFloat
    var yOffset: CGFloat

    var cropTop: CGFloat
    var cropBottom: CGFloat
    var cropLeft: CGFloat
    var cropRight: CGFloat

    init(
        scale: CGFloat = 1,
        xOffset: CGFloat = 0,
        yOffset: CGFloat = 0,
        cropTop: CGFloat = 0,
        cropBottom: CGFloat = 0,
        cropLeft: CGFloat = 0,
        cropRight: CGFloat = 0
    ) {
        self.scale = scale
        self.xOffset = xOffset
        self.yOffset = yOffset
        self.cropTop = cropTop
        self.cropBottom = cropBottom
        self.cropLeft = cropLeft
        self.cropRight = cropRight
    }

    enum CodingKeys: String, CodingKey {
        case scale, xOffset, yOffset, cropTop, cropBottom, cropLeft, cropRight
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        scale = try container.decodeIfPresent(CGFloat.self, forKey: .scale) ?? 1
        xOffset = try container.decodeIfPresent(CGFloat.self, forKey: .xOffset) ?? 0
        yOffset = try container.decodeIfPresent(CGFloat.self, forKey: .yOffset) ?? 0
        cropTop = try container.decodeIfPresent(CGFloat.self, forKey: .cropTop) ?? 0
        cropBottom = try container.decodeIfPresent(CGFloat.self, forKey: .cropBottom) ?? 0
        cropLeft = try container.decodeIfPresent(CGFloat.self, forKey: .cropLeft) ?? 0
        cropRight = try container.decodeIfPresent(CGFloat.self, forKey: .cropRight) ?? 0
    }
}

let imageAdjustments: [String: ReactionImageAdjustment] = [
    "normal": .init(),
    "happy": .init(),
    "hungry_sad": .init(),
    "sleepy": .init(),
    "dirty": .init(),
    "annoyed": .init(),
    "eating_open": .init(),
    "chewing": .init(),
    "sleeping": .init(scale: 1.0, xOffset: 7, yOffset: 0, cropLeft: 12)
]

enum ShopCategory: String, CaseIterable, Identifiable {
    case foods = "Foods"
    case items = "Items"
    case themes = "Themes"

    var id: String { rawValue }
}

enum SheetDestination: String, Identifiable {
    case inventory
    case miniGameSelection
    case catchCoins
    case tapTarget
    case dodgeObjects
    case achievements
    case dailyRewards
    case settings
    case help
    case debugAlignment

    var id: String { rawValue }
}

struct GameAlert: Identifiable {
    let id = UUID()
    let message: String
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
