//
//  MHCThemeManager.swift
//  MahjongCompanion
//
//  Owns appearance (light/dark/system), language label and haptics setting.
//  Persisted via UserDefaults per the spec.
//

import UIKit

final class MHCThemeManager {

    static let shared = MHCThemeManager()
    private init() {}

    enum Appearance: Int, CaseIterable {
        case light = 0
        case dark = 1
        case system = 2

        var title: String {
            switch self {
            case .light: return "Light"
            case .dark: return "Dark"
            case .system: return "System"
            }
        }
    }

    private enum Keys {
        static let appearance = "MHC.appearance"
        static let haptics = "MHC.haptics"
        static let language = "MHC.language"
    }

    private let defaults = UserDefaults.standard
    private weak var window: UIWindow?

    // MARK: Stored properties

    var appearance: Appearance {
        get { Appearance(rawValue: defaults.integer(forKey: Keys.appearance)) ?? .system }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.appearance)
            applyStoredTheme()
        }
    }

    var hapticsEnabled: Bool {
        get {
            if defaults.object(forKey: Keys.haptics) == nil { return true }
            return defaults.bool(forKey: Keys.haptics)
        }
        set { defaults.set(newValue, forKey: Keys.haptics) }
    }

    var language: String {
        get { defaults.string(forKey: Keys.language) ?? "English" }
        set { defaults.set(newValue, forKey: Keys.language) }
    }

    var currentInterfaceStyle: UIUserInterfaceStyle {
        switch appearance {
        case .light: return .light
        case .dark: return .dark
        case .system: return .unspecified
        }
    }

    // MARK: Window binding

    func registerWindow(_ window: UIWindow) {
        self.window = window
        applyStoredTheme()
    }

    func applyStoredTheme() {
        window?.overrideUserInterfaceStyle = currentInterfaceStyle
    }

    // MARK: Haptics

    func tapFeedback() {
        guard hapticsEnabled else { return }
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()
    }

    func successFeedback() {
        guard hapticsEnabled else { return }
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
    }

    func errorFeedback() {
        guard hapticsEnabled else { return }
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.error)
    }
}
