import SwiftUI

struct ThemePickerView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    // Filtered Themes (wenn Suche aktiv ist)
    private var filteredThemes: [TranslatorTheme] {
        if searchText.isEmpty { return themeManager.themes }
        return themeManager.themes.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(filteredThemes) { theme in
                        ThemePreviewCard(
                            theme: theme,
                            isSelected: theme.id == themeManager.selectedTheme?.id
                        )
                        .onTapGesture {
                            withAnimation(.spring()) {
                                themeManager.selectTheme(theme)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Theme auswählen")
            .searchable(text: $searchText, prompt: "Theme suchen")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Label("Zurück", systemImage: "chevron.backward")
                    }
                }
            }
        }
    }
}
