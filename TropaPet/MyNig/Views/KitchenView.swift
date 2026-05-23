import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

enum AssetLookup {
    static func imageExists(_ name: String) -> Bool {
        #if canImport(UIKit)
        return UIImage(named: name) != nil
        #elseif canImport(AppKit)
        return NSImage(named: name) != nil
        #else
        return false
        #endif
    }
}

struct HallRoomView: View {
    var body: some View {
        RoomDecorLayer(room: .hall)
    }
}

struct KitchenRoomView: View {
    var body: some View {
        RoomDecorLayer(room: .kitchen)
    }
}

struct BathroomRoomView: View {
    var body: some View {
        RoomDecorLayer(room: .bathroom)
    }
}

struct BedroomRoomView: View {
    let isSleeping: Bool

    var body: some View {
        RoomDecorLayer(room: .bedroom, isSleeping: isSleeping)
    }
}

struct GameRoomView: View {
    var body: some View {
        RoomDecorLayer(room: .gameRoom)
    }
}

struct ShopRoomBackdropView: View {
    var body: some View {
        RoomDecorLayer(room: .shop)
    }
}

struct ClosetRoomBackdropView: View {
    var body: some View {
        RoomDecorLayer(room: .closet)
    }
}

struct LabRoomBackdropView: View {
    var body: some View {
        RoomDecorLayer(room: .lab)
    }
}

struct RoomDecorLayer: View {
    let room: Room
    var isSleeping = false
    var customColors: [Color]? = nil

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height

            ZStack {
                LinearGradient(colors: gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)

                ambientGlow(width: width, height: height)
                softWallLines(width: width, height: height)
                roomSpecificDecor(width: width, height: height)
                floorPlane(width: width, height: height)

                if isSleeping {
                    Color.black.opacity(0.22)
                }
            }
        }
        .clipped()
    }

    private var gradientColors: [Color] {
        if isSleeping {
            return [
                Color(red: 0.12, green: 0.13, blue: 0.34),
                Color(red: 0.06, green: 0.08, blue: 0.20)
            ]
        }

        return customColors ?? room.baseColors
    }

    private var accentColor: Color {
        switch room {
        case .hall: .orange
        case .kitchen: .yellow
        case .bathroom: .cyan
        case .bedroom: .indigo
        case .gameRoom: .mint
        case .shop: .pink
        case .closet: .purple
        case .lab: .teal
        }
    }

    private func ambientGlow(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(.white.opacity(0.12))
                .frame(width: width * 0.78, height: width * 0.78)
                .blur(radius: 28)
                .position(x: width * 0.15, y: height * 0.10)

            Circle()
                .fill(accentColor.opacity(0.16))
                .frame(width: width * 0.62, height: width * 0.62)
                .blur(radius: 34)
                .position(x: width * 0.88, y: height * 0.30)
        }
    }

    private func softWallLines(width: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: max(22, height * 0.075)) {
            ForEach(0..<5, id: \.self) { _ in
                Rectangle()
                    .fill(.white.opacity(room == .bathroom ? 0.13 : 0.055))
                    .frame(height: 1)
            }
        }
        .padding(.horizontal, 28)
        .position(x: width / 2, y: height * 0.34)
    }

    private func floorPlane(width: CGFloat, height: CGFloat) -> some View {
        VStack {
            Spacer()
            RoundedRectangle(cornerRadius: 52, style: .continuous)
                .fill(.white.opacity(room == .bedroom && isSleeping ? 0.08 : 0.13))
                .frame(width: width * 1.18, height: max(110, height * 0.25))
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(.white.opacity(0.12))
                        .frame(width: width * 0.62, height: 18)
                        .offset(y: 18)
                }
                .offset(y: max(34, height * 0.08))
        }
    }

    @ViewBuilder
    private func roomSpecificDecor(width: CGFloat, height: CGFloat) -> some View {
        switch room {
        case .hall:
            hallDecor(width: width, height: height)
        case .kitchen:
            kitchenDecor(width: width, height: height)
        case .bathroom:
            bathroomDecor(width: width, height: height)
        case .bedroom:
            bedroomDecor(width: width, height: height)
        case .gameRoom:
            gameDecor(width: width, height: height)
        case .shop:
            shopDecor(width: width, height: height)
        case .closet:
            closetDecor(width: width, height: height)
        case .lab:
            labDecor(width: width, height: height)
        }
    }

    private func hallDecor(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            decorAsset("bg_sun", fallbackSystemName: "sun.max.fill")
                .frame(width: 64, height: 64)
                .opacity(0.34)
                .position(x: width * 0.82, y: height * 0.17)

            decorAsset("bg_cloud_1", fallbackSystemName: "cloud.fill")
                .frame(width: width * 0.34, height: height * 0.12)
                .opacity(0.28)
                .position(x: width * 0.22, y: height * 0.16)

            decorAsset("bg_hills_1")
                .frame(width: width * 1.08, height: height * 0.16)
                .opacity(0.16)
                .position(x: width * 0.50, y: height * 0.58)

            decorAsset("bg_door_open", fallbackSystemName: "door.left.hand.open")
                .frame(width: 90, height: 108)
                .opacity(0.22)
                .position(x: width * 0.20, y: height * 0.58)

            decorAsset("bg_tree_1")
                .frame(width: 58, height: 126)
                .opacity(0.13)
                .position(x: width * 0.12, y: height * 0.68)

            decorAsset("bg_house_short")
                .frame(width: 76, height: 88)
                .opacity(0.12)
                .position(x: width * 0.86, y: height * 0.62)

            windowPanel()
                .frame(width: 112, height: 82)
                .position(x: width * 0.77, y: height * 0.34)

            Capsule()
                .fill(.white.opacity(0.18))
                .frame(width: 190, height: 46)
                .blur(radius: 0.5)
                .position(x: width * 0.50, y: height * 0.83)
        }
    }

    private func kitchenDecor(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            windowPanel(assetName: "bg_window_open")
                .frame(width: 102, height: 82)
                .position(x: width * 0.78, y: height * 0.27)

            decorAsset("bg_sign_cup", fallbackSystemName: "cup.and.saucer.fill")
                .frame(width: 58, height: 58)
                .opacity(0.24)
                .position(x: width * 0.26, y: height * 0.28)

            VStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.white.opacity(0.18))
                    .frame(width: min(310, width * 0.72), height: 62)
                    .overlay(alignment: .top) {
                        HStack(spacing: 12) {
                            ForEach(0..<3, id: \.self) { _ in
                                Capsule()
                                    .fill(.white.opacity(0.28))
                                    .frame(width: 42, height: 8)
                            }
                        }
                        .padding(.top, 14)
                    }
                Capsule()
                    .fill(.white.opacity(0.14))
                    .frame(width: min(360, width * 0.84), height: 18)
            }
            .position(x: width * 0.50, y: height * 0.78)

            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(.white.opacity(0.15))
                .frame(width: 86, height: 136)
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(.white.opacity(0.24))
                        .frame(width: 42, height: 7)
                        .padding(.top, 20)
                }
                .position(x: width * 0.18, y: height * 0.49)
        }
    }

    private func bathroomDecor(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            tileGrid(width: width, height: height)

            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.white.opacity(0.17))
                .frame(width: 96, height: 156)
                .overlay(alignment: .top) {
                    Image(systemName: "shower.fill")
                        .font(.system(size: 25, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.76))
                        .padding(.top, 18)
                }
                .position(x: width * 0.20, y: height * 0.42)

            decorAsset("bg_window_leadlight", fallbackSystemName: "square.grid.2x2.fill")
                .frame(width: 74, height: 74)
                .opacity(0.22)
                .position(x: width * 0.78, y: height * 0.28)

            sinkShape()
                .frame(width: 124, height: 84)
                .position(x: width * 0.80, y: height * 0.64)

            ForEach(0..<8, id: \.self) { index in
                Circle()
                    .stroke(.white.opacity(0.42), lineWidth: 1.3)
                    .frame(width: CGFloat(13 + (index % 4) * 7))
                    .position(
                        x: width * CGFloat([0.13, 0.30, 0.72, 0.88, 0.18, 0.64, 0.82, 0.40][index]),
                        y: height * CGFloat([0.22, 0.35, 0.43, 0.18, 0.70, 0.76, 0.58, 0.62][index])
                    )
            }
        }
    }

    private func bedroomDecor(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            decorAsset("bg_moon_full", fallbackSystemName: "moon.fill")
                .frame(width: 70, height: 70)
                .opacity(isSleeping ? 0.52 : 0.30)
                .position(x: width * 0.78, y: height * 0.18)

            decorAsset("bg_cloud_3", fallbackSystemName: "cloud.fill")
                .frame(width: width * 0.32, height: height * 0.12)
                .opacity(isSleeping ? 0.16 : 0.24)
                .position(x: width * 0.25, y: height * 0.22)

            windowPanel(assetName: "bg_window")
                .frame(width: 94, height: 74)
                .opacity(isSleeping ? 0.55 : 1)
                .position(x: width * 0.23, y: height * 0.38)

            decorAsset("bg_sign_bed", fallbackSystemName: "bed.double.fill")
                .frame(width: 58, height: 58)
                .opacity(0.20)
                .position(x: width * 0.80, y: height * 0.40)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 36, style: .continuous)
                    .fill(.white.opacity(isSleeping ? 0.15 : 0.25))
                    .frame(width: min(330, width * 0.78), height: max(86, height * 0.15))
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.white.opacity(isSleeping ? 0.24 : 0.38))
                    .frame(width: min(118, width * 0.27), height: 46)
                    .padding(.leading, 34)
                    .padding(.top, 15)
            }
            .position(x: width * 0.50, y: height * 0.81)

            VStack(spacing: 10) {
                Circle()
                    .fill(.white.opacity(isSleeping ? 0.30 : 0.22))
                    .frame(width: 30, height: 30)
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(.white.opacity(0.18))
                    .frame(width: 14, height: 72)
            }
            .position(x: width * 0.84, y: height * 0.68)
        }
    }

    private func gameDecor(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            decorAsset("bg_hills_1")
                .frame(width: width * 1.1, height: height * 0.15)
                .opacity(0.16)
                .position(x: width * 0.50, y: height * 0.62)

            decorAsset("bg_fence_long", fallbackSystemName: "rectangle.split.3x1.fill")
                .frame(width: 126, height: 60)
                .opacity(0.22)
                .position(x: width * 0.20, y: height * 0.68)

            Image(systemName: "trophy.fill")
                .font(.system(size: 44, weight: .black))
                .foregroundStyle(.white.opacity(0.30))
                .position(x: width * 0.80, y: height * 0.27)

            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 42, weight: .black))
                .foregroundStyle(.white.opacity(0.22))
                .position(x: width * 0.24, y: height * 0.32)

            Circle()
                .fill(.white.opacity(0.18))
                .frame(width: 84, height: 84)
                .overlay {
                    Image(systemName: "circle.grid.cross.fill")
                        .font(.system(size: 30, weight: .black))
                        .foregroundStyle(.white.opacity(0.42))
                }
                .position(x: width * 0.78, y: height * 0.72)
        }
    }

    private func shopDecor(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            decorAsset("bg_awning_green", fallbackSystemName: "storefront.fill")
                .frame(width: 116, height: 74)
                .opacity(0.22)
                .position(x: width * 0.50, y: height * 0.20)

            decorAsset("bg_sign_cup", fallbackSystemName: "cart.fill")
                .frame(width: 62, height: 62)
                .opacity(0.18)
                .position(x: width * 0.22, y: height * 0.28)

            VStack(spacing: 16) {
                ForEach(0..<2, id: \.self) { row in
                    HStack(spacing: 16) {
                        ForEach(0..<3, id: \.self) { column in
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(.white.opacity(row == 0 || column == 1 ? 0.20 : 0.14))
                                .frame(width: 68, height: 54)
                        }
                    }
                }
            }
            .position(x: width * 0.54, y: height * 0.62)

            Capsule()
                .fill(.white.opacity(0.16))
                .frame(width: min(360, width * 0.82), height: 28)
                .position(x: width * 0.50, y: height * 0.78)
        }
    }

    private func closetDecor(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(.white.opacity(0.15))
                .frame(width: 132, height: 210)
                .overlay {
                    HStack(spacing: 1) {
                        Rectangle().fill(.white.opacity(0.16))
                        Rectangle().fill(.white.opacity(0.10))
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
                    Image(systemName: "tshirt.fill")
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.46))
                }
                .position(x: width * 0.22, y: height * 0.58)

            RoundedRectangle(cornerRadius: 38, style: .continuous)
                .fill(.white.opacity(0.12))
                .frame(width: 92, height: 176)
                .overlay {
                    RoundedRectangle(cornerRadius: 38, style: .continuous)
                        .stroke(.white.opacity(0.30), lineWidth: 1)
                }
                .position(x: width * 0.78, y: height * 0.52)

            decorAsset("bg_window", fallbackSystemName: "square.grid.2x2.fill")
                .frame(width: 68, height: 68)
                .opacity(0.18)
                .position(x: width * 0.78, y: height * 0.25)

            HStack(spacing: 18) {
                ForEach(["sparkles", "eyeglasses", "wand.and.stars"], id: \.self) { symbol in
                    Image(systemName: symbol)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(.white.opacity(0.40))
                        .frame(width: 44, height: 44)
                        .background(.white.opacity(0.11), in: Circle())
                }
            }
            .position(x: width * 0.52, y: height * 0.76)
        }
    }

    private func labDecor(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            decorAsset("bg_window_leadlight", fallbackSystemName: "square.grid.2x2.fill")
                .frame(width: 76, height: 76)
                .opacity(0.20)
                .position(x: width * 0.78, y: height * 0.25)

            VStack(spacing: 12) {
                Capsule()
                    .fill(.white.opacity(0.18))
                    .frame(width: 164, height: 16)
                HStack(spacing: 18) {
                    ForEach(["flask.fill", "testtube.2", "atom"], id: \.self) { symbol in
                        Image(systemName: symbol)
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.42))
                    }
                }
            }
            .position(x: width * 0.31, y: height * 0.36)

            ForEach(0..<9, id: \.self) { index in
                Circle()
                    .fill(.white.opacity(0.16))
                    .frame(width: CGFloat(8 + (index % 3) * 6))
                    .position(
                        x: width * CGFloat([0.20, 0.32, 0.74, 0.82, 0.42, 0.66, 0.28, 0.55, 0.88][index]),
                        y: height * CGFloat([0.56, 0.68, 0.46, 0.62, 0.25, 0.74, 0.18, 0.54, 0.38][index])
                    )
            }

            Image(systemName: "sparkles")
                .font(.system(size: 48, weight: .black))
                .foregroundStyle(.white.opacity(0.20))
                .position(x: width * 0.80, y: height * 0.68)
        }
    }

    private func tileGrid(width: CGFloat, height: CGFloat) -> some View {
        ZStack {
            VStack(spacing: max(24, height * 0.075)) {
                ForEach(0..<7, id: \.self) { _ in
                    Rectangle()
                        .fill(.white.opacity(0.12))
                        .frame(height: 1)
                }
            }
            HStack(spacing: max(36, width * 0.14)) {
                ForEach(0..<6, id: \.self) { _ in
                    Rectangle()
                        .fill(.white.opacity(0.09))
                        .frame(width: 1)
                }
            }
        }
        .padding(26)
    }

    private func sinkShape() -> some View {
        VStack(spacing: -4) {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.white.opacity(0.18))
                .frame(height: 46)
                .overlay(alignment: .top) {
                    Capsule()
                        .fill(.white.opacity(0.25))
                        .frame(width: 54, height: 8)
                        .padding(.top, 10)
                }
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(.white.opacity(0.12))
                .frame(width: 28, height: 42)
        }
    }

    private func windowPanel(assetName: String = "bg_window") -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.white.opacity(0.15))
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(.white.opacity(0.34), lineWidth: 1)
                    Rectangle()
                        .fill(.white.opacity(0.18))
                        .frame(width: 1)
                    Rectangle()
                        .fill(.white.opacity(0.18))
                        .frame(height: 1)
                }

            decorAsset(assetName, fallbackSystemName: "square.grid.2x2.fill")
                .padding(10)
                .opacity(0.28)
        }
    }

    private func decorAsset(_ name: String, fallbackSystemName: String? = nil) -> some View {
        DecorAssetImage(name: name, fallbackSystemName: fallbackSystemName)
    }
}

private struct DecorAssetImage: View {
    let name: String
    let fallbackSystemName: String?

    var body: some View {
        Group {
            if AssetLookup.imageExists(name) {
                Image(name)
                    .resizable()
                    .scaledToFit()
            } else if let fallbackSystemName {
                Image(systemName: fallbackSystemName)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.white.opacity(0.72))
                    .padding(8)
            } else {
                Color.clear
            }
        }
    }
}

private var windowShape: some View {
    RoundedRectangle(cornerRadius: 18, style: .continuous)
        .fill(.white.opacity(0.18))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.32), lineWidth: 1)
            Rectangle()
                .fill(.white.opacity(0.22))
                .frame(width: 1)
            Rectangle()
                .fill(.white.opacity(0.22))
                .frame(height: 1)
        }
}

struct FoodTrayView: View {
    @ObservedObject var viewModel: PetViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(FoodCatalog.all) { food in
                    DraggableFoodView(viewModel: viewModel, food: food)
                }
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
        }
        .background(.ultraThinMaterial.opacity(0.92), in: Capsule())
        .overlay {
            Capsule()
                .stroke(.white.opacity(0.34), lineWidth: 1)
        }
        .padding(.horizontal, 14)
        .shadow(color: .black.opacity(0.10), radius: 16, x: 0, y: 10)
    }
}

struct DraggableFoodView: View {
    @ObservedObject var viewModel: PetViewModel
    let food: FoodItem

    private var count: Int {
        viewModel.state.inventory[food.id, default: 0]
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            FoodIconView(food: food, size: 56)
                .padding(4)
                .background(.white.opacity(0.72), in: Circle())
                .overlay {
                    Circle()
                        .stroke(count > 0 ? .white.opacity(0.72) : .white.opacity(0.28), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.10), radius: 8, x: 0, y: 4)

            Text("\(count)")
                .font(.system(size: 11, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .monospacedDigit()
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(count > 0 ? .green : .gray, in: Capsule())
                .offset(x: 4, y: -2)
        }
        .opacity(viewModel.currentlyDraggingFood?.id == food.id ? 0.25 : count > 0 ? 1 : 0.42)
        .gesture(
            DragGesture(minimumDistance: 2, coordinateSpace: .named("gameSpace"))
                .onChanged { value in
                    if viewModel.currentlyDraggingFood == nil {
                        guard viewModel.beginFoodDrag(food, at: value.location) else { return }
                    }

                    guard viewModel.currentlyDraggingFood?.id == food.id else { return }
                    viewModel.updateFoodDrag(location: value.location)
                }
                .onEnded { value in
                    viewModel.endFoodDrag(food, at: value.location)
                }
        )
        .accessibilityLabel("\(food.name), \(count) available")
    }
}

struct FoodIconView: View {
    let food: FoodItem
    var size: CGFloat = 48

    var body: some View {
        Group {
            if AssetLookup.imageExists(food.assetName) {
                Image(food.assetName)
                    .resizable()
                    .scaledToFit()
                    .padding(size * 0.09)
            } else {
                Text(food.emojiFallback)
                    .font(.system(size: size * 0.62))
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(width: size, height: size)
    }
}

struct DraggingFoodOverlay: View {
    @ObservedObject var viewModel: PetViewModel

    var body: some View {
        if let food = viewModel.currentlyDraggingFood, viewModel.dragLocation != .zero {
            FoodIconView(food: food, size: 72)
                .padding(8)
                .background(.white.opacity(0.84), in: Circle())
                .shadow(color: .black.opacity(0.18), radius: 18, x: 0, y: 10)
                .scaleEffect(viewModel.isFoodNearMouth ? 0.9 : 1.0)
                .position(viewModel.dragLocation)
                .allowsHitTesting(false)
                .animation(.spring(response: 0.22, dampingFraction: 0.78), value: viewModel.isFoodNearMouth)
        }
    }
}

struct DraggingToolOverlay: View {
    @ObservedObject var viewModel: PetViewModel

    var body: some View {
        if let tool = viewModel.activeCleaningTool, viewModel.toolDragLocation != .zero {
            Text(tool.icon)
                .font(.system(size: 48))
                .frame(width: 76, height: 76)
                .background(.white.opacity(0.78), in: Circle())
                .shadow(color: .black.opacity(0.16), radius: 14, x: 0, y: 8)
                .position(viewModel.toolDragLocation)
                .allowsHitTesting(false)
        }
    }
}

struct MouthGlowView: View {
    @State private var pulse = false

    var body: some View {
        RoundedRectangle(cornerRadius: 42, style: .continuous)
            .fill(.white.opacity(pulse ? 0.28 : 0.14))
            .frame(width: 126, height: 88)
            .overlay {
                RoundedRectangle(cornerRadius: 42, style: .continuous)
                    .stroke(.white.opacity(pulse ? 0.82 : 0.34), lineWidth: 2)
            }
            .scaleEffect(pulse ? 1.05 : 0.96)
            .animation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true), value: pulse)
            .onAppear { pulse = true }
    }
}

struct ShowerStreamView: View {
    @State private var fall = false

    var body: some View {
        VStack(spacing: 10) {
            ForEach(0..<9, id: \.self) { index in
                Capsule()
                    .fill(.white.opacity(0.55))
                    .frame(width: 4, height: 42)
                    .offset(y: fall ? 22 : -18)
                    .opacity(fall ? 0.25 : 0.8)
                    .animation(.easeInOut(duration: 0.72).repeatForever().delay(Double(index) * 0.04), value: fall)
            }
        }
        .rotationEffect(.degrees(12))
        .onAppear { fall = true }
    }
}

struct SleepingZzzView: View {
    @State private var float = false

    var body: some View {
        VStack(spacing: 6) {
            Text("Zzz")
                .font(.system(size: 22, weight: .black, design: .rounded))
            Text("z")
                .font(.system(size: 14, weight: .black, design: .rounded))
        }
        .foregroundStyle(.white.opacity(0.82))
        .offset(y: float ? -24 : 12)
        .opacity(float ? 0.18 : 1)
        .animation(.easeOut(duration: 2.1).repeatForever(autoreverses: false), value: float)
        .onAppear { float = true }
    }
}

struct InteractiveBallView: View {
    @ObservedObject var viewModel: PetViewModel
    let localPosition: CGPoint

    var body: some View {
        Circle()
            .fill(
                LinearGradient(
                    colors: [.white, Color(red: 0.35, green: 0.70, blue: 1.0)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                Image(systemName: "circle.grid.cross.fill")
                    .font(.system(size: 20, weight: .black))
                    .foregroundStyle(.white.opacity(0.72))
            }
            .frame(width: 62, height: 62)
            .shadow(color: .black.opacity(0.13), radius: 12, x: 0, y: 8)
            .position(localPosition)
            .opacity(viewModel.isDraggingBall ? 0.25 : 1)
            .gesture(
                DragGesture(minimumDistance: 2, coordinateSpace: .named("gameSpace"))
                    .onChanged { value in
                        if !viewModel.isDraggingBall {
                            viewModel.beginBallDrag(at: value.location)
                        }
                        viewModel.updateBallDrag(location: value.location)
                    }
                    .onEnded { value in
                        viewModel.endBallDrag(at: value.location)
                    }
            )
            .onTapGesture {
                viewModel.playBall()
            }
    }
}

struct DraggingBallOverlay: View {
    @ObservedObject var viewModel: PetViewModel

    var body: some View {
        if viewModel.isDraggingBall, viewModel.ballDragLocation != .zero {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [.white, Color(red: 0.35, green: 0.70, blue: 1.0)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay {
                    Image(systemName: "circle.grid.cross.fill")
                        .font(.system(size: 26, weight: .black))
                        .foregroundStyle(.white.opacity(0.75))
                }
                .frame(width: 74, height: 74)
                .shadow(color: .black.opacity(0.18), radius: 16, x: 0, y: 10)
                .position(viewModel.ballDragLocation)
                .allowsHitTesting(false)
        }
    }
}

struct FoodInventoryView: View {
    @ObservedObject var viewModel: PetViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Label("Food Inventory", systemImage: "takeoutbag.and.cup.and.straw.fill")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                Spacer()
                Button("Done") { dismiss() }
            }

            if viewModel.inventoryEntries.isEmpty {
                VStack(spacing: 10) {
                    Text("🍽️")
                        .font(.system(size: 56))
                    Text("No food left")
                        .font(.system(size: 20, weight: .black, design: .rounded))
                    Text("Visit the Shop to buy more.")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 122), spacing: 12)], spacing: 12) {
                        ForEach(viewModel.inventoryEntries, id: \.food.id) { entry in
                            FoodCardView(food: entry.food, footer: "Owned x\(entry.count)")
                        }
                    }
                    .padding(.bottom, 10)
                }
            }
        }
        .padding(22)
        .frame(maxWidth: 540, minHeight: 460)
    }
}

struct FoodCardView: View {
    let food: FoodItem
    let footer: String

    var body: some View {
        VStack(spacing: 8) {
            FoodIconView(food: food, size: 58)
            Text(food.name)
                .font(.system(size: 14, weight: .black, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(footer)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(.secondary)
            if !food.effectSummary.isEmpty {
                Text(food.effectSummary)
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(.white.opacity(0.9), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(.white.opacity(0.45), lineWidth: 1)
        }
    }
}
