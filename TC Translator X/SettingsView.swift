import SwiftUI

struct SettingsView: View {
    @State private var showThemePicker = false
    @EnvironmentObject var themeManager: ThemeManager

    var body: some View {
        let theme = themeManager.selectedTheme

        NavigationStack {
            List {
                Section {
                    Button {
                        showThemePicker = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "paintpalette.fill")
                                .foregroundColor(theme?.accent ?? .blue)
                                .frame(width: 28)

                            Text("Theme ändern")
                                .foregroundColor(theme?.text ?? .primary)

                            Spacer()

                            if let theme = theme {
                                Circle()
                                    .fill(theme.accent)
                                    .frame(width: 20, height: 20)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white.opacity(0.7), lineWidth: 1)
                                    )
                                    .shadow(radius: 2)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .listRowBackground(theme?.buttonBackground ?? Color.gray.opacity(0.2))
                }
            }
            .scrollContentBackground(.hidden) // 🔥 native Listen-Hintergrund ausblenden
            .background(theme?.background.view().ignoresSafeArea())
            .tint(theme?.accent) // Buttons und Navigation-Farben angleichen
            .foregroundColor(theme?.text ?? .primary)
            .sheet(isPresented: $showThemePicker) {
                ThemePickerView()
                    .environmentObject(themeManager)
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(ThemeManager())
}
