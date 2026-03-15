import UIKit
import SwiftUI
import Combine

struct InnerPadding: Equatable {
    var top: CGFloat
    var left: CGFloat
    var right: CGFloat
    var bottom: CGFloat
    var keyboardHeight: CGFloat

    init(
        top: CGFloat = 0,
        left: CGFloat = 0,
        right: CGFloat = 0,
        bottom: CGFloat = 0,
        keyboardHeight: CGFloat = 0
    ) {
        self.top = top
        self.left = left
        self.right = right
        self.bottom = bottom
        self.keyboardHeight = keyboardHeight
    }

    static let zero = InnerPadding()
    static func all(_ v: CGFloat) -> Self { .init(top: v, left: v, right: v, bottom: v) }
    static func horizontal(_ v: CGFloat) -> Self { .init(left: v, right: v) }
    static func vertical(_ v: CGFloat) -> Self { .init(top: v, bottom: v) }
    static func top(_ v: CGFloat) -> Self { .init(top: v) }
    static func bottom(_ v: CGFloat) -> Self { .init(bottom: v) }
    static func left(_ v: CGFloat) -> Self { .init(left: v) }
    static func right(_ v: CGFloat) -> Self { .init(right: v) }

    var effectiveBottom: CGFloat {
        keyboardHeight > 0 ? keyboardHeight : bottom
    }
}

final class KeyboardObserver: ObservableObject {
    @Published var keyboardHeight: CGFloat = 0

    init() {
        NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)
            .compactMap { $0.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect }
            .map { frame -> CGFloat in
                guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                      let window = scene.windows.first else { return 0 }
                return frame.origin.y >= window.frame.height ? 0 : frame.height
            }
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .assign(to: &$keyboardHeight)
    }
}

final class SafeAreaProvider {
    static var windowSafeArea: UIEdgeInsets {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = scene.windows.first else {
            return .zero
        }
        return window.safeAreaInsets
    }
}

struct BaseScreen<Content: View>: View {
    let lightStatus: Bool
    let hideStatusBar: Bool
    let content: (InnerPadding) -> Content

    @StateObject private var keyboard = KeyboardObserver()

    var body: some View {
        GeometryReader { geo in
            let windowSafe = SafeAreaProvider.windowSafeArea
            let safeTop = hideStatusBar
                ? Swift.max(windowSafe.top, geo.safeAreaInsets.top)
                : geo.safeAreaInsets.top

            let padding = InnerPadding(
                top: safeTop + 8,
                left: geo.safeAreaInsets.leading,
                right: geo.safeAreaInsets.trailing,
                bottom: geo.safeAreaInsets.bottom,
                keyboardHeight: keyboard.keyboardHeight
            )

            content(padding)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .onTapGesture { hideKeyboard() }
                .background(Color.white)
                .ignoresSafeArea()
        }
        .preferredColorScheme(lightStatus ? .light : .dark)
        .statusBarHidden(hideStatusBar)
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil
        )
    }
}

class BaseViewController<Content: View>: UIViewController {

    let pref = AppPrefeence()
    let lightStatus: Bool
    let isHideStatusBar: Bool
    private let rootContent: (InnerPadding, UIViewController) -> Content
    private var hostingController: UIViewController?

    init(
        lightStatus: Bool = true,
        hideStatusBar: Bool = true,
        @ViewBuilder content: @escaping (InnerPadding, UIViewController) -> Content
    ) {
        self.lightStatus = lightStatus
        self.isHideStatusBar = hideStatusBar
        self.rootContent = content
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var prefersStatusBarHidden: Bool {
        isHideStatusBar
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        lightStatus ? .darkContent : .lightContent
    }

    open func initialize() {}
    open func listenerResult() {}
    open func isFinishFistFlow() -> Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()
        initialize()
        setupHosting()
        listenerResult()
    }

    open func appLanguageCode() -> String {
        let saved = pref.languageCode.trimmingCharacters(in: .whitespacesAndNewlines)
        if !saved.isEmpty { return saved }
        return Locale.current.language.languageCode?.identifier ?? LanguageHelper.langCodeDefault
    }

    open func isRTL() -> Bool {
        Locale.Language(identifier: appLanguageCode()).characterDirection == .rightToLeft
    }

    private func setupHosting() {
        let rootContent = self.rootContent

        let screen = BaseScreen(
            lightStatus: lightStatus,
            hideStatusBar: isHideStatusBar
        ) { [weak self] padding in
            rootContent(padding, self ?? UIViewController())
        }
        .environment(\.layoutDirection, isRTL() ? .rightToLeft : .leftToRight)

        let hosting = UIHostingController(rootView: screen)
        hosting.safeAreaRegions = []
        addChild(hosting)
        hosting.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hosting.view)

        NSLayoutConstraint.activate([
            hosting.view.topAnchor.constraint(equalTo: view.topAnchor),
            hosting.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        hosting.didMove(toParent: self)
        hostingController = hosting
    }
}

extension BaseViewController {

    func push<V: View>(_ view: V, animated: Bool = true) {
        navigationController?.pushViewController(
            UIHostingController(rootView: view), animated: animated
        )
    }

    func push(_ vc: UIViewController, animated: Bool = true) {
        navigationController?.pushViewController(vc, animated: animated)
    }

    func pushAndRemoveCurrent(_ vc: UIViewController, animated: Bool = true) {
        guard let nav = navigationController else { return }
        var stack = nav.viewControllers
        stack.removeAll { $0 === self }
        stack.append(vc)
        nav.setViewControllers(stack, animated: animated)
    }

    func pushAndRemoveCurrent<V: View>(_ view: V, animated: Bool = true) {
        pushAndRemoveCurrent(UIHostingController(rootView: view), animated: animated)
    }

    func pushAndClearAll(_ vc: UIViewController, animated: Bool = true) {
        guard let nav = navigationController else { return }
        nav.setViewControllers([vc], animated: animated)
    }

    func pushAndClearAll<V: View>(_ view: V, animated: Bool = true) {
        pushAndClearAll(UIHostingController(rootView: view), animated: animated)
    }

    func replaceWith(_ vc: UIViewController, animated: Bool = true) {
        guard let nav = navigationController else { return }
        var stack = nav.viewControllers
        if !stack.isEmpty { stack.removeLast() }
        stack.append(vc)
        nav.setViewControllers(stack, animated: animated)
    }

    func setAsRoot(animated: Bool = true) {
        guard let nav = navigationController else { return }
        nav.setViewControllers([self], animated: animated)
    }

    func presentScreen<V: View>(
        _ view: V,
        style: UIModalPresentationStyle = .automatic,
        animated: Bool = true
    ) {
        let vc = UIHostingController(rootView: view)
        vc.modalPresentationStyle = style
        present(vc, animated: animated)
    }

    func presentScreen(
        _ vc: UIViewController,
        style: UIModalPresentationStyle = .automatic,
        animated: Bool = true
    ) {
        vc.modalPresentationStyle = style
        present(vc, animated: animated)
    }

    func finish(animated: Bool = true) {
        if let nav = navigationController, nav.viewControllers.first != self {
            nav.popViewController(animated: animated)
        } else {
            dismiss(animated: animated)
        }
    }

    func finishToRoot(animated: Bool = true) {
        navigationController?.popToRootViewController(animated: animated)
    }
}

class AppViewController: BaseViewController<AnyView> {
    init<V: View>(
        lightStatus: Bool = true,
        hideStatusBar: Bool = true,
        @ViewBuilder content: @escaping (InnerPadding, UIViewController) -> V
    ) {
        super.init(lightStatus: lightStatus, hideStatusBar: hideStatusBar) { padding, vc in
            AnyView(content(padding, vc))
        }
    }
}

extension UIViewController {
    func asPreview() -> some View {
        UIViewControllerPreviewWrapper(vc: self)
    }
}

private struct UIViewControllerPreviewWrapper: UIViewControllerRepresentable {
    let vc: UIViewController
    func makeUIViewController(context: Context) -> UIViewController { vc }
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
