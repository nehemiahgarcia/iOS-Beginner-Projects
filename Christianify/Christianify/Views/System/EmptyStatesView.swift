import SwiftUI

struct EmptyStatesView: View {
    let title: String
    let message: String
    let systemImage: String
    let buttonTitle: String
    let action: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: systemImage)
                .font(.system(size: 46, weight: .light))
                .foregroundStyle(SanctuaryTheme.gold)

            VStack(spacing: 8) {
                Text(title)
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(SanctuaryTheme.textSecondary)
                    .multilineTextAlignment(.center)
            }

            Button(action: action) {
                Text(buttonTitle)
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .foregroundStyle(.black)
                    .background(SanctuaryTheme.gold, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .glassCard(cornerRadius: 24)
    }
}
