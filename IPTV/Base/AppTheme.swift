import SwiftUI

// ============================================================
// MARK: - 1. THEME PROTOCOL
// ============================================================

protocol AppTheme {
    var primaryColor: Color { get }
    var backgroundColor: Color { get }
    var textPrimary: Color { get }
    var textSecondary: Color { get }

    var titleFont: Font { get }
    var bodyFont: Font { get }
    var buttonFont: Font { get }

    var cornerRadius: CGFloat { get }
    var padding: CGFloat { get }
    var buttonHeight: CGFloat { get }
}

// MARK: - 2. THEMES

struct DefaultTheme: AppTheme {
    var primaryColor: Color = .blue
    var backgroundColor: Color = .black
    var textPrimary: Color = .white
    var textSecondary: Color = .gray
    var titleFont: Font = .system(size: 28, weight: .bold)
    var bodyFont: Font = .system(size: 16, weight: .regular)
    var buttonFont: Font = .system(size: 16, weight: .semibold)
    var cornerRadius: CGFloat = 12
    var padding: CGFloat = 16
    var buttonHeight: CGFloat = 50
}

struct DarkRedTheme: AppTheme {
    var primaryColor: Color = .red
    var backgroundColor: Color = Color(red: 0.1, green: 0.05, blue: 0.05)
    var textPrimary: Color = .white
    var textSecondary: Color = Color(red: 1, green: 0.6, blue: 0.6)
    var titleFont: Font = .system(size: 30, weight: .heavy)
    var bodyFont: Font = .system(size: 16, weight: .regular)
    var buttonFont: Font = .system(size: 18, weight: .bold)
    var cornerRadius: CGFloat = 16
    var padding: CGFloat = 20
    var buttonHeight: CGFloat = 56
}

struct LightTheme: AppTheme {
    var primaryColor: Color = .blue
    var backgroundColor: Color = .white
    var textPrimary: Color = .black
    var textSecondary: Color = .gray
    var titleFont: Font = .system(size: 26, weight: .bold)
    var bodyFont: Font = .system(size: 15, weight: .regular)
    var buttonFont: Font = .system(size: 16, weight: .medium)
    var cornerRadius: CGFloat = 10
    var padding: CGFloat = 16
    var buttonHeight: CGFloat = 48
}

// MARK: - 3. ENVIRONMENT

private struct ThemeKey: EnvironmentKey {
    static let defaultValue: AppTheme = DefaultTheme()
}

extension EnvironmentValues {
    var theme: AppTheme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}

extension View {
    /// Gắn theme cho view và tất cả view con
    func appTheme(_ theme: AppTheme) -> some View {
        environment(\.theme, theme)
    }
}

// ============================================================
// MARK: - 4. BASE APP VIEW
// ============================================================

/// Base view full screen — thay thế BaseViewController
/// Mặc định: ẩn status bar, nav bar, home indicator, tràn safe area
/// Tất cả đều có thể override khi khởi tạo
import SwiftUI
import UIKit

// MARK: - SafeArea Helper (fast + stable)
@MainActor
private func currentSafeAreaInsets() -> UIEdgeInsets {
    guard
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
        let window = scene.windows.first(where: { $0.isKeyWindow })
    else { return .zero }

    return window.safeAreaInsets
}

struct BaseAppView<Content: View>: View {
    @Environment(\.theme) private var theme

    var hideStatusBar: Bool
    var hideNavBar: Bool
    var hideHomeIndicator: Bool
    var bgColor: Color?
    var applySafeAreaPadding: Bool
    var safeEdges: Edge.Set   

    let content: (EdgeInsets) -> Content

    @State private var insets: EdgeInsets = .init()

    init(
        hideStatusBar: Bool = true,
        hideNavBar: Bool = true,
        hideHomeIndicator: Bool = true,
        bgColor: Color? = nil,
        applySafeAreaPadding: Bool = false,
        safeEdges: Edge.Set = [.top, .bottom],
        @ViewBuilder content: @escaping (EdgeInsets) -> Content
    ) {
        self.hideStatusBar = hideStatusBar
        self.hideNavBar = hideNavBar
        self.hideHomeIndicator = hideHomeIndicator
        self.bgColor = bgColor
        self.applySafeAreaPadding = applySafeAreaPadding
        self.safeEdges = safeEdges
        self.content = content
    }

    var body: some View {
        ZStack {
            (bgColor ?? theme.backgroundColor)
                .ignoresSafeArea()
            content(insets)
                .padding(.top, applySafeAreaPadding && safeEdges.contains(.top) ? insets.top : 0)
                .padding(.bottom, applySafeAreaPadding && safeEdges.contains(.bottom) ? insets.bottom : 0)
                .padding(.leading, applySafeAreaPadding && safeEdges.contains(.leading) ? insets.leading : 0)
                .padding(.trailing, applySafeAreaPadding && safeEdges.contains(.trailing) ? insets.trailing : 0)
        }
        .onAppear { updateInsetsIfNeeded() }
        .onReceive(NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)) { _ in
            updateInsetsIfNeeded()
        }
        .statusBarHidden(hideStatusBar)
        .persistentSystemOverlays(hideHomeIndicator ? .hidden : .visible)
        .if(hideNavBar) { $0.toolbar(.hidden, for: .navigationBar) }
    }

    @MainActor
    private func updateInsetsIfNeeded() {
        let s = currentSafeAreaInsets()
        let newInsets = EdgeInsets(top: s.top, leading: s.left, bottom: s.bottom, trailing: s.right)
        if insets.top != newInsets.top ||
            insets.leading != newInsets.leading ||
            insets.bottom != newInsets.bottom ||
            insets.trailing != newInsets.trailing {
            insets = newInsets
        }
    }
}

// ============================================================
// MARK: - 5. COMPONENTS
// ============================================================
struct AppText: View {
    let text: String
    var style: Style = .body
    var _color: Color?
    var _font: Font?
    var _size: CGFloat?
    var _weight: Font.Weight?
    var _alignment: TextAlignment = .leading
    var _lineLimit: Int?
    var _lineSpacing: CGFloat = 0
    var _letterSpacing: CGFloat = 0
    var _underline: Bool = false
    var _strikethrough: Bool = false
    var _italic: Bool = false
    var _opacity: Double = 1.0

    @Environment(\.theme) private var theme

    enum Style { case title, body, secondary, caption, headline }

    init(_ text: String, style: Style = .body) {
        self.text = text
        self.style = style
    }

    var body: some View {
        Text(text)
            .font(resolvedFont)
            .italic(_italic)
            .foregroundColor(resolvedColor)
            .multilineTextAlignment(_alignment)
            .lineLimit(_lineLimit)
            .lineSpacing(_lineSpacing)
            .tracking(_letterSpacing)
            .underline(_underline)
            .strikethrough(_strikethrough)
            .opacity(_opacity)
    }

    private var resolvedFont: Font {
        if let _size { return .system(size: _size, weight: _weight ?? .regular) }
        if let _font { return _font }
        switch style {
        case .title: return theme.titleFont
        case .headline: return .system(size: 20, weight: .semibold)
        case .body: return theme.bodyFont
        case .secondary: return theme.bodyFont
        case .caption: return .system(size: 12, weight: .regular)
        }
    }

    private var resolvedColor: Color {
        if let _color { return _color }
        switch style {
        case .title: return theme.textPrimary
        case .headline: return theme.textPrimary
        case .body: return theme.textPrimary
        case .secondary: return theme.textSecondary
        case .caption: return theme.textSecondary
        }
    }

    // MARK: - Chaining Methods

    func textColor(_ color: Color) -> AppText {
        var copy = self; copy._color = color; return copy
    }

    func textSize(_ size: CGFloat) -> AppText {
        var copy = self; copy._size = size; return copy
    }

    func textWeight(_ weight: Font.Weight) -> AppText {
        var copy = self; copy._weight = weight; return copy
    }

    func textFont(_ font: Font) -> AppText {
        var copy = self; copy._font = font; return copy
    }

    func textAlign(_ alignment: TextAlignment) -> AppText {
        var copy = self; copy._alignment = alignment; return copy
    }

    func maxLines(_ limit: Int) -> AppText {
        var copy = self; copy._lineLimit = limit; return copy
    }

    func lineSpacing(_ spacing: CGFloat) -> AppText {
        var copy = self; copy._lineSpacing = spacing; return copy
    }

    func letterSpacing(_ spacing: CGFloat) -> AppText {
        var copy = self; copy._letterSpacing = spacing; return copy
    }

    func underline(_ enabled: Bool = true) -> AppText {
        var copy = self; copy._underline = enabled; return copy
    }

    func strikethrough(_ enabled: Bool = true) -> AppText {
        var copy = self; copy._strikethrough = enabled; return copy
    }

    func italic(_ enabled: Bool = true) -> AppText {
        var copy = self; copy._italic = enabled; return copy
    }

    func textOpacity(_ value: Double) -> AppText {
        var copy = self; copy._opacity = value; return copy
    }
}
// ============================================================
// MARK: - APP BUTTON (Chaining style)
// ============================================================

struct AppButton: View {
    let title: String
    var _style: Style = .primary
    var _isEnabled: Bool = true
    var _bgColor: Color?
    var _textColor: Color?
    var _font: Font?
    var _height: CGFloat?
    var _width: CGFloat?
    var _cornerRadius: CGFloat?
    var _borderColor: Color?
    var _borderWidth: CGFloat = 0
    var _icon: String?
    var _iconPosition: IconPosition = .leading
    var _paddingH: CGFloat?
    var _shadow: Bool = false
    let action: () -> Void

    @Environment(\.theme) private var theme

    enum Style { case primary, secondary, danger, outline, ghost }
    enum IconPosition { case leading, trailing }

    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let _icon, _iconPosition == .leading {
                    Image(systemName: _icon)
                }
                Text(title)
                if let _icon, _iconPosition == .trailing {
                    Image(systemName: _icon)
                }
            }
            .font(resolvedFont)
            .foregroundColor(resolvedTextColor)
            .frame(maxWidth: _width ?? .infinity, minHeight: resolvedHeight)
            .background(resolvedBgColor)
            .cornerRadius(resolvedCornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: resolvedCornerRadius)
                    .stroke(resolvedBorderColor, lineWidth: _borderWidth > 0 ? _borderWidth : (_style == .outline ? 1.5 : 0))
            )
            .if(_shadow) { $0.shadow(color: .black.opacity(0.2), radius: 8, y: 4) }
        }
        .disabled(!_isEnabled)
        .opacity(_isEnabled ? 1 : 0.5)
        .padding(.horizontal, _paddingH ?? theme.padding)
    }

    // Resolved properties
    private var resolvedFont: Font { _font ?? theme.buttonFont }
    private var resolvedHeight: CGFloat { _height ?? theme.buttonHeight }
    private var resolvedCornerRadius: CGFloat { _cornerRadius ?? theme.cornerRadius }

    private var resolvedBgColor: Color {
        if let _bgColor { return _bgColor }
        switch _style {
        case .primary: return theme.primaryColor
        case .secondary: return theme.textSecondary
        case .danger: return .red
        case .outline, .ghost: return .clear
        }
    }

    private var resolvedTextColor: Color {
        if let _textColor { return _textColor }
        switch _style {
        case .outline: return theme.primaryColor
        case .ghost: return theme.textPrimary
        default: return .white
        }
    }

    private var resolvedBorderColor: Color {
        if let _borderColor { return _borderColor }
        return _style == .outline ? theme.primaryColor : .clear
    }

    // MARK: - Chaining

    func style(_ style: Style) -> AppButton { var c = self; c._style = style; return c }
    func enabled(_ value: Bool) -> AppButton { var c = self; c._isEnabled = value; return c }
    func bgColor(_ color: Color) -> AppButton { var c = self; c._bgColor = color; return c }
    func textColor(_ color: Color) -> AppButton { var c = self; c._textColor = color; return c }
    func textFont(_ font: Font) -> AppButton { var c = self; c._font = font; return c }
    func height(_ value: CGFloat) -> AppButton { var c = self; c._height = value; return c }
    func width(_ value: CGFloat) -> AppButton { var c = self; c._width = value; return c }
    func cornerRadius(_ value: CGFloat) -> AppButton { var c = self; c._cornerRadius = value; return c }
    func border(_ color: Color, width: CGFloat = 1.5) -> AppButton { var c = self; c._borderColor = color; c._borderWidth = width; return c }
    func icon(_ name: String, position: IconPosition = .leading) -> AppButton { var c = self; c._icon = name; c._iconPosition = position; return c }
    func paddingH(_ value: CGFloat) -> AppButton { var c = self; c._paddingH = value; return c }
    func shadow(_ enabled: Bool = true) -> AppButton { var c = self; c._shadow = enabled; return c }
}

struct LinearProgressBar: View {
    var progress: CGFloat // 0...1
    var height: CGFloat = 6
    var gradient: [Color] = [.blue, .purple]
    var trackColor: Color = .gray.opacity(0.3)

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(trackColor)

                Capsule()
                    .fill(
                        LinearGradient(colors: gradient, startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(width: geo.size.width * max(0, min(1, progress)))
                    .animation(.easeInOut(duration: 0.25), value: progress)
            }
        }
        .frame(height: height)
    }
}


struct IndeterminateLinearProgressBar: View {
    var height: CGFloat = 6
    var gradient: [Color] = [.cyan, .blue]
    var trackColor: Color = Color.cyan.opacity(0.5)
    var speed: Double = 1.0 // seconds per loop

    @State private var x: CGFloat = -1

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(trackColor)

                Capsule()
                    .fill(
                        LinearGradient(colors: gradient, startPoint: .leading, endPoint: .trailing)
                    )
                    // width of moving segment (adjust like Android feel)
                    .frame(width: geo.size.width * 0.35)
                    // move across
                    .offset(x: x * geo.size.width)
                    .onAppear {
                        x = -0.35
                        withAnimation(.linear(duration: speed).repeatForever(autoreverses: false)) {
                            x = 1.0
                        }
                    }
            }
        }
        .frame(height: height)
        .clipShape(Capsule()) // rounded strokeCap
    }
}
// ============================================================
// MARK: - APP IMAGE (Chaining style)
// ============================================================

import SwiftUI

struct AppImage: View {
    var _systemName: String?
    var _name: String?
    var _url: String?
    var _width: CGFloat?
    var _height: CGFloat?
    var _size: CGFloat = 24
    var _color: Color?
    var _contentMode: ContentMode = .fit
    var _cornerRadius: CGFloat = 0
    var _clipCircle: Bool = false
    var _opacity: Double = 1.0
    var _border: (Color, CGFloat)?
    var _isTemplate: Bool = false

    @Environment(\.theme) private var theme

    init(systemName: String) {
        self._systemName = systemName
        self._isTemplate = true
    }

    init(name: String) {
        self._name = name
        self._size = 24
    }

    var body: some View {
        Group {
            if let _systemName {
                Image(systemName: _systemName)
                    .resizable()
                    .renderingMode(.template)
                    .aspectRatio(contentMode: _contentMode)
                    .frame(width: _width ?? _size, height: _height ?? _size)
                    .foregroundColor(_color ?? theme.textPrimary)

            } else if let _name {
                Image(_name)
                    .resizable()
                    .renderingMode(_isTemplate ? .template : .original)
                    .aspectRatio(contentMode: _contentMode)
                    .frame(width: _width ?? _size, height: _height ?? _size)
                    .foregroundColor(_isTemplate ? (_color ?? theme.textPrimary) : nil)
            }
        }
        .if(_cornerRadius > 0) { $0.cornerRadius(_cornerRadius) }
        .if(_clipCircle) { $0.clipShape(Circle()) }
        .if(_border != nil) { view in
            view.overlay(
                RoundedRectangle(cornerRadius: _clipCircle ? (_width ?? _size) / 2 : _cornerRadius)
                    .stroke(_border!.0, lineWidth: _border!.1)
            )
        }
        .opacity(_opacity)
    }

    // MARK: - Chaining

    func size(_ value: CGFloat) -> AppImage {
        var c = self
        c._size = value
        c._width = value
        c._height = value
        return c
    }

    func width(_ value: CGFloat) -> AppImage {
        var c = self
        c._width = value
        return c
    }

    func height(_ value: CGFloat) -> AppImage {
        var c = self
        c._height = value
        return c
    }

    func frame(_ w: CGFloat, _ h: CGFloat) -> AppImage {
        var c = self
        c._width = w
        c._height = h
        return c
    }

    func color(_ color: Color) -> AppImage {
        var c = self
        c._color = color
        return c
    }

    func tint(_ color: Color) -> AppImage {
        var c = self
        c._color = color
        c._isTemplate = true
        return c
    }

    func original() -> AppImage {
        var c = self
        c._isTemplate = false
        return c
    }

    func template() -> AppImage {
        var c = self
        c._isTemplate = true
        return c
    }

    func contentMode(_ mode: ContentMode) -> AppImage {
        var c = self
        c._contentMode = mode
        return c
    }

    func fill() -> AppImage {
        var c = self
        c._contentMode = .fill
        return c
    }

    func fit() -> AppImage {
        var c = self
        c._contentMode = .fit
        return c
    }

    func cornerRadius(_ value: CGFloat) -> AppImage {
        var c = self
        c._cornerRadius = value
        return c
    }

    func circle() -> AppImage {
        var c = self
        c._clipCircle = true
        return c
    }

    func border(_ color: Color, width: CGFloat = 1.5) -> AppImage {
        var c = self
        c._border = (color, width)
        return c
    }

    func opacity(_ value: Double) -> AppImage {
        var c = self
        c._opacity = value
        return c
    }
}
struct AppSpacer: View {
    var width: CGFloat? = nil
    var height: CGFloat? = nil
    var color: Color? = nil
    init(){}
    /// Spacer dọc (VStack) — AppSpacer(h: 20)
    init(h: CGFloat? = nil, color: Color? = nil) {
        self.height = h
        self.color = color
    }
        
    /// Spacer ngang (HStack) — AppSpacer(w: 20)
    init(w: CGFloat? = nil, color: Color? = nil) {
        self.width = w
        self.color = color
    }

    var body: some View {
        if let color {
            // Có background
            color.frame(
                width: width,
                height: height
            )
        } else if width != nil || height != nil {
            // Kích thước cố định, không màu
            Spacer()
                .frame(width: width, height: height)
        } else {
            // Flexible
            Spacer()
        }
    }
}

/// Đường kẻ ngang
struct AppDivider: View {
    var color: Color = .gray.opacity(0.3)
    var body: some View {
        Rectangle().fill(color).frame(height: 0.5)
    }
}

