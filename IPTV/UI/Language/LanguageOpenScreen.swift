import SwiftUI

class LanguageOpenScreen: AppViewController {

    private let screenType: LanguageScreenType
    let selectedItem: LanguageItem?

    init(
        screenType: LanguageScreenType = .loading,
        selectedItem: LanguageItem? = nil
    ) {
        self.screenType = screenType
        self.selectedItem = selectedItem
        let langList = LanguageOpenScreen.buildLanguageList()

        super.init(lightStatus: true) { padding, vc in
            LanguageOpenContent(
                padding: padding,
                langScreenType: screenType,
                vc: vc,
                langItemArr: langList,
                initialSelectedItem: selectedItem,
                onDone: { selected in

                }
            )
        }
    }

    override func initialize() {
        navigationController?.setNavigationBarHidden(true, animated: false)
    }

    static func buildLanguageList() -> [LanguageItem] {
        var list = languageList
        list.sortBy(\.name)
        list.move(where: { $0.id == LanguageHelper.langCodeDefault }, to: 0)
        return list
    }
}


struct LanguageOpenContent: View {
    let padding: InnerPadding
    let langScreenType: LanguageScreenType
    let vc: UIViewController
    let langItemArr: [LanguageItem]
    let onDone: (LanguageItem) -> Void

    @State private var currentLang: LanguageItem?

    init(
        padding: InnerPadding,
        langScreenType: LanguageScreenType,
        vc: UIViewController,
        langItemArr: [LanguageItem],
        initialSelectedItem: LanguageItem? = nil,
        onDone: @escaping (LanguageItem) -> Void
    ) {
        self.padding = padding
        self.langScreenType = langScreenType
        self.vc = vc
        self.langItemArr = langItemArr
        self.onDone = onDone
        self._currentLang = State(initialValue: initialSelectedItem)
    }

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                headerView
                    .padding(.horizontal, 16)
                    .padding(.top, padding.top)

                switch langScreenType {
                case .loading:
                    Text("may_constant_ads".localized)
                        .foregroundColor(.black)
                        .font(.system(size: 12, weight: .regular))
                        .padding(.top, 12)
                        .padding(.bottom, 8)

                    IndeterminateLinearProgressBar(
                        height: 6,
                        gradient: [.cyan, .blue],
                        trackColor: Color.cyan.opacity(0.5),
                        speed: 0.9
                    )
                    .padding(.horizontal, geo.size.width * 0.1)

                case .language1, .language2:
                    EmptyView()
                }

                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 0) {
                            ForEach(langItemArr) { item in
                                languageRow(item: item)
                                    .id(item.id)
                                    .onTapGesture { handleTap(item) }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, Swift.max(padding.bottom, 16))
                        .padding(.top, 12)
                    }
                    .onAppear {
                        if let selected = currentLang {
                            proxy.scrollTo(selected.id, anchor: .center)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }

    private var headerView: some View {
        HStack(spacing: 0) {
            AppText("language".localized)
                .textColor(.black)
                .textSize(18)
                .textWeight(.bold)

            Spacer()

            if langScreenType == .language2 {
                AppImage(name: "ic_app_done")
                    .tint(.black)
                    .frame(width: 24, height: 24)
                    .onTapGesture {
                        guard let lang = currentLang else { return }
                        onDone(lang)
                    }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func languageRow(item: LanguageItem) -> some View {
        HStack(spacing: 12) {
            Image(item.asset)
                .resizable()
                .scaledToFill()
                .frame(width: 28, height: 28)
                .clipShape(Circle())

            Text(item.name)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.black)

            Spacer()

            Text(item.id)
                .font(.system(size: 12))
                .foregroundColor(.gray)

            if currentLang?.id == item.id {
                Image(systemName: "checkmark")
                    .foregroundColor(.blue)
                    .font(.system(size: 14, weight: .bold))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 52)
        .background(currentLang?.id == item.id ? Color.blue.opacity(0.05) : Color.clear)
        .contentShape(Rectangle())
    }

    private func handleTap(_ item: LanguageItem) {
        switch langScreenType {
        case .loading:
            break
        case .language1:
            (vc as? AppViewController)?.pushAndClearAll(
                Language2Screen(selectedItem: item),
                animated: false
            )
        case .language2:
            currentLang = item
        }
    }
}

#Preview {
    LanguageOpenScreen().asPreview()
}
