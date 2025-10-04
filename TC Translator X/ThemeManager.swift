import SwiftUI
import Combine

// MARK: - ThemeBackground (Farben & Gradients)
enum ThemeBackground: Codable, Equatable {
    case solid(String)
    case linear([String])
    case radial([String])

    private enum CodingKeys: String, CodingKey { case type, colors }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let type = (try? c.decode(String.self, forKey: .type)) ?? "solid"
        let colors = (try? c.decode([String].self, forKey: .colors)) ?? ["#FFFFFF"]

        switch type.lowercased() {
        case "linear": self = .linear(colors)
        case "radial": self = .radial(colors)
        default:       self = .solid(colors.first ?? "#FFFFFF")
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .solid(let hex):
            try c.encode("solid", forKey: .type)
            try c.encode([hex], forKey: .colors)
        case .linear(let list):
            try c.encode("linear", forKey: .type)
            try c.encode(list, forKey: .colors)
        case .radial(let list):
            try c.encode("radial", forKey: .type)
            try c.encode(list, forKey: .colors)
        }
    }

    @ViewBuilder
    func view() -> some View {
        switch self {
        case .solid(let hex):
            Color(hex: hex)
        case .linear(let list):
            LinearGradient(
                colors: list.map { Color(hex: $0) },
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .radial(let list):
            RadialGradient(
                colors: list.map { Color(hex: $0) },
                center: .center,
                startRadius: 5,
                endRadius: 500
            )
        }
    }
}

// MARK: - TranslatorTheme
struct TranslatorTheme: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var background: ThemeBackground
    var textHex: String
    var buttonBackgroundHex: String
    var buttonTextHex: String
    var accentHex: String

    var text: Color { Color(hex: textHex) }
    var buttonBackground: Color { Color(hex: buttonBackgroundHex) }
    var buttonText: Color { Color(hex: buttonTextHex) }
    var accent: Color { Color(hex: accentHex) }

    enum CodingKeys: String, CodingKey {
        case id, name, background, backgroundHex, textHex, buttonBackgroundHex, buttonTextHex, accentHex
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        // ✅ ID sicher dekodieren
        let idString = try container.decode(String.self, forKey: .id)
        guard let uuid = UUID(uuidString: idString) else {
            throw DecodingError.dataCorruptedError(forKey: .id, in: container,
                debugDescription: "ID ist keine gültige UUID")
        }
        id = uuid

        name = try container.decode(String.self, forKey: .name)

        // ✅ background flexibel lesen
        if let backgroundObj = try? container.decode(ThemeBackground.self, forKey: .background) {
            background = backgroundObj
        } else if let hex = try? container.decode(String.self, forKey: .backgroundHex) {
            background = .solid(hex)
        } else {
            background = .solid("#FFFFFF")
        }

        textHex = try container.decode(String.self, forKey: .textHex)
        buttonBackgroundHex = try container.decode(String.self, forKey: .buttonBackgroundHex)
        buttonTextHex = try container.decode(String.self, forKey: .buttonTextHex)
        accentHex = try container.decode(String.self, forKey: .accentHex)
    }

    // falls du auch Encoding brauchst
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id.uuidString, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(background, forKey: .background)
        try c.encode(textHex, forKey: .textHex)
        try c.encode(buttonBackgroundHex, forKey: .buttonBackgroundHex)
        try c.encode(buttonTextHex, forKey: .buttonTextHex)
        try c.encode(accentHex, forKey: .accentHex)
    }
}


// MARK: - ThemeManager
final class ThemeManager: ObservableObject {
    @Published var themes: [TranslatorTheme] = []
    @Published var selectedTheme: TranslatorTheme? {
        didSet { saveSelectedTheme() }
    }

    init() {
        loadThemes()
        loadSelectedTheme()
    }

    func selectTheme(_ theme: TranslatorTheme) {
        selectedTheme = theme
    }

    // MARK: - Private Methoden
    private func loadThemes() {
        guard let url = Bundle.main.url(forResource: "Themes", withExtension: "json") else {
            print("⚠️ Themes.json nicht gefunden")
            return
        }
        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode([TranslatorTheme].self, from: data)
            themes = decoded
        } catch {
            print("⚠️ Fehler beim Laden der Themes: \(error)")
        }
    }

    private func loadSelectedTheme() {
        if let idString = UserDefaults.standard.string(forKey: "selectedThemeId"),
           let id = UUID(uuidString: idString),
           let theme = themes.first(where: { $0.id == id }) {
            selectedTheme = theme
        } else {
            selectedTheme = themes.first
        }
    }

    private func saveSelectedTheme() {
        if let id = selectedTheme?.id {
            UserDefaults.standard.set(id.uuidString, forKey: "selectedThemeId")
        }
    }
}
