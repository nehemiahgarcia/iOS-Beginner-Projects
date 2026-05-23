import SwiftUI

struct PetImageView: View {
    let imageName: String
    let adjustment: ReactionImageAdjustment
    let isSleeping: Bool
    let size: CGFloat
    let onTap: () -> Void

    @State private var idle = false

    init(
        imageName: String,
        adjustment: ReactionImageAdjustment,
        isSleeping: Bool,
        size: CGFloat = 320,
        onTap: @escaping () -> Void
    ) {
        self.imageName = imageName
        self.adjustment = adjustment
        self.isSleeping = isSleeping
        self.size = size
        self.onTap = onTap
    }

    var body: some View {
        ZStack {
            croppedImage
                .scaleEffect(adjustment.scale)
                .offset(x: adjustment.xOffset, y: adjustment.yOffset)
        }
        .frame(width: size, height: size)
        .scaleEffect(idle ? (isSleeping ? 1.012 : 1.025) : (isSleeping ? 0.994 : 0.985))
        .offset(y: idle ? (isSleeping ? -2 : -7) : (isSleeping ? 2 : 4))
        .rotationEffect(.degrees(isSleeping ? 0 : (idle ? 0.8 : -0.7)))
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
        .animation(.easeInOut(duration: isSleeping ? 2.8 : 1.65).repeatForever(autoreverses: true), value: idle)
        .onAppear {
            idle = true
        }
        .shadow(color: .black.opacity(0.16), radius: 18, x: 0, y: 14)
    }

    private var croppedImage: some View {
        let imageSize = size * 0.9
        let visibleWidth = max(24, imageSize - adjustment.cropLeft - adjustment.cropRight)
        let visibleHeight = max(24, imageSize - adjustment.cropTop - adjustment.cropBottom)

        return ZStack {
            Image(imageName)
                .resizable()
                .scaledToFit()
                .frame(width: imageSize, height: imageSize)
                .offset(
                    x: (adjustment.cropLeft - adjustment.cropRight) / 2,
                    y: (adjustment.cropTop - adjustment.cropBottom) / 2
                )
        }
        .frame(width: visibleWidth, height: visibleHeight)
        .clipped()
        .frame(width: imageSize, height: imageSize)
    }
}

struct AccessoryOverlayView: View {
    let selectedIds: [String]
    var size: CGFloat = 320

    var body: some View {
        ZStack {
            if selectedIds.contains("cap") {
                accessory("🧢", size: size * 0.18, x: -size * 0.01, y: -size * 0.35)
            }

            if selectedIds.contains("shades") {
                accessory("😎", size: size * 0.13, x: 0, y: -size * 0.11)
                    .opacity(0.92)
            }

            if selectedIds.contains("bow") {
                accessory("🎀", size: size * 0.14, x: size * 0.24, y: -size * 0.29)
            }

            if selectedIds.contains("star_pin") {
                accessory("⭐", size: size * 0.11, x: -size * 0.29, y: size * 0.09)
            }
        }
        .frame(width: size, height: size)
        .allowsHitTesting(false)
    }

    private func accessory(_ text: String, size: CGFloat, x: CGFloat, y: CGFloat) -> some View {
        Text(text)
            .font(.system(size: size))
            .shadow(color: .black.opacity(0.22), radius: 2, x: 0, y: 2)
            .offset(x: x, y: y)
    }
}

struct CleaningBubblesView: View {
    @State private var float = false

    var body: some View {
        ZStack {
            ForEach(0..<18, id: \.self) { index in
                Circle()
                    .stroke(.white.opacity(0.86), lineWidth: 1.6)
                    .background(Circle().fill(.cyan.opacity(0.12)))
                    .frame(width: CGFloat(14 + (index % 5) * 7))
                    .offset(
                        x: CGFloat((index % 6) * 44 - 110),
                        y: CGFloat((index / 6) * 58 - 20) + (float ? -66 : 20)
                    )
                    .opacity(float ? 0.06 : 0.92)
                    .animation(.easeOut(duration: 1.25).delay(Double(index) * 0.035), value: float)
            }
        }
        .frame(width: 320, height: 320)
        .onAppear { float = true }
    }
}
