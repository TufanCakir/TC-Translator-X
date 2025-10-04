import SwiftUI

struct RootTabView: View {
    @StateObject private var themeManager = ThemeManager()

    var body: some View {
        TabView {
            // ✅ Tab 1: Lernen / Rechner
            NavigationStack {
                TranslatorView()
            }
            .tabItem {
                Label("Rechner", systemImage: "plus.slash.minus")
            }

            // ✅ Tab 2: Einstellungen
            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("Einstellungen", systemImage: "gearshape.fill")
            }
        }
        // 🔥 ganz wichtig: ThemeManager global bereitstellen
        .environmentObject(themeManager)
    }
}

#Preview {
    RootTabView()
}
