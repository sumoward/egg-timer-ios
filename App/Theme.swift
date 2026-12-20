import SwiftUI
import UIKit

enum EggTheme {
    static let background = Color(
        UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.11, green: 0.10, blue: 0.09, alpha: 1)
                : UIColor(red: 0.98, green: 0.96, blue: 0.93, alpha: 1)
        }
    )

    static let cardBackground = Color(
        UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.17, green: 0.16, blue: 0.14, alpha: 1)
                : UIColor(red: 1.0, green: 0.99, blue: 0.97, alpha: 1)
        }
    )

    static let cardBorder = Color(
        UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.28, green: 0.26, blue: 0.23, alpha: 1)
                : UIColor(red: 0.89, green: 0.85, blue: 0.78, alpha: 1)
        }
    )

    static let primaryText = Color(
        UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.96, green: 0.94, blue: 0.90, alpha: 1)
                : UIColor(red: 0.14, green: 0.12, blue: 0.10, alpha: 1)
        }
    )

    static let secondaryText = Color(
        UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.72, green: 0.69, blue: 0.64, alpha: 1)
                : UIColor(red: 0.42, green: 0.38, blue: 0.33, alpha: 1)
        }
    )

    static let yolkAccent = Color(red: 0.85, green: 0.55, blue: 0.10)
    static let iceAccent = Color(red: 0.18, green: 0.49, blue: 0.61)
    static let doneAccent = Color(red: 0.22, green: 0.55, blue: 0.33)
}
