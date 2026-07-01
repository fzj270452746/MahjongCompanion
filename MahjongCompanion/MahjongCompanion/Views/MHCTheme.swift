//
//  MHCTheme.swift
//  MahjongCompanion
//
//  Centralised design tokens: colors, fonts, spacing, corner radius.
//  Uses dynamic system colors so dark mode works automatically.
//

import UIKit

enum MHCDesign {

    // MARK: Spacing
    enum Spacing {
        static let card: CGFloat = 16
        static let section: CGFloat = 24
        static let item: CGFloat = 12
        static let cornerRadius: CGFloat = 16
        static let smallRadius: CGFloat = 10
    }

    // MARK: Fonts
    enum Font {
        static func largeTitle() -> UIFont { .systemFont(ofSize: 32, weight: .bold) }
        static func title() -> UIFont { .systemFont(ofSize: 24, weight: .semibold) }
        static func section() -> UIFont { .systemFont(ofSize: 20, weight: .semibold) }
        static func body() -> UIFont { .systemFont(ofSize: 16, weight: .regular) }
        static func bodyMedium() -> UIFont { .systemFont(ofSize: 16, weight: .medium) }
        static func caption() -> UIFont { .systemFont(ofSize: 13, weight: .regular) }
        static func captionBold() -> UIFont { .systemFont(ofSize: 13, weight: .semibold) }
    }

    // MARK: Colors

    enum Color {
        /// App background — slightly off the system background for depth.
        static var background: UIColor {
            UIColor { trait in
                trait.userInterfaceStyle == .dark
                    ? UIColor(red: 0.07, green: 0.08, blue: 0.10, alpha: 1)
                    : UIColor(red: 0.95, green: 0.96, blue: 0.98, alpha: 1)
            }
        }

        /// Card surface.
        static var surface: UIColor {
            UIColor { trait in
                trait.userInterfaceStyle == .dark
                    ? UIColor(red: 0.13, green: 0.14, blue: 0.17, alpha: 1)
                    : UIColor.white
            }
        }

        static var surfaceElevated: UIColor {
            UIColor { trait in
                trait.userInterfaceStyle == .dark
                    ? UIColor(red: 0.17, green: 0.18, blue: 0.22, alpha: 1)
                    : UIColor(red: 0.98, green: 0.98, blue: 1.0, alpha: 1)
            }
        }

        static var primary: UIColor {
            UIColor { trait in
                trait.userInterfaceStyle == .dark
                    ? UIColor(red: 0.40, green: 0.62, blue: 1.0, alpha: 1)
                    : UIColor(red: 0.13, green: 0.42, blue: 0.92, alpha: 1)
            }
        }

        static var accent: UIColor {
            UIColor { trait in
                trait.userInterfaceStyle == .dark
                    ? UIColor(red: 0.95, green: 0.55, blue: 0.35, alpha: 1)
                    : UIColor(red: 0.90, green: 0.42, blue: 0.22, alpha: 1)
            }
        }

        static var jade: UIColor {
            UIColor { trait in
                trait.userInterfaceStyle == .dark
                    ? UIColor(red: 0.30, green: 0.78, blue: 0.55, alpha: 1)
                    : UIColor(red: 0.10, green: 0.60, blue: 0.40, alpha: 1)
            }
        }

        static var textPrimary: UIColor { .label }
        static var textSecondary: UIColor { .secondaryLabel }
        static var separator: UIColor { .separator }

        static var favorite: UIColor {
            UIColor { trait in
                trait.userInterfaceStyle == .dark
                    ? UIColor(red: 1.0, green: 0.78, blue: 0.30, alpha: 1)
                    : UIColor(red: 0.96, green: 0.70, blue: 0.10, alpha: 1)
            }
        }
    }

    // MARK: Gradients

    static func headerGradientColors() -> [CGColor] {
        return [
            UIColor(red: 0.13, green: 0.42, blue: 0.92, alpha: 1).cgColor,
            UIColor(red: 0.36, green: 0.24, blue: 0.78, alpha: 1).cgColor
        ]
    }
}
