import Foundation
import SwiftUI

struct DebugAlignmentView: View {
    @ObservedObject var viewModel: PetViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedReaction = "normal"

    private let reactions = [
        "normal",
        "happy",
        "hungry_sad",
        "sleepy",
        "dirty",
        "annoyed",
        "eating_open",
        "chewing",
        "sleeping"
    ]

    private var adjustment: ReactionImageAdjustment {
        viewModel.adjustment(for: selectedReaction)
    }

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Label("Debug Alignment", systemImage: "slider.horizontal.3")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                Spacer()
                Button("Done") { dismiss() }
            }

            Picker("Reaction", selection: $selectedReaction) {
                ForEach(reactions, id: \.self) { reaction in
                    Text(reaction).tag(reaction)
                }
            }
            .pickerStyle(.menu)

            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(.yellow.opacity(0.24))
                PetImageView(
                    imageName: selectedReaction,
                    adjustment: adjustment,
                    isSleeping: selectedReaction == "sleeping",
                    onTap: { }
                )
            }
            .frame(height: 340)

            adjustmentSlider(title: "Scale", value: adjustment.scale, range: 0.65...1.35, step: 0.01) {
                viewModel.setAdjustment(for: selectedReaction, scale: $0)
            }

            adjustmentSlider(title: "X Offset", value: adjustment.xOffset, range: -90...90, step: 1) {
                viewModel.setAdjustment(for: selectedReaction, xOffset: $0)
            }

            adjustmentSlider(title: "Y Offset", value: adjustment.yOffset, range: -90...90, step: 1) {
                viewModel.setAdjustment(for: selectedReaction, yOffset: $0)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                adjustmentSlider(title: "Crop Left", value: adjustment.cropLeft, range: 0...50, step: 1) {
                    viewModel.setAdjustment(for: selectedReaction, cropLeft: $0)
                }

                adjustmentSlider(title: "Crop Right", value: adjustment.cropRight, range: 0...50, step: 1) {
                    viewModel.setAdjustment(for: selectedReaction, cropRight: $0)
                }

                adjustmentSlider(title: "Crop Top", value: adjustment.cropTop, range: 0...50, step: 1) {
                    viewModel.setAdjustment(for: selectedReaction, cropTop: $0)
                }

                adjustmentSlider(title: "Crop Bottom", value: adjustment.cropBottom, range: 0...50, step: 1) {
                    viewModel.setAdjustment(for: selectedReaction, cropBottom: $0)
                }
            }

            Button {
                viewModel.resetAdjustment(for: selectedReaction)
            } label: {
                Label("Reset Current Reaction", systemImage: "arrow.counterclockwise")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.white)
            .background(.red.gradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            Text("Adjustments are saved to UserDefaults automatically.")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .padding(22)
        .frame(maxWidth: 540, minHeight: 620)
    }

    private func adjustmentSlider(
        title: String,
        value: CGFloat,
        range: ClosedRange<CGFloat>,
        step: CGFloat,
        onChange: @escaping (CGFloat) -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .black, design: .rounded))
                Spacer()
                Text(formatValue(value, isScale: title == "Scale"))
                    .monospacedDigit()
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Slider(
                value: Binding(
                    get: { Double(value) },
                    set: { onChange(CGFloat($0)) }
                ),
                in: Double(range.lowerBound)...Double(range.upperBound),
                step: Double(step)
            )
        }
    }

    private func formatValue(_ value: CGFloat, isScale: Bool) -> String {
        isScale ? String(format: "%.2f", Double(value)) : String(format: "%.0f", Double(value))
    }
}
