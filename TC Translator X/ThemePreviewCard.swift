import SwiftUI

struct ThemePreviewCard: View {
    let theme: TranslatorTheme
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                theme.background.view()
                    .frame(height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? theme.accent : Color.gray.opacity(0.3), lineWidth: 3)
                    )

                VStack(spacing: 6) {
                    Text(theme.name)
                        .font(.headline)
                        .foregroundColor(theme.text)
                        .shadow(radius: 2)

                    Text("Accent")
                        .font(.caption2)
                        .foregroundColor(theme.accent)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(theme.buttonBackground.opacity(0.8))
                        .clipShape(Capsule())
                }
            }

            if isSelected {
                Label("Aktiv", systemImage: "checkmark.circle.fill")
                    .foregroundColor(theme.accent)
                    .font(.footnote.bold())
                    .transition(.opacity.combined(with: .scale))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
    }
}
