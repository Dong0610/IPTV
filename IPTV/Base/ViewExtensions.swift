import SwiftUI

// ============================================================
// MARK: - SIZE
// ============================================================

extension View {
    func size(_ width: CGFloat, _ height: CGFloat) -> some View { frame(width: width, height: height) }
    func size(_ value: CGFloat) -> some View { frame(width: value, height: value) }
    func fullWidth() -> some View { frame(maxWidth: .infinity) }
    func fullHeight() -> some View { frame(maxHeight: .infinity) }
    func fullSize() -> some View { frame(maxWidth: .infinity, maxHeight: .infinity) }
    func minWidth(_ value: CGFloat) -> some View { frame(minWidth: value) }
    func maxWidth(_ value: CGFloat) -> some View { frame(maxWidth: value) }
    func minHeight(_ value: CGFloat) -> some View { frame(minHeight: value) }
    func maxHeight(_ value: CGFloat) -> some View { frame(maxHeight: value) }
    func widthPercent(_ percent: CGFloat) -> some View { frame(width: percent.widthPercent) }
    func heightPercent(_ percent: CGFloat) -> some View { frame(height: percent.heightPercent) }
    func sizePercent(w: CGFloat, h: CGFloat) -> some View { frame(width: w.widthPercent, height: h.heightPercent) }
    func aspectRatio(_ ratio: CGFloat) -> some View { self.aspectRatio(ratio, contentMode: .fit) }
}

// ============================================================
// MARK: - PADDING
// ============================================================

extension View {
    func paddingH(_ value: CGFloat) -> some View { padding(.horizontal, value) }
    func paddingV(_ value: CGFloat) -> some View { padding(.vertical, value) }
    func paddingTop(_ value: CGFloat) -> some View { padding(.top, value) }
    func paddingBottom(_ value: CGFloat) -> some View { padding(.bottom, value) }
    func paddingLeading(_ value: CGFloat) -> some View { padding(.leading, value) }
    func paddingTrailing(_ value: CGFloat) -> some View { padding(.trailing, value) }
    func paddingAll(_ value: CGFloat) -> some View { padding(value) }
    func paddingStatusBar() -> some View { padding(.top, Screen.statusBarHeight) }
    func paddingBottomBar() -> some View { padding(.bottom, Screen.bottomBarHeight) }
    func paddingSafeArea() -> some View { padding(.top, Screen.statusBarHeight).padding(.bottom, Screen.bottomBarHeight) }
    func padding(top: CGFloat = 0, leading: CGFloat = 0, bottom: CGFloat = 0, trailing: CGFloat = 0) -> some View {
        padding(.top, top)
            .padding(.leading, leading)
            .padding(.bottom, bottom)
            .padding(.trailing, trailing)
    }
}

// ============================================================
// MARK: - ALIGNMENT
// ============================================================

extension View {
    func alignLeft() -> some View { frame(maxWidth: .infinity, alignment: .leading) }
    func alignRight() -> some View { frame(maxWidth: .infinity, alignment: .trailing) }
    func alignCenter() -> some View { frame(maxWidth: .infinity, alignment: .center) }
    func alignTop() -> some View { frame(maxHeight: .infinity, alignment: .top) }
    func alignBottom() -> some View { frame(maxHeight: .infinity, alignment: .bottom) }
    func alignTopLeft() -> some View { frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading) }
    func alignTopRight() -> some View { frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing) }
    func alignBottomLeft() -> some View { frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading) }
    func alignBottomRight() -> some View { frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing) }
    func centerInParent() -> some View { frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center) }
}

// ============================================================
// MARK: - BACKGROUND
// ============================================================

extension View {
    func bgColor(_ color: Color) -> some View { background(color) }

    func bgGradient(_ colors: Color..., startPoint: UnitPoint = .top, endPoint: UnitPoint = .bottom) -> some View {
        background(LinearGradient(colors: colors, startPoint: startPoint, endPoint: endPoint))
    }

    func bgGradientH(_ colors: Color...) -> some View {
        background(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
    }

    func bgGradientDiagonal(_ colors: Color...) -> some View {
        background(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
    }

    func bgRadialGradient(_ colors: Color...) -> some View {
        background(RadialGradient(colors: colors, center: .center, startRadius: 0, endRadius: 300))
    }

    func bgAngularGradient(_ colors: Color...) -> some View {
        background(AngularGradient(colors: colors, center: .center))
    }

    func bgImage(_ name: String, contentMode: ContentMode = .fill) -> some View {
        background(Image(name).resizable().aspectRatio(contentMode: contentMode))
    }

    func bgBlur(style: UIBlurEffect.Style = .systemUltraThinMaterial) -> some View {
        background(.ultraThinMaterial)
    }

    func bgColorRadius(_ color: Color, radius: CGFloat) -> some View {
        background(RoundedRectangle(cornerRadius: radius).fill(color))
    }

    func bgGradientRadius(_ colors: [Color], radius: CGFloat, startPoint: UnitPoint = .top, endPoint: UnitPoint = .bottom) -> some View {
        background(
            RoundedRectangle(cornerRadius: radius)
                .fill(LinearGradient(colors: colors, startPoint: startPoint, endPoint: endPoint))
        )
    }
}

// ============================================================
// MARK: - BORDER
// ============================================================

extension View {
    func border(_ color: Color, width: CGFloat = 1) -> some View {
        overlay(RoundedRectangle(cornerRadius: 0).stroke(color, lineWidth: width))
    }

    func borderRadius(_ color: Color, width: CGFloat = 1, radius: CGFloat) -> some View {
        overlay(RoundedRectangle(cornerRadius: radius).stroke(color, lineWidth: width))
    }

    func borderBottom(_ color: Color = .gray.opacity(0.3), width: CGFloat = 1) -> some View {
        overlay(Rectangle().fill(color).frame(height: width), alignment: .bottom)
    }

    func borderTop(_ color: Color = .gray.opacity(0.3), width: CGFloat = 1) -> some View {
        overlay(Rectangle().fill(color).frame(height: width), alignment: .top)
    }

    func borderLeading(_ color: Color = .gray.opacity(0.3), width: CGFloat = 1) -> some View {
        overlay(Rectangle().fill(color).frame(width: width), alignment: .leading)
    }

    func borderTrailing(_ color: Color = .gray.opacity(0.3), width: CGFloat = 1) -> some View {
        overlay(Rectangle().fill(color).frame(width: width), alignment: .trailing)
    }

    func borderCircle(_ color: Color, width: CGFloat = 1) -> some View {
        overlay(Circle().stroke(color, lineWidth: width))
    }

    func borderDash(_ color: Color, width: CGFloat = 1, radius: CGFloat = 0, dash: [CGFloat] = [5, 3]) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: radius)
                .stroke(color, style: StrokeStyle(lineWidth: width, dash: dash))
        )
    }

    func borderGradient(_ colors: [Color], width: CGFloat = 1, radius: CGFloat = 0) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: radius)
                .stroke(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing), lineWidth: width)
        )
    }
}

// ============================================================
// MARK: - CORNER RADIUS
// ============================================================

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCornerShape(radius: radius, corners: corners))
    }
    func cornerRadiusTop(_ radius: CGFloat) -> some View { cornerRadius(radius, corners: [.topLeft, .topRight]) }
    func cornerRadiusBottom(_ radius: CGFloat) -> some View { cornerRadius(radius, corners: [.bottomLeft, .bottomRight]) }
    func cornerRadiusLeft(_ radius: CGFloat) -> some View { cornerRadius(radius, corners: [.topLeft, .bottomLeft]) }
    func cornerRadiusRight(_ radius: CGFloat) -> some View { cornerRadius(radius, corners: [.topRight, .bottomRight]) }
    func circle() -> some View { clipShape(Circle()) }
    func capsule() -> some View { clipShape(Capsule()) }
}

struct RoundedCornerShape: Shape {
    var radius: CGFloat
    var corners: UIRectCorner
    func path(in rect: CGRect) -> Path {
        Path(UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius)).cgPath)
    }
}

// ============================================================
// MARK: - SHADOW
// ============================================================

extension View {
    func shadowSmall() -> some View { shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2) }
    func shadowMedium() -> some View { shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4) }
    func shadowLarge() -> some View { shadow(color: .black.opacity(0.2), radius: 16, x: 0, y: 8) }
    func shadowColor(_ color: Color, radius: CGFloat = 8, x: CGFloat = 0, y: CGFloat = 4) -> some View {
        shadow(color: color, radius: radius, x: x, y: y)
    }
    func innerShadow(_ color: Color = .black.opacity(0.1), radius: CGFloat = 4) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: 0)
                .stroke(color, lineWidth: radius)
                .blur(radius: radius)
                .mask(self)
        )
    }
}

// ============================================================
// MARK: - GESTURE
// ============================================================

extension View {
    func onTap(debounce interval: Double = 0.4, action: @escaping () -> Void) -> some View {
        modifier(DebounceTapModifier(interval: interval, action: action))
    }

    func onLongPress(debounce interval: Double = 0.4, action: @escaping () -> Void) -> some View {
        modifier(DebounceLongPressModifier(interval: interval, action: action))
    }

    func singleTouch() -> some View {
        simultaneousGesture(TapGesture().onEnded { })
            .modifier(SingleTouchModifier())
    }

    func onSafeTap(interval: Double = 0.4, action: @escaping () -> Void) -> some View {
        onTapGesture {
            guard TapGuard.shared.tryTap(interval: interval) else { return }
            action()
        }
    }

    func safeButton(interval: Double = 0.4, action: @escaping () -> Void) -> some View {
        modifier(SafeButtonModifier(interval: interval, action: action))
    }

    func onDoubleTap(action: @escaping () -> Void) -> some View {
        onTapGesture(count: 2, perform: action)
    }

    func onSwipe(left: (() -> Void)? = nil, right: (() -> Void)? = nil, up: (() -> Void)? = nil, down: (() -> Void)? = nil) -> some View {
        gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    let h = value.translation.width
                    let v = value.translation.height
                    if abs(h) > abs(v) {
                        if h < 0 { left?() } else { right?() }
                    } else {
                        if v < 0 { up?() } else { down?() }
                    }
                }
        )
    }
}

// ============================================================
// MARK: - GESTURE MODIFIERS
// ============================================================

struct DebounceTapModifier: ViewModifier {
    let interval: Double
    let action: () -> Void
    @State private var isEnabled = true

    func body(content: Content) -> some View {
        content.onTapGesture {
            guard isEnabled else { return }
            isEnabled = false
            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + interval) { isEnabled = true }
        }
    }
}

struct DebounceLongPressModifier: ViewModifier {
    let interval: Double
    let action: () -> Void
    @State private var isEnabled = true

    func body(content: Content) -> some View {
        content.onLongPressGesture {
            guard isEnabled else { return }
            isEnabled = false
            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + interval) { isEnabled = true }
        }
    }
}

struct SingleTouchModifier: ViewModifier {
    func body(content: Content) -> some View {
        content.overlay(SingleTouchView())
    }
}

struct SingleTouchView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let view = SingleTouchUIView()
        view.backgroundColor = .clear
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
}

class SingleTouchUIView: UIView {
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        isExclusiveTouch = true
        isMultipleTouchEnabled = false
    }
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? { nil }
}

final class TapGuard {
    static let shared = TapGuard()
    private var isLocked = false
    private init() {}

    func tryTap(interval: Double = 0.4) -> Bool {
        guard !isLocked else { return false }
        isLocked = true
        DispatchQueue.main.asyncAfter(deadline: .now() + interval) { [weak self] in self?.isLocked = false }
        return true
    }
}

struct SafeButtonModifier: ViewModifier {
    let interval: Double
    let action: () -> Void

    func body(content: Content) -> some View {
        Button {
            guard TapGuard.shared.tryTap(interval: interval) else { return }
            action()
        } label: { content }
    }
}

// ============================================================
// MARK: - ANIMATION
// ============================================================

extension View {
    func fadeIn(_ condition: Bool, duration: Double = 0.3) -> some View {
        opacity(condition ? 1 : 0)
            .animation(.easeInOut(duration: duration), value: condition)
    }

    func fadeInUp(_ condition: Bool, duration: Double = 0.3, offset: CGFloat = 20) -> some View {
        self.offset(y: condition ? 0 : offset)
            .opacity(condition ? 1 : 0)
            .animation(.easeOut(duration: duration), value: condition)
    }

    func fadeInDown(_ condition: Bool, duration: Double = 0.3, offset: CGFloat = 20) -> some View {
        self.offset(y: condition ? 0 : -offset)
            .opacity(condition ? 1 : 0)
            .animation(.easeOut(duration: duration), value: condition)
    }

    func fadeInLeft(_ condition: Bool, duration: Double = 0.3, offset: CGFloat = 20) -> some View {
        self.offset(x: condition ? 0 : -offset)
            .opacity(condition ? 1 : 0)
            .animation(.easeOut(duration: duration), value: condition)
    }

    func fadeInRight(_ condition: Bool, duration: Double = 0.3, offset: CGFloat = 20) -> some View {
        self.offset(x: condition ? 0 : offset)
            .opacity(condition ? 1 : 0)
            .animation(.easeOut(duration: duration), value: condition)
    }

    func slideUp(_ condition: Bool) -> some View {
        offset(y: condition ? 0 : 50)
            .opacity(condition ? 1 : 0)
            .animation(.easeOut(duration: 0.3), value: condition)
    }

    func scaleOnTap() -> some View {
        modifier(ScaleOnTapModifier())
    }

    func pulse(_ condition: Bool) -> some View {
        scaleEffect(condition ? 1.05 : 1.0)
            .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: condition)
    }

    func shake(_ condition: Bool) -> some View {
        offset(x: condition ? -5 : 0)
            .animation(.default.repeatCount(5, autoreverses: true).speed(4), value: condition)
    }

    func rotate(_ condition: Bool, degrees: Double = 360) -> some View {
        rotationEffect(.degrees(condition ? degrees : 0))
            .animation(.easeInOut(duration: 0.5), value: condition)
    }

    func delayAppear(_ delay: Double, action: @escaping () -> Void) -> some View {
        onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: action)
        }
    }
}

struct ScaleOnTapModifier: ViewModifier {
    @State private var isPressed = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isPressed)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in isPressed = true }
                    .onEnded { _ in isPressed = false }
            )
    }
}

// ============================================================
// MARK: - VISIBILITY & CONDITIONAL
// ============================================================

extension View {
    @ViewBuilder
    func visible(_ condition: Bool) -> some View {
        if condition { self }
    }

    func hidden(_ isHidden: Bool) -> some View {
        opacity(isHidden ? 0 : 1)
    }

    @ViewBuilder
    func `if`<T: View>(_ condition: Bool, transform: (Self) -> T) -> some View {
        if condition { transform(self) } else { self }
    }

    @ViewBuilder
    func ifElse<TrueContent: View, FalseContent: View>(
        _ condition: Bool,
        ifTrue: (Self) -> TrueContent,
        ifFalse: (Self) -> FalseContent
    ) -> some View {
        if condition { ifTrue(self) } else { ifFalse(self) }
    }

    func onFirstAppear(_ action: @escaping () -> Void) -> some View {
        modifier(OnFirstAppearModifier(action: action))
    }
}

struct OnFirstAppearModifier: ViewModifier {
    let action: () -> Void
    @State private var hasAppeared = false

    func body(content: Content) -> some View {
        content.onAppear {
            guard !hasAppeared else { return }
            hasAppeared = true
            action()
        }
    }
}
