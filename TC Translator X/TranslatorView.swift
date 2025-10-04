import SwiftUI
import Translation

struct TranslatorView: View {
    @EnvironmentObject var themeManager: ThemeManager
    @State private var input = ""
    @State private var showTranslator = false
    
    @AppStorage("translationHistory") private var historyData: Data = Data()
    @State private var showHistory = false

    // Verlauf decodieren
    var history: [TranslationItem] {
        (try? JSONDecoder().decode([TranslationItem].self, from: historyData)) ?? []
    }

    var body: some View {
        let theme = themeManager.selectedTheme

        NavigationStack {
            VStack(spacing: 20) {
                
                // Eingabe
                TextField("Zu übersetzenden Text eingeben…", text: $input)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill((theme?.buttonBackground ?? .gray).opacity(0.15))
                    )
                    .foregroundColor(theme?.text ?? .primary)
                    .padding(.horizontal)

                // Übersetzen Button
                if !input.isEmpty {
                    Button {
                        saveToHistory()
                        showTranslator = true
                    } label: {
                        Label("Übersetzen", systemImage: "globe")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(theme?.buttonBackground ?? .blue)
                            .foregroundColor(theme?.buttonText ?? .white)
                            .cornerRadius(10)
                            .padding(.horizontal)
                    }
                    .translationPresentation(isPresented: $showTranslator, text: input)
                }

                Spacer()
            }
            .background(theme?.background.view().ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showHistory = true
                    } label: {
                        Image(systemName: "clock.arrow.circlepath")
                            .foregroundColor(theme?.accent ?? .blue)
                    }
                }
            }
            .sheet(isPresented: $showHistory) {
                NavigationStack {
                    List(history.reversed()) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.input)
                                .font(.headline)
                                .foregroundColor(theme?.text ?? .primary)
                            Text(item.output)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                    .navigationTitle("Verlauf")
                    .presentationDetents([.medium, .large])
                }
            }
        }
    }

    // MARK: - Verlauf speichern
    private func saveToHistory() {
        guard !input.isEmpty else { return }
        var h = history
        let newItem = TranslationItem(input: input, output: input) // Apple Translator gibt keinen Output zurück
        if !h.contains(newItem) {
            h.append(newItem)
            if h.count > 50 { h.removeFirst() }
            historyData = (try? JSONEncoder().encode(h)) ?? Data()
        }
    }
}

// MARK: - TranslationItem für History
struct TranslationItem: Codable, Identifiable, Equatable {
    let id: UUID
    let input: String
    let output: String

    init(id: UUID = UUID(), input: String, output: String) {
        self.id = id
        self.input = input
        self.output = output
    }
}

#Preview {
    TranslatorView()
        .environmentObject(ThemeManager())
}
