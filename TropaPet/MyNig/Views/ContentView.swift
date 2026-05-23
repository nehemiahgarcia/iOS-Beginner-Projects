import Combine
import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: PetViewModel
    @State private var showSplash = true

    var body: some View {
        ZStack {
            if showSplash {
                SplashView {
                    withAnimation(.spring(response: 0.55, dampingFraction: 0.9)) {
                        showSplash = false
                    }
                }
                .transition(.opacity)
            } else {
                GameView(viewModel: viewModel)
                    .transition(.opacity)
            }
        }
    }
}

struct SplashView: View {
    let onComplete: () -> Void
    @State private var progress = 0.05
    @State private var pulse = false
    @State private var dots = 0

    private var logoName: String {
        AssetLookup.imageExists("tropapet_logo") ? "tropapet_logo" : "normal"
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 1.0, green: 0.82, blue: 0.62),
                    Color(red: 1.0, green: 0.51, blue: 0.48),
                    Color(red: 0.72, green: 0.58, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            SplashParticleLayer(isAnimating: pulse)

            VStack(spacing: 18) {
                Spacer(minLength: 34)

                Image(logoName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 136, height: 136)
                    .scaleEffect(pulse ? 1.05 : 0.96)
                    .shadow(color: .black.opacity(0.18), radius: 22, x: 0, y: 14)
                    .animation(.easeInOut(duration: 0.82).repeatForever(autoreverses: true), value: pulse)

                VStack(spacing: 5) {
                    Text("Tropa Pet")
                        .font(.system(size: 46, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.18), radius: 6, x: 0, y: 6)

                    Text("your tiny bestie")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white.opacity(0.82))
                }

                VStack(spacing: 10) {
                    Text("Preparing Tropa Pet\(String(repeating: ".", count: dots))")
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .foregroundStyle(.white.opacity(0.88))

                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(.white.opacity(0.28))
                            Capsule()
                                .fill(.white.opacity(0.92))
                                .frame(width: proxy.size.width * progress)
                        }
                    }
                    .frame(width: 240, height: 9)
                }
                .padding(.top, 10)

                Spacer(minLength: 44)
            }
            .padding(32)
        }
        .onAppear {
            pulse = true
            withAnimation(.easeInOut(duration: 1.28)) {
                progress = 1
            }
            Task {
                for _ in 0..<5 {
                    try? await Task.sleep(nanoseconds: 280_000_000)
                    await MainActor.run {
                        dots = (dots + 1) % 4
                    }
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.35, execute: onComplete)
        }
    }
}

private struct SplashParticleLayer: View {
    let isAnimating: Bool

    private let particles: [(x: CGFloat, y: CGFloat, size: CGFloat, opacity: Double)] = [
        (0.16, 0.20, 9, 0.34),
        (0.82, 0.17, 6, 0.28),
        (0.76, 0.36, 12, 0.18),
        (0.22, 0.43, 7, 0.30),
        (0.11, 0.71, 12, 0.20),
        (0.88, 0.69, 9, 0.26),
        (0.63, 0.82, 6, 0.24),
        (0.38, 0.12, 5, 0.22)
    ]

    var body: some View {
        GeometryReader { proxy in
            ForEach(Array(particles.enumerated()), id: \.offset) { index, particle in
                Circle()
                    .fill(.white.opacity(particle.opacity))
                    .frame(width: particle.size, height: particle.size)
                    .position(
                        x: proxy.size.width * particle.x,
                        y: proxy.size.height * particle.y + (isAnimating ? -8 : 8) * CGFloat(index % 3 + 1)
                    )
                    .animation(
                        .easeInOut(duration: 1.4 + Double(index) * 0.08).repeatForever(autoreverses: true),
                        value: isAnimating
                    )
            }
        }
        .allowsHitTesting(false)
    }
}

struct GameView: View {
    @ObservedObject var viewModel: PetViewModel
    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            roomBackground

            VStack(spacing: 0) {
                TopStatusBar(viewModel: viewModel)
                    .padding(.top, 2)

                RoomHeaderView(viewModel: viewModel)
                    .padding(.top, 2)

                mainRoomContent
                    .frame(maxWidth: 720, maxHeight: .infinity)
                .padding(.top, 6)

                if viewModel.currentRoom == .kitchen {
                    FoodTrayView(viewModel: viewModel)
                        .padding(.bottom, 8)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                BottomActionBar(viewModel: viewModel)
            }

            FloatingOverlayView(viewModel: viewModel)
            DraggingFoodOverlay(viewModel: viewModel)
            DraggingToolOverlay(viewModel: viewModel)
            DraggingBallOverlay(viewModel: viewModel)
        }
        .coordinateSpace(name: "gameSpace")
        .onReceive(timer) { _ in
            viewModel.handleTimerTick()
        }
        .onAppear {
            viewModel.syncMusicForCurrentState()
        }
        .onChange(of: viewModel.currentRoom) { _, _ in
            viewModel.syncMusicForCurrentState()
        }
        .onChange(of: viewModel.state.isSleeping) { _, _ in
            viewModel.syncMusicForCurrentState()
        }
        .sheet(item: $viewModel.presentedSheet) { destination in
            sheetView(for: destination)
        }
        .alert(item: $viewModel.alert) { alert in
            Alert(title: Text(alert.message), dismissButton: .default(Text("OK")))
        }
    }

    private var roomBackground: some View {
        RoomDecorLayer(
            room: viewModel.currentRoom,
            isSleeping: viewModel.state.isSleeping,
            customColors: backgroundColors
        )
            .ignoresSafeArea()
    }

    private var backgroundColors: [Color] {
        if viewModel.currentRoom == .hall {
            return viewModel.selectedTheme.swiftUIColors
        }
        if viewModel.currentRoom == .bedroom && viewModel.state.isSleeping {
            return [Color(red: 0.10, green: 0.14, blue: 0.34), Color(red: 0.04, green: 0.06, blue: 0.18)]
        }
        return viewModel.currentRoom.baseColors
    }

    @ViewBuilder
    private var mainRoomContent: some View {
        switch viewModel.currentRoom {
        case .shop:
            ShopView(viewModel: viewModel)
        case .closet:
            ClosetView(viewModel: viewModel)
        case .lab:
            LabPotionView(viewModel: viewModel)
        default:
            PetStageView(viewModel: viewModel)
                .padding(.horizontal, 12)
                .padding(.bottom, 4)
        }
    }

    @ViewBuilder
    private func sheetView(for destination: SheetDestination) -> some View {
        switch destination {
        case .inventory:
            FoodInventoryView(viewModel: viewModel)
        case .miniGameSelection:
            MiniGameSelectionView(viewModel: viewModel)
        case .catchCoins:
            CatchCoinsGameView(viewModel: viewModel)
        case .tapTarget:
            TapTargetGameView(viewModel: viewModel)
        case .dodgeObjects:
            DodgeFallingObjectsGameView(viewModel: viewModel)
        case .achievements:
            AchievementsView(viewModel: viewModel)
        case .dailyRewards:
            DailyRewardsView(viewModel: viewModel)
        case .settings:
            SettingsView(viewModel: viewModel)
        case .help:
            HelpView()
        case .debugAlignment:
            DebugAlignmentView(viewModel: viewModel)
        }
    }
}

struct PetStageView: View {
    @ObservedObject var viewModel: PetViewModel

    var body: some View {
        GeometryReader { proxy in
            let petSize = min(proxy.size.width * 0.86, min(proxy.size.height * 0.72, 390))
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height * 0.50)
            let petOffsetY: CGFloat = viewModel.currentRoom == .bedroom && viewModel.state.isSleeping ? 34 : 0

            ZStack {
                RoomBackdropView(room: viewModel.currentRoom, isSleeping: viewModel.state.isSleeping)
                    .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))

                if viewModel.currentRoom == .kitchen, viewModel.currentlyDraggingFood != nil {
                    MouthGlowView()
                        .position(x: center.x, y: center.y + petSize * 0.20)
                        .opacity(viewModel.isFoodNearMouth ? 1 : 0.48)
                        .zIndex(2)
                }

                if viewModel.isShowering {
                    ShowerStreamView()
                        .frame(width: 130, height: 230)
                        .position(x: center.x - petSize * 0.28, y: center.y - petSize * 0.22)
                        .zIndex(4)
                }

                if viewModel.currentRoom == .bedroom && viewModel.state.isSleeping {
                    SleepingZzzView()
                        .position(x: center.x + petSize * 0.30, y: center.y - petSize * 0.34)
                        .zIndex(5)
                }

                if viewModel.currentRoom == .gameRoom {
                    InteractiveBallView(
                        viewModel: viewModel,
                        localPosition: CGPoint(x: proxy.size.width * 0.78, y: proxy.size.height * 0.74)
                    )
                    .zIndex(6)
                }

                ZStack {
                    PetImageView(
                        imageName: viewModel.currentImageName,
                        adjustment: viewModel.adjustment(for: viewModel.currentImageName),
                        isSleeping: viewModel.state.isSleeping,
                        size: petSize,
                        onTap: viewModel.petTapped
                    )
                    AccessoryOverlayView(selectedIds: viewModel.state.selectedAccessoryIds, size: petSize)
                }
                .position(x: center.x, y: center.y + petOffsetY)
                .scaleEffect(viewModel.state.isChewing ? 1.035 : 1.0)
                .animation(.spring(response: 0.25, dampingFraction: 0.65), value: viewModel.state.isChewing)
                .zIndex(3)

                if viewModel.showCleaningBubbles {
                    CleaningBubblesView()
                        .position(x: center.x, y: center.y)
                        .zIndex(7)
                }

                if viewModel.isWet {
                    WetSparkleView()
                        .position(x: center.x + petSize * 0.18, y: center.y - petSize * 0.10)
                        .zIndex(8)
                }
            }
            .onAppear {
                updateZones(proxy)
            }
            .onChange(of: proxy.size) { _, _ in
                updateZones(proxy)
            }
        }
    }

    private func updateZones(_ proxy: GeometryProxy) {
        DispatchQueue.main.async {
            viewModel.updateInteractionZones(stageFrame: proxy.frame(in: .named("gameSpace")))
        }
    }
}

struct RoomBackdropView: View {
    let room: Room
    let isSleeping: Bool

    var body: some View {
        ZStack {
            switch room {
            case .hall:
                HallRoomView()
            case .kitchen:
                KitchenRoomView()
            case .bathroom:
                BathroomRoomView()
            case .bedroom:
                BedroomRoomView(isSleeping: isSleeping)
            case .gameRoom:
                GameRoomView()
            case .shop:
                ShopRoomBackdropView()
            case .closet:
                ClosetRoomBackdropView()
            case .lab:
                LabRoomBackdropView()
            }
        }
    }
}

struct WetSparkleView: View {
    @State private var shimmer = false

    var body: some View {
        VStack(spacing: 8) {
            ForEach(0..<4, id: \.self) { index in
                Image(systemName: "drop.fill")
                    .font(.system(size: CGFloat(12 + index * 2), weight: .bold))
                    .foregroundStyle(.white.opacity(shimmer ? 0.28 : 0.7))
                    .offset(y: shimmer ? 8 : -4)
                    .animation(.easeInOut(duration: 0.9).repeatForever().delay(Double(index) * 0.08), value: shimmer)
            }
        }
        .onAppear { shimmer = true }
    }
}

struct FloatingOverlayView: View {
    @ObservedObject var viewModel: PetViewModel

    var body: some View {
        ZStack {
            VStack(spacing: 12) {
                if let bannerText = viewModel.bannerText {
                    Text(bannerText)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(.pink.gradient, in: Capsule())
                        .shadow(color: .black.opacity(0.14), radius: 12, x: 0, y: 8)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                Spacer()
            }
            .padding(.top, 82)

            VStack(spacing: 8) {
                Spacer()
                if let bubble = viewModel.petBubbleText {
                    Text(bubble)
                        .font(.system(size: 15, weight: .black, design: .rounded))
                        .foregroundStyle(.primary.opacity(0.82))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(.white.opacity(0.76), in: Capsule())
                        .overlay {
                            Capsule()
                                .stroke(.white.opacity(0.55), lineWidth: 1)
                        }
                        .shadow(color: .black.opacity(0.10), radius: 12, x: 0, y: 6)
                        .transition(.scale.combined(with: .opacity))
                }

                if let floatingStatsText = viewModel.floatingStatsText {
                    Text(floatingStatsText)
                        .font(.system(size: 14, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.black.opacity(0.20), in: Capsule())
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                if let floatingCoinText = viewModel.floatingCoinText {
                    Text("🪙 \(floatingCoinText)")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.22), radius: 4, x: 0, y: 3)
                        .transition(.scale.combined(with: .opacity))
                }
                Spacer()
            }
            .padding(.bottom, 120)
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: viewModel.bannerText)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: viewModel.petBubbleText)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: viewModel.floatingStatsText)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: viewModel.floatingCoinText)
        .allowsHitTesting(false)
    }
}
