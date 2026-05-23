import SwiftUI

private enum ShopPalette {
    static let card = Color.white.opacity(0.94)
    static let panel = Color.white.opacity(0.42)
    static let text = Color(red: 0.17, green: 0.13, blue: 0.22)
    static let secondary = Color(red: 0.42, green: 0.38, blue: 0.48)
    static let price = Color(red: 0.86, green: 0.48, blue: 0.13)
    static let buy = Color(red: 0.20, green: 0.67, blue: 0.39)
    static let selected = Color(red: 0.49, green: 0.32, blue: 0.88)
    static let neutral = Color(red: 0.46, green: 0.48, blue: 0.56)
    static let accent = Color(red: 0.56, green: 0.36, blue: 0.94)
}

struct ShopView: View {
    @ObservedObject var viewModel: PetViewModel

    var body: some View {
        VStack(spacing: 12) {
            Picker("Category", selection: $viewModel.activeShopCategory) {
                ForEach(ShopCategory.allCases) { category in
                    Text(category.rawValue).tag(category)
                }
            }
            .pickerStyle(.segmented)
            .tint(ShopPalette.accent)
            .padding(.horizontal, 14)
            .padding(.top, 14)

            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 138), spacing: 12)], spacing: 12) {
                    switch viewModel.activeShopCategory {
                    case .foods:
                        ForEach(FoodCatalog.all) { food in
                            ShopFoodCard(viewModel: viewModel, food: food)
                        }
                    case .items:
                        ForEach(ItemCatalog.all) { item in
                            ShopItemCard(viewModel: viewModel, item: item)
                        }
                    case .themes:
                        ForEach(ThemeCatalog.all) { theme in
                            ThemeCard(viewModel: viewModel, theme: theme)
                        }
                    }
                }
                .padding(14)
                .padding(.bottom, 118)
            }
        }
        .background(ShopPalette.panel, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(.white.opacity(0.42), lineWidth: 1)
        }
        .padding(.horizontal, 14)
        .padding(.top, 14)
    }
}

struct ShopFoodCard: View {
    @ObservedObject var viewModel: PetViewModel
    let food: FoodItem

    var body: some View {
        VStack(spacing: 8) {
            FoodIconView(food: food, size: 58)
            Text(food.name)
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(ShopPalette.text)
                .lineLimit(1)
            Text(food.effectSummary)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(ShopPalette.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(minHeight: 26)
            Text("🪙 \(food.price)")
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(ShopPalette.price)
            Button("Buy") {
                viewModel.buyFood(food)
            }
            .buttonStyle(.plain)
            .font(.system(size: 13, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(ShopPalette.buy.gradient, in: Capsule())
        }
        .shopCard()
    }
}

struct ShopItemCard: View {
    @ObservedObject var viewModel: PetViewModel
    let item: ShopItem

    private var owned: Bool {
        viewModel.state.purchasedItemIds.contains(item.id)
    }

    var body: some View {
        VStack(spacing: 8) {
            Text(item.emoji)
                .font(.system(size: 42))
            Text(item.name)
                .font(.system(size: 15, weight: .black, design: .rounded))
                .foregroundStyle(ShopPalette.text)
                .lineLimit(1)
            Text(item.isAccessory ? "Accessory" : "Utility")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(ShopPalette.secondary)
            Text("🪙 \(item.price)")
                .font(.system(size: 13, weight: .black, design: .rounded))
                .foregroundStyle(ShopPalette.price)
            Button(owned ? "Owned" : "Buy") {
                viewModel.buyShopItem(item)
            }
            .buttonStyle(.plain)
            .font(.system(size: 13, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background((owned ? ShopPalette.selected : ShopPalette.buy).gradient, in: Capsule())
        }
        .shopCard()
    }
}

struct ThemeCard: View {
    @ObservedObject var viewModel: PetViewModel
    let theme: ThemeItem

    private var unlocked: Bool {
        viewModel.state.unlockedThemeIds.contains(theme.id)
    }

    private var selected: Bool {
        viewModel.state.selectedThemeId == theme.id
    }

    var body: some View {
        VStack(spacing: 9) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(LinearGradient(colors: theme.swiftUIColors, startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(height: 58)
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(.black.opacity(0.4), lineWidth: 2)
                }
            Text(theme.name)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(ShopPalette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(unlocked ? "Unlocked" : "🪙 \(theme.price)")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(unlocked ? ShopPalette.secondary : ShopPalette.price)
            Button(selected ? "Selected" : unlocked ? "Select" : "Buy") {
                viewModel.buyOrSelectTheme(theme)
            }
            .buttonStyle(.plain)
            .font(.system(size: 13, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background((selected ? ShopPalette.selected : unlocked ? Color.blue : ShopPalette.buy).gradient, in: Capsule())
        }
        .shopCard()
    }
}

struct ClosetView: View {
    @ObservedObject var viewModel: PetViewModel

    private var accessories: [ShopItem] {
        ItemCatalog.all.filter(\.isAccessory)
    }

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                ClosetRoomBackdropView()
                ZStack {
                    PetImageView(
                        imageName: viewModel.currentImageName,
                        adjustment: viewModel.adjustment(for: viewModel.currentImageName),
                        isSleeping: viewModel.state.isSleeping,
                        onTap: viewModel.petTapped
                    )
                    AccessoryOverlayView(selectedIds: viewModel.state.selectedAccessoryIds)
                }
                .scaleEffect(0.75)
            }
            .frame(height: 230)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(.white.opacity(0.35), lineWidth: 1) }
            .padding(.horizontal, 14)
            .padding(.top, 14)

            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 12)], spacing: 12) {
                    ForEach(accessories) { item in
                        AccessoryCard(viewModel: viewModel, item: item)
                    }
                }
                .padding(14)
                .padding(.bottom, 118)
            }
        }
    }
}

struct AccessoryCard: View {
    @ObservedObject var viewModel: PetViewModel
    let item: ShopItem

    private var owned: Bool {
        viewModel.state.purchasedItemIds.contains(item.id)
    }

    private var equipped: Bool {
        viewModel.state.selectedAccessoryIds.contains(item.id)
    }

    var body: some View {
        VStack(spacing: 8) {
            Text(item.emoji)
                .font(.system(size: 42))
            Text(item.name)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(ShopPalette.text)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.78)
            Text(owned ? "Owned" : "Buy in Shop")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(owned ? ShopPalette.secondary : ShopPalette.price)
            Button(owned ? (equipped ? "Equipped" : "Equip") : "Buy in Shop") {
                if owned {
                    viewModel.toggleAccessory(item)
                } else {
                    viewModel.activeShopCategory = .items
                    viewModel.go(to: .shop)
                }
            }
            .buttonStyle(.plain)
            .font(.system(size: 13, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background((owned ? (equipped ? ShopPalette.selected : ShopPalette.buy) : ShopPalette.neutral).gradient, in: Capsule())
        }
        .shopCard()
    }
}

struct LabPotionView: View {
    @ObservedObject var viewModel: PetViewModel

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 142), spacing: 12)], spacing: 12) {
                ForEach(PotionCatalog.all) { potion in
                    PotionCard(viewModel: viewModel, potion: potion)
                }
            }
            .padding(14)
            .padding(.bottom, 118)
        }
        .background(ShopPalette.panel, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(.white.opacity(0.42), lineWidth: 1)
        }
        .padding(.horizontal, 14)
        .padding(.top, 14)
    }
}

struct PotionCard: View {
    @ObservedObject var viewModel: PetViewModel
    let potion: PotionItem

    var body: some View {
        VStack(spacing: 8) {
            Text(potion.emoji)
                .font(.system(size: 42))
            Text(potion.name)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(ShopPalette.text)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            Text(potion.effect)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(ShopPalette.secondary)
            Text("🪙 \(potion.price)")
                .font(.system(size: 12, weight: .black, design: .rounded))
                .foregroundStyle(ShopPalette.price)
            Button("Use") {
                viewModel.usePotion(potion)
            }
            .buttonStyle(.plain)
            .font(.system(size: 13, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .background(Color.teal.gradient, in: Capsule())
        }
        .shopCard()
    }
}

struct AchievementsView: View {
    @ObservedObject var viewModel: PetViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Label("Achievements", systemImage: "trophy.fill")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                Spacer()
                Button("Done") { dismiss() }
            }

            ScrollView {
                VStack(spacing: 10) {
                    ForEach(AchievementCatalog.all) { achievement in
                        let unlocked = viewModel.state.achievementsUnlocked.contains(achievement.id)
                        HStack(spacing: 12) {
                            Image(systemName: unlocked ? "checkmark.seal.fill" : "lock.fill")
                                .font(.system(size: 25, weight: .black))
                                .foregroundStyle(unlocked ? .green : .gray)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(achievement.title)
                                    .font(.system(size: 16, weight: .black, design: .rounded))
                                Text(achievement.description)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("+\(achievement.rewardCoins)")
                                .font(.system(size: 13, weight: .black, design: .rounded))
                                .foregroundStyle(.orange)
                        }
                        .padding(13)
                        .background(.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(.black.opacity(0.18), lineWidth: 2)
                        }
                    }
                }
            }
        }
        .padding(22)
        .frame(maxWidth: 540, minHeight: 560)
        .onAppear {
            viewModel.evaluateAchievementsAndSave()
        }
    }
}

struct DailyRewardsView: View {
    @ObservedObject var viewModel: PetViewModel
    @Environment(\.dismiss) private var dismiss

    private var nextReward: Int {
        min(20 + (viewModel.state.dailyRewardStreak + 1) * 5, 100)
    }

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Label("Daily Reward", systemImage: "gift.fill")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                Spacer()
                Button("Done") { dismiss() }
            }

            Spacer()
            Text("🎁")
                .font(.system(size: 92))
            Text("Streak: \(viewModel.state.dailyRewardStreak) day\(viewModel.state.dailyRewardStreak == 1 ? "" : "s")")
                .font(.system(size: 21, weight: .black, design: .rounded))
            Text(viewModel.canClaimDailyReward ? "Claim \(nextReward) coins today." : "Already claimed today. Come back tomorrow.")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button {
                viewModel.claimDailyReward()
            } label: {
                Text(viewModel.canClaimDailyReward ? "Claim Reward" : "Claimed")
                    .font(.system(size: 17, weight: .black, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.white)
            .background((viewModel.canClaimDailyReward ? Color.green : Color.gray).gradient, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .disabled(!viewModel.canClaimDailyReward)
            Spacer()
        }
        .padding(24)
        .frame(maxWidth: 540, minHeight: 430)
    }
}

struct SettingsView: View {
    @ObservedObject var viewModel: PetViewModel
    @Environment(\.dismiss) private var dismiss
    @AppStorage("tropa_pet_music_enabled") private var musicEnabled = true
    @AppStorage("tropa_pet_sfx_enabled") private var sfxEnabled = true
    @State private var confirmReset = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("Settings", systemImage: "gearshape.fill")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                Spacer()
                Button("Done") { dismiss() }
            }

            Toggle("Music", isOn: $musicEnabled)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .onChange(of: musicEnabled) { _, enabled in
                    SoundManager.shared.setMusicEnabled(enabled)
                    viewModel.syncMusicForCurrentState()
                }

            Toggle("Sound Effects", isOn: $sfxEnabled)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .onChange(of: sfxEnabled) { _, enabled in
                    SoundManager.shared.setSFXEnabled(enabled)
                }

            settingsButton("Debug Image Alignment", "slider.horizontal.3") {
                viewModel.presentedSheet = .debugAlignment
            }

            settingsButton("Achievements", "trophy.fill") {
                viewModel.presentedSheet = .achievements
            }

            settingsButton("Daily Rewards", "gift.fill") {
                viewModel.presentedSheet = .dailyRewards
            }

            settingsButton("Help", "questionmark.circle.fill") {
                viewModel.presentedSheet = .help
            }

            Button(role: .destructive) {
                confirmReset = true
            } label: {
                Label("Reset Save", systemImage: "trash.fill")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.red)
            .background(.red.opacity(0.08), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

            Divider()

            Text("Debug alignment includes crop insets for edge artifacts. The sleeping reaction defaults to a slight left crop to hide the current sleeping.png line artifact.")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)

            Spacer()
        }
        .padding(22)
        .frame(maxWidth: 540, minHeight: 520)
        .confirmationDialog("Reset all progress?", isPresented: $confirmReset) {
            Button("Reset Progress", role: .destructive) {
                viewModel.resetProgress()
            }
            Button("Cancel", role: .cancel) { }
        }
    }

    private func settingsButton(_ title: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
        }
        .buttonStyle(.plain)
        .background(.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("How to Play", systemImage: "questionmark.circle.fill")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                Spacer()
                Button("Done") { dismiss() }
            }

            helpLine("Use the left and right arrows to move through rooms.")
            helpLine("Kitchen feeds your pet from inventory.")
            helpLine("Bathroom cleans your pet with soap, shower, and towel.")
            helpLine("Bedroom toggles sleep with the lamp.")
            helpLine("Game Room opens mini-games and earns coins.")
            helpLine("Shop buys foods, items, and themes.")
            helpLine("Closet equips purchased accessories.")
            helpLine("Lab potions are available now.")
            helpLine("The gear opens settings, daily rewards, achievements, and debug image alignment.")

            Spacer()
        }
        .padding(22)
        .frame(maxWidth: 540, minHeight: 480)
    }

    private func helpLine(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("•")
                .font(.system(size: 15, weight: .black))
            Text(text)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
        }
    }
}

extension View {
    func shopCard() -> some View {
        self
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(ShopPalette.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(.black.opacity(0.08), lineWidth: 1)
            }
            .shadow(color: .black.opacity(0.11), radius: 12, x: 0, y: 7)
    }
}
