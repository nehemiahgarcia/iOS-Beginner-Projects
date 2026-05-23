import SwiftUI

struct TopStatusBar: View {
    @ObservedObject var viewModel: PetViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    viewModel.presentedSheet = .dailyRewards
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "creditcard.fill")
                            .font(.system(size: 12, weight: .black))
                        Text("\(viewModel.state.coins)")
                            .monospacedDigit()
                    }
                    .compactHUDPill(color: .yellow)
                }
                .buttonStyle(.plain)

                Text("Lv \(viewModel.state.level)")
                    .compactHUDPill(color: .purple)

                MiniStatGauge(title: "Hunger", systemImage: "fork.knife", value: viewModel.state.hunger, color: .green)
                MiniStatGauge(title: "Health", systemImage: "heart.fill", value: viewModel.state.health, color: .red)
                MiniStatGauge(title: "Mood", systemImage: "face.smiling.fill", value: viewModel.state.happiness, color: .pink)
                MiniStatGauge(title: "Energy", systemImage: "bolt.fill", value: viewModel.state.energy, color: .blue)
                MiniStatGauge(title: "Clean", systemImage: "sparkles", value: viewModel.state.cleanliness, color: .cyan)

                Button {
                    viewModel.presentedSheet = .achievements
                } label: {
                    Image(systemName: "trophy.fill")
                        .compactIconPill(color: .yellow)
                }
                .buttonStyle(.plain)

                Button {
                    viewModel.presentedSheet = .settings
                } label: {
                    Image(systemName: "gearshape.fill")
                        .compactIconPill(color: .gray)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
    }
}

struct MiniStatGauge: View {
    let title: String
    let systemImage: String
    let value: Int
    let color: Color
    @State private var showValue = false

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                showValue.toggle()
            }
        } label: {
            HStack(spacing: 5) {
                Image(systemName: systemImage)
                    .font(.system(size: 11, weight: .black))
                    .foregroundStyle(.white)
                    .frame(width: 22, height: 22)
                    .background(color.gradient, in: Circle())

                GeometryReader { proxy in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(.black.opacity(0.12))
                        Capsule()
                            .fill(color.opacity(0.78))
                            .frame(width: max(4, proxy.size.width * CGFloat(value.clamped(to: 0...100)) / 100))
                    }
                }
                .frame(width: 28, height: 5)

                if showValue {
                    Text("\(value)")
                        .font(.system(size: 11, weight: .black, design: .rounded))
                        .monospacedDigit()
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 6)
            .background(.white.opacity(0.62), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title): \(value)%")
    }
}

struct RoomHeaderView: View {
    @ObservedObject var viewModel: PetViewModel

    private var sideWidth: CGFloat {
        viewModel.currentRoom.showsBackButton ? 92 : 42
    }

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if viewModel.currentRoom.showsBackButton {
                    Button {
                        viewModel.goBack()
                    } label: {
                        Label("Back", systemImage: "chevron.left")
                            .roomBackPill()
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Back")
                } else {
                    Button {
                        viewModel.goToPreviousRoom()
                    } label: {
                        Image(systemName: "chevron.left")
                            .roomHeaderIcon()
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Previous room")
                }
            }
            .frame(width: sideWidth, alignment: .leading)

            Text(viewModel.currentRoom.title)
                .font(.system(size: 22, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .shadow(color: .black.opacity(0.18), radius: 2, x: 0, y: 2)

            Button {
                viewModel.goToNextRoom()
            } label: {
                Image(systemName: "chevron.right")
                    .roomHeaderIcon()
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Next room")
            .frame(width: sideWidth, alignment: .trailing)
        }
        .padding(.horizontal, 18)
    }
}

struct BottomActionBar: View {
    @ObservedObject var viewModel: PetViewModel

    var body: some View {
        HStack(spacing: 14) {
            switch viewModel.currentRoom {
            case .hall:
                dockButton("Outside", "door.left.hand.open", .orange) { viewModel.showPlaceholder("Outside") }
                dockButton("Mic", "mic.fill", .pink) { viewModel.showPlaceholder("Microphone") }
                dockButton("Shop", "cart.fill", .green) { viewModel.go(to: .shop) }
            case .kitchen:
                dockButton("Bag", "takeoutbag.and.cup.and.straw.fill", .orange) { viewModel.presentedSheet = .inventory }
                dockButton("Shop", "cart.fill", .green) { viewModel.go(to: .shop) }
            case .bathroom:
                dockDragButton("Soap", "bubbles.and.sparkles.fill", .cyan, tool: .soap)
                dockButton("Shower", "shower.fill", .blue) { viewModel.takeShower() }
                dockDragButton("Towel", "hands.sparkles.fill", .mint, tool: .towel, tapAction: viewModel.useTowel)
            case .bedroom:
                dockButton("Closet", "tshirt.fill", .pink) { viewModel.go(to: .closet) }
                dockButton(viewModel.state.isSleeping ? "Wake" : "Lamp", viewModel.state.isSleeping ? "sun.max.fill" : "moon.zzz.fill", .indigo) { viewModel.toggleSleep() }
                dockButton("Shop", "cart.fill", .green) { viewModel.go(to: .shop) }
            case .gameRoom:
                dockButton("Games", "gamecontroller.fill", .blue) { viewModel.presentedSheet = .miniGameSelection }
                dockButton("Trophy", "trophy.fill", .yellow) { viewModel.presentedSheet = .achievements }
                dockButton("Shop", "cart.fill", .green) { viewModel.go(to: .shop) }
            case .shop:
                dockButton("Foods", "fork.knife", .orange) { viewModel.activeShopCategory = .foods }
                dockButton("Items", "backpack.fill", .blue) { viewModel.activeShopCategory = .items }
                dockButton("Themes", "paintpalette.fill", .purple) { viewModel.activeShopCategory = .themes }
                dockButton("Back", "arrow.uturn.left", .gray) { viewModel.goBack() }
            case .closet:
                dockButton("Clear", "xmark.circle.fill", .gray) { viewModel.clearAccessories() }
                dockButton("Shop", "cart.fill", .green) { viewModel.go(to: .shop) }
                dockButton("Back", "arrow.uturn.left", .gray) { viewModel.goBack() }
            case .lab:
                dockButton("Potions", "flask.fill", .teal) { }
                dockButton("Boosts", "bolt.heart.fill", .yellow) { viewModel.showPlaceholder("Boosts") }
                dockButton("Back", "arrow.uturn.left", .gray) { viewModel.goBack() }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial.opacity(0.9), in: Capsule())
        .overlay {
            Capsule()
                .stroke(.white.opacity(0.35), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.14), radius: 18, x: 0, y: 10)
        .padding(.horizontal, 20)
        .padding(.bottom, 8)
    }

    private func dockButton(_ title: String, _ symbol: String, _ color: Color, action: @escaping () -> Void) -> some View {
        Button {
            SoundManager.playTap()
            action()
        } label: {
            DockIcon(title: title, symbol: symbol, color: color)
        }
        .buttonStyle(.plain)
    }

    private func dockDragButton(
        _ title: String,
        _ symbol: String,
        _ color: Color,
        tool: CleaningTool,
        tapAction: (() -> Void)? = nil
    ) -> some View {
        DockIcon(title: title, symbol: symbol, color: color)
            .gesture(
                DragGesture(minimumDistance: 2, coordinateSpace: .named("gameSpace"))
                    .onChanged { value in
                        if viewModel.activeCleaningTool == nil {
                            viewModel.beginToolDrag(tool, at: value.location)
                        }
                        viewModel.updateToolDrag(location: value.location)
                    }
                    .onEnded { _ in
                        viewModel.finishToolDrag()
                    }
            )
            .onTapGesture {
                SoundManager.playTap()
                tapAction?()
            }
    }
}

struct DockIcon: View {
    let title: String
    let symbol: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 50, height: 50)
                .background(color.gradient, in: Circle())
                .overlay {
                    Circle()
                        .stroke(.white.opacity(0.48), lineWidth: 1)
                }
                .shadow(color: color.opacity(0.20), radius: 10, x: 0, y: 5)

            Text(title)
                .font(.system(size: 10, weight: .black, design: .rounded))
                .foregroundStyle(.white.opacity(0.92))
                .lineLimit(1)
                .minimumScaleFactor(0.68)
        }
        .frame(width: 68, height: 76)
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityLabel(title)
    }
}

extension View {
    func compactHUDPill(color: Color) -> some View {
        font(.system(size: 13, weight: .black, design: .rounded))
            .foregroundStyle(.primary.opacity(0.82))
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(.white.opacity(0.68), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(color.opacity(0.28), lineWidth: 1)
            }
    }

    func compactIconPill(color: Color) -> some View {
        font(.system(size: 13, weight: .black))
            .foregroundStyle(.white)
            .frame(width: 30, height: 30)
            .background(color.gradient, in: Circle())
            .overlay {
                Circle()
                    .stroke(.white.opacity(0.45), lineWidth: 1)
            }
    }

    func roomHeaderIcon() -> some View {
        font(.system(size: 14, weight: .black))
            .foregroundStyle(.white)
            .frame(width: 42, height: 42)
            .background(.white.opacity(0.18), in: Circle())
            .overlay {
                Circle()
                    .stroke(.white.opacity(0.36), lineWidth: 1)
            }
    }

    func roomBackPill() -> some View {
        font(.system(size: 14, weight: .black, design: .rounded))
            .foregroundStyle(.white)
            .frame(minWidth: 82, minHeight: 42)
            .padding(.horizontal, 4)
            .background(.white.opacity(0.24), in: Capsule())
            .overlay {
                Capsule()
                    .stroke(.white.opacity(0.42), lineWidth: 1)
            }
    }
}
