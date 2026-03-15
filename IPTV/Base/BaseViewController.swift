import UIKit
import SwiftUI

class BaseViewController<Content: View, Dialog: View>: UIViewController {

    private let lightStatus: Bool
    private let rootContent: (InnerPadding, UIViewController) -> Content
    private let dialogContent: () -> Dialog
    private var hostingController: UIHostingController<BaseScreen<Content, Dialog>>?

    init(
        lightStatus: Bool = true,
        @ViewBuilder content: @escaping (InnerPadding, UIViewController) -> Content,
        @ViewBuilder dialog: @escaping () -> Dialog = { EmptyView() as! Dialog }
    ) {
        self.lightStatus = lightStatus
        self.rootContent = content
        self.dialogContent = dialog
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    open func initialize() {
    }

    open func listenerResult() {
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        initialize()
        setupHosting()
    }

    private func setupHosting() {
        let swiftUIView = BaseScreen(
            lightStatus: lightStatus,
            content: { [weak self] innerPadding in
                guard let self else {
                    return self!.rootContent(innerPadding, UIViewController())
                }
                return self.rootContent(innerPadding, self)
            },
            dialog: dialogContent
        )

        let hosting = UIHostingController(rootView: swiftUIView)

        addChild(hosting)
        view.addSubview(hosting.view)
        hosting.view.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            hosting.view.topAnchor.constraint(equalTo: view.topAnchor),
            hosting.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hosting.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hosting.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        hosting.didMove(toParent: self)
        self.hostingController = hosting
    }

    func push<Destination: View>(_ destination: Destination, animated: Bool = true) {
        let vc = UIHostingController(rootView: destination)
        navigationController?.pushViewController(vc, animated: animated)
    }

    func presentScreen<Destination: View>(_ destination: Destination, animated: Bool = true) {
        let vc = UIHostingController(rootView: destination)
        present(vc, animated: animated)
    }

    func finish(animated: Bool = true) {
        if let navigationController, navigationController.viewControllers.first != self {
            navigationController.popViewController(animated: animated)
        } else {
            dismiss(animated: animated)
        }
    }

    func finishToRoot(animated: Bool = true) {
        navigationController?.popToRootViewController(animated: animated)
    }
}

// MARK: - Preview Helper

extension UIViewController {
    func asPreview() -> some View {
        UIViewControllerPreviewWrapper(vc: self)
    }
}

class AppViewController: BaseViewController<AnyView> {
    init<V: View>(
        lightStatus: Bool = true,
        @ViewBuilder content: @escaping (InnerPadding, UIViewController,) -> V
    ) {
        super.init(lightStatus: lightStatus) { padding , vc
            AnyView(content(padding, vc))
        }
    }
}

private struct UIViewControllerPreviewWrapper: UIViewControllerRepresentable {
    let vc: UIViewController

    func makeUIViewController(context: Context) -> UIViewController {
        vc
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}
