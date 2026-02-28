import SwiftUI

// ============================================================
// MARK: - SCREEN
// ============================================================

struct Screen {
    private static var window: UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first
    }

    static var bounds: CGRect { window?.windowScene?.screen.bounds ?? .zero }
    static var width: CGFloat { bounds.width }
    static var height: CGFloat { bounds.height }
    static var safeArea: UIEdgeInsets { window?.safeAreaInsets ?? .zero }
    static var statusBarHeight: CGFloat { safeArea.top }
    static var bottomBarHeight: CGFloat { safeArea.bottom }
    static var scale: CGFloat { window?.windowScene?.screen.scale ?? 1.0 }

    static var isSmallDevice: Bool { width < 375 }
    static var isIPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }
    static var hasNotch: Bool { statusBarHeight > 20 }
}

// ============================================================
// MARK: - CGFLOAT
// ============================================================

extension CGFloat {
    var widthPercent: CGFloat { Screen.width * self / 100 }
    var heightPercent: CGFloat { Screen.height * self / 100 }
    /// Scale theo width (base iPhone 15 - 393pt)
    var sw: CGFloat { Screen.width / 393 * self }
    /// Scale theo height (base iPhone 15 - 852pt)
    var sh: CGFloat { Screen.height / 852 * self }
}

// ============================================================
// MARK: - INT
// ============================================================

extension Int {
    var widthPercent: CGFloat { CGFloat(self).widthPercent }
    var heightPercent: CGFloat { CGFloat(self).heightPercent }
    var sw: CGFloat { CGFloat(self).sw }
    var sh: CGFloat { CGFloat(self).sh }
    var cgFloat: CGFloat { CGFloat(self) }
    var double: Double { Double(self) }
}

// ============================================================
// MARK: - DOUBLE
// ============================================================

extension Double {
    var widthPercent: CGFloat { CGFloat(self).widthPercent }
    var heightPercent: CGFloat { CGFloat(self).heightPercent }
    var sw: CGFloat { CGFloat(self).sw }
    var sh: CGFloat { CGFloat(self).sh }
    var cgFloat: CGFloat { CGFloat(self) }
    var int: Int { Int(self) }
}

// ============================================================
// MARK: - FONT
// ============================================================

extension Font {
    static func adaptive(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size.sw, weight: weight)
    }

    static func customAdaptive(name: String, size: CGFloat) -> Font {
        .custom(name, size: size.sw)
    }
}

// ============================================================
// MARK: - COLOR
// ============================================================

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }

    init(r: Int, g: Int, b: Int, a: Double = 1.0) {
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: a)
    }

    static var random: Color {
        Color(r: Int.random(in: 0...255), g: Int.random(in: 0...255), b: Int.random(in: 0...255))
    }

    func lighter(by percent: Double = 0.2) -> Color {
        adjust(by: abs(percent))
    }

    func darker(by percent: Double = 0.2) -> Color {
        adjust(by: -abs(percent))
    }

    private func adjust(by percent: Double) -> Color {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a)
        return Color(.sRGB,
            red: min(Double(r) + percent, 1.0),
            green: min(Double(g) + percent, 1.0),
            blue: min(Double(b) + percent, 1.0),
            opacity: Double(a)
        )
    }
}
