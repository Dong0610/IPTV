import Foundation
import Combine
import SwiftUI

// ============================================================
// MARK: - 1. LISTENER (Tương đương OnPreferenceChangeListener)
// ============================================================

protocol OnPreferenceChangeListener: AnyObject {
    func onPreferenceChanged(key: String)
}

// ============================================================
// MARK: - 2. SHARED PREFERENCE (Tương đương class SharedPreference)
// ============================================================

final class SharedPreference {

    // MARK: - Singleton (giống companion object INSTANCE)

    static let shared = SharedPreference()
    private let defaults = UserDefaults.standard
    private let gson = JSONEncoder()
    private let fromGson = JSONDecoder()

    private init() {}

    // MARK: - Listener (giống onValueChange)

    private weak var onValueChange: OnPreferenceChangeListener?

    func registerListener(_ listener: OnPreferenceChangeListener) {
        self.onValueChange = listener
    }

    func unRegisterListener() {
        self.onValueChange = nil
    }

    // MARK: - Delegate (giống ReadWriteProperty - by prefs.boolean())

    /// Boolean — giống `fun boolean(key, default): ReadWriteProperty`
    func boolean(key: String, defaultValue: Bool = false) -> StorageProperty<Bool> {
        StorageProperty(key: key, defaultValue: defaultValue, prefs: self)
    }

    /// String — giống `fun string(key, default): ReadWriteProperty`
    func string(key: String, defaultValue: String = "") -> StorageProperty<String> {
        StorageProperty(key: key, defaultValue: defaultValue, prefs: self)
    }

    /// Int — giống `fun int(key, default): ReadWriteProperty`
    func int(key: String, defaultValue: Int = 0) -> StorageProperty<Int> {
        StorageProperty(key: key, defaultValue: defaultValue, prefs: self)
    }

    /// Double — giống `fun double(key, default): ReadWriteProperty`
    func double(key: String, defaultValue: Double = 0.0) -> StorageProperty<Double> {
        StorageProperty(key: key, defaultValue: defaultValue, prefs: self)
    }

    /// Float — giống `fun float(key, default): ReadWriteProperty`
    func float(key: String, defaultValue: Float = 0.0) -> StorageProperty<Float> {
        StorageProperty(key: key, defaultValue: defaultValue, prefs: self)
    }

    // MARK: - Codable Object (giống `fun dataObject()` dùng Gson)

    func dataObject<T: Codable>(key: String, defaultValue: T) -> CodableProperty<T> {
        CodableProperty(key: key, defaultValue: defaultValue, prefs: self)
    }

    /// List — giống `fun list(key, default): ReadWriteProperty`
    func list<T: Codable>(key: String, defaultValue: [T] = []) -> CodableProperty<[T]> {
        CodableProperty(key: key, defaultValue: defaultValue, prefs: self)
    }

    // MARK: - PreferenceProperty (giống class PreferenceProperty với liveData + flow)

    func preferenceOf<T: Equatable>(key: String, defaultValue: T) -> PreferenceProperty<T> {
        PreferenceProperty(key: key, defaultValue: defaultValue, prefs: self)
    }

    // MARK: - Raw Get/Set

    func getValue<T>(forKey key: String, defaultValue: T) -> T {
        defaults.object(forKey: key) as? T ?? defaultValue
    }

    func setValue<T>(_ value: T, forKey key: String) {
        defaults.set(value, forKey: key)
        onValueChange?.onPreferenceChanged(key: key)
    }

    func getCodable<T: Codable>(forKey key: String, defaultValue: T) -> T {
        guard let data = defaults.data(forKey: key) else { return defaultValue }
        return (try? fromGson.decode(T.self, from: data)) ?? defaultValue
    }

    func setCodable<T: Codable>(_ value: T, forKey key: String) {
        if let data = try? gson.encode(value) {
            defaults.set(data, forKey: key)
            onValueChange?.onPreferenceChanged(key: key)
        }
    }

    // MARK: - Flow (giống fun flow() dùng callbackFlow)

    /// Trả về Combine Publisher — tương đương Kotlin Flow
    func flow<T>(key: String, defaultValue: T) -> AnyPublisher<T, Never> {
        NotificationCenter.default
            .publisher(for: UserDefaults.didChangeNotification, object: defaults)
            .map { [weak self] _ in
                self?.getValue(forKey: key, defaultValue: defaultValue) ?? defaultValue
            }
            .prepend(getValue(forKey: key, defaultValue: defaultValue))
            .removeDuplicates(by: { "\($0)" == "\($1)" })
            .eraseToAnyPublisher()
    }

    // MARK: - Clear (giống fun clear())

    func clear() {
        let domain = Bundle.main.bundleIdentifier ?? ""
        defaults.removePersistentDomain(forName: domain)
        defaults.synchronize()
    }
}

// ============================================================
// MARK: - 3. STORAGE PROPERTY (Giống ReadWriteProperty cho primitive)
// ============================================================

/// Dùng cho Bool, Int, String, Double, Float
/// Giống `by prefs.boolean(key, default)` trong Kotlin
@dynamicMemberLookup
final class StorageProperty<T> {
    let key: String
    let defaultValue: T
    private weak var prefs: SharedPreference?

    init(key: String, defaultValue: T, prefs: SharedPreference) {
        self.key = key
        self.defaultValue = defaultValue
        self.prefs = prefs
    }

    var value: T {
        get { prefs?.getValue(forKey: key, defaultValue: defaultValue) ?? defaultValue }
        set { prefs?.setValue(newValue, forKey: key) }
    }

    /// Flow — tương đương Kotlin Flow
    var flow: AnyPublisher<T, Never> {
        prefs?.flow(key: key, defaultValue: defaultValue)
            ?? Just(defaultValue).eraseToAnyPublisher()
    }

    subscript<U>(dynamicMember keyPath: KeyPath<T, U>) -> U {
        value[keyPath: keyPath]
    }
}

// ============================================================
// MARK: - 4. CODABLE PROPERTY (Giống dataObject / list dùng Gson)
// ============================================================

/// Dùng cho Codable objects và List
/// Giống `by prefs.dataObject(key, default)` trong Kotlin
final class CodableProperty<T: Codable> {
    let key: String
    let defaultValue: T
    private weak var prefs: SharedPreference?

    init(key: String, defaultValue: T, prefs: SharedPreference) {
        self.key = key
        self.defaultValue = defaultValue
        self.prefs = prefs
    }

    var value: T {
        get { prefs?.getCodable(forKey: key, defaultValue: defaultValue) ?? defaultValue }
        set { prefs?.setCodable(newValue, forKey: key) }
    }
}

// ============================================================
// MARK: - 5. PREFERENCE PROPERTY (Giống class PreferenceProperty)
// ============================================================

/// Kết hợp value + flow — giống PreferenceProperty trong Kotlin
/// Có thể observe bằng Combine
final class PreferenceProperty<T: Equatable> {
    let key: String
    let defaultValue: T
    private weak var prefs: SharedPreference?

    init(key: String, defaultValue: T, prefs: SharedPreference) {
        self.key = key
        self.defaultValue = defaultValue
        self.prefs = prefs
    }

    var value: T {
        get { prefs?.getValue(forKey: key, defaultValue: defaultValue) ?? defaultValue }
        set { prefs?.setValue(newValue, forKey: key) }
    }

    /// Tương đương LiveData / Flow trong Android
    var publisher: AnyPublisher<T, Never> {
        prefs?.flow(key: key, defaultValue: defaultValue)
            ?? Just(defaultValue).eraseToAnyPublisher()
    }
}

// ============================================================
// MARK: - 6. @STORAGE PROPERTY WRAPPER (Cách khai báo nhanh)
// ============================================================

/// Dùng trong class riêng để khai báo property 1 dòng
/// Giống `var isFirst by prefs.boolean("key", true)`
@propertyWrapper
struct Storage<T> {
    let key: String
    let defaultValue: T

    var wrappedValue: T {
        get { SharedPreference.shared.getValue(forKey: key, defaultValue: defaultValue) }
        set { SharedPreference.shared.setValue(newValue, forKey: key) }
    }
}

@propertyWrapper
struct CodableStorage<T: Codable> {
    let key: String
    let defaultValue: T

    var wrappedValue: T {
        get { SharedPreference.shared.getCodable(forKey: key, defaultValue: defaultValue) }
        set { SharedPreference.shared.setCodable(newValue, forKey: key) }
    }
}
//
//// ============================================================
//// MARK: - 1. Khai báo giống Android (by prefs.boolean / string...)
//// ============================================================
//
///// Giống file PreferenceHelper.kt bên Android
//final class PreferenceHelper {
//    static let shared = PreferenceHelper()
//    private let prefs = SharedPreference.shared
//    private init() {}
//
//    // Cách 1: Dùng StorageProperty — giống `by prefs.boolean()`
//    lazy var isFirstLaunch = prefs.boolean(key: "is_first_launch", defaultValue: true)
//    lazy var isFinishFirstFlow = prefs.boolean(key: "is_finish_first_flow", defaultValue: false)
//    lazy var isFinishOnboarding = prefs.boolean(key: "is_finish_onboarding", defaultValue: false)
//    lazy var isPremium = prefs.boolean(key: "is_premium", defaultValue: false)
//    lazy var isDarkMode = prefs.boolean(key: "is_dark_mode", defaultValue: true)
//    lazy var isUfo = prefs.boolean(key: "is_ufo", defaultValue: false)
//
//    lazy var userName = prefs.string(key: "user_name", defaultValue: "")
//    lazy var userEmail = prefs.string(key: "user_email", defaultValue: "")
//    lazy var userLanguage = prefs.string(key: "user_language", defaultValue: "vi")
//
//    lazy var adClickCount = prefs.int(key: "ad_click_count", defaultValue: 0)
//    lazy var appOpenCount = prefs.int(key: "app_open_count", defaultValue: 0)
//
//    // Cách 2: Dùng CodableProperty — giống `by prefs.list()` / `prefs.dataObject()`
//    lazy var selectedFeatures = prefs.list(key: "selected_features", defaultValue: [String]())
//
//    // Cách 3: Dùng PreferenceProperty — có flow (Combine publisher)
//    lazy var darkModePref = prefs.preferenceOf(key: "is_dark_mode", defaultValue: true)
//}
//
//// ============================================================
//// MARK: - 2. Cách dùng — So sánh Android vs Swift
//// ============================================================
//
///*
// ┌──────────────────────────────────────────────────────────┐
// │  ANDROID (Kotlin)                                        │
// ├──────────────────────────────────────────────────────────┤
// │  val prefs = SharedPreference.getInstance()              │
// │  var isFirst by prefs.boolean("is_first", true)          │
// │  isFirst = false                                         │
// │  println(isFirst)                                        │
// ├──────────────────────────────────────────────────────────┤
// │  SWIFT                                                   │
// ├──────────────────────────────────────────────────────────┤
// │  let helper = PreferenceHelper.shared                    │
// │  helper.isFirstLaunch.value = false                      │
// │  print(helper.isFirstLaunch.value)                       │
// └──────────────────────────────────────────────────────────┘
//
// ┌──────────────────────────────────────────────────────────┐
// │  ANDROID — List                                          │
// ├──────────────────────────────────────────────────────────┤
// │  var features by prefs.list<String>("features")          │
// │  features = listOf("Video AI", "Chat AI")                │
// ├──────────────────────────────────────────────────────────┤
// │  SWIFT                                                   │
// ├──────────────────────────────────────────────────────────┤
// │  helper.selectedFeatures.value = ["Video AI", "Chat AI"] │
// │  print(helper.selectedFeatures.value)                    │
// └──────────────────────────────────────────────────────────┘
//
// ┌──────────────────────────────────────────────────────────┐
// │  ANDROID — Flow                                          │
// ├──────────────────────────────────────────────────────────┤
// │  prefs.flow("is_dark_mode", true).collect { value ->     │
// │      updateTheme(value)                                  │
// │  }                                                       │
// ├──────────────────────────────────────────────────────────┤
// │  SWIFT — Combine                                         │
// ├──────────────────────────────────────────────────────────┤
// │  helper.isDarkMode.flow                                  │
// │      .sink { value in updateTheme(value) }               │
// │      .store(in: &cancellables)                           │
// └──────────────────────────────────────────────────────────┘
//*/
//
//// ============================================================
//// MARK: - 3. Dùng trong ViewController / SwiftUI
//// ============================================================
//
//// ---------- Trong SwiftUI View ----------
//
//struct HomeScreen: View {
//    let helper = PreferenceHelper.shared
//    @State private var showOnboarding = false
//
//    var body: some View {
//        BaseAppView { insets in
//            VStack {
//                AppText("Xin chào \(helper.userName.value)", style: .title)
//
//                if helper.isPremium.value {
//                    AppText("Premium Member", style: .secondary)
//                }
//
//                AppButton("Bắt đầu") {
//                    helper.isFinishFirstFlow.value = true
//                    helper.appOpenCount.value += 1
//                }
//            }
//        }
//        .onAppear {
//            if helper.isFirstLaunch.value {
//                showOnboarding = true
//                helper.isFirstLaunch.value = false
//            }
//        }
//        .fullScreenCover(isPresented: $showOnboarding) {
//            OnboardingScreen()
//        }
//    }
//}
//
//struct OnboardingScreen: View {
//    @Environment(\.dismiss) private var dismiss
//    var body: some View {
//        BaseAppView { _ in
//            VStack {
//                AppText("Onboarding", style: .title)
//                AppButton("Hoàn thành") {
//                    PreferenceHelper.shared.isFinishOnboarding.value = true
//                    dismiss()
//                }
//            }
//        }
//    }
//}
//
//// ---------- Observe thay đổi bằng Combine (giống Flow collect) ----------
//
//class SettingsViewModel: ObservableObject {
//    private let helper = PreferenceHelper.shared
//    private var cancellables = Set<AnyCancellable>()
//
//    @Published var isDarkMode = true
//
//    init() {
//        // Giống: prefs.flow("is_dark_mode", true).collect { ... }
//        helper.isDarkMode.flow
//            .receive(on: DispatchQueue.main)
//            .sink { [weak self] value in
//                self?.isDarkMode = value
//            }
//            .store(in: &cancellables)
//    }
//
//    func toggleDarkMode() {
//        helper.isDarkMode.value.toggle()
//    }
//}
//
//// ---------- Listener (giống OnPreferenceChangeListener) ----------
//
//class AppCoordinator: OnPreferenceChangeListener {
//    init() {
//        SharedPreference.shared.registerListener(self)
//    }
//
//    // Giống onPreferenceChanged trong Android
//    func onPreferenceChanged(key: String) {
//        print("Preference changed: \(key)")
//        switch key {
//        case "is_dark_mode":
//            print("→ Cập nhật theme")
//        case "user_language":
//            print("→ Cập nhật ngôn ngữ")
//        default:
//            break
//        }
//    }
//
//    deinit {
//        SharedPreference.shared.unRegisterListener()
//    }
//}
//
//// ============================================================
//// MARK: - 4. Dùng @Storage property wrapper (cách ngắn gọn nhất)
//// ============================================================
//
///// Nếu không cần flow/listener, dùng @Storage cho gọn
//final class QuickPrefs {
//    @Storage(key: "quick_first", defaultValue: true)
//    var isFirst: Bool
//
//    @Storage(key: "quick_name", defaultValue: "")
//    var name: String
//
//    @Storage(key: "quick_count", defaultValue: 0)
//    var count: Int
//
//    @CodableStorage(key: "quick_tags", defaultValue: [String]())
//    var tags: [String]
//}
//
//// Dùng:
//// let p = QuickPrefs()
//// p.isFirst = false
//// p.tags = ["AI", "Video"]
