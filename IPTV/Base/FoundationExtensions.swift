import Foundation
import SwiftUI

// ============================================================
// MARK: - SCOPE FUNCTIONS (Kotlin style)
// ============================================================

protocol ScopeFunction {}
extension ScopeFunction {

    @discardableResult
    func apply(_ block: (Self) -> Void) -> Self {
        block(self)
        return self
    }

    @discardableResult
    func also(_ block: (Self) -> Void) -> Self {
        block(self)
        return self
    }

    func run<R>(_ block: (Self) -> R) -> R {
        block(self)
    }

    func letIt<R>(_ block: (Self) -> R) -> R {
        block(self)
    }
}

extension NSObject: ScopeFunction {}
extension String: ScopeFunction {}
extension Int: ScopeFunction {}
extension Array: ScopeFunction {}

func run<R>(_ block: () -> R) -> R {
    block()
}

@discardableResult
func apply<T>(_ value: T, _ block: (inout T) -> Void) -> T {
    var copy = value
    block(&copy)
    return copy
}

@discardableResult
func also<T>(_ value: T, _ block: (T) -> Void) -> T {
    block(value)
    return value
}

// ============================================================
// MARK: - OPTIONAL SCOPE
// ============================================================

extension Optional {

    func letIt<R>(_ block: (Wrapped) -> R) -> R? {
        guard let self else { return nil }
        return block(self)
    }

    func also(_ block: (Wrapped) -> Void) -> Wrapped? {
        guard let self else { return nil }
        block(self)
        return self
    }
}

// ============================================================
// MARK: - takeIf / takeUnless
// ============================================================

extension Comparable {

    func takeIf(_ predicate: (Self) -> Bool) -> Self? {
        predicate(self) ? self : nil
    }

    func takeUnless(_ predicate: (Self) -> Bool) -> Self? {
        predicate(self) ? nil : self
    }
}

// ============================================================
// MARK: - STRING
// ============================================================

@inline(__always)
func stringRes(_ key: String) -> String {
    String(
        localized: String.LocalizationValue(key),
        table: "Localizable",
        bundle: .main
    )
}

extension String {
    var isBlank: Bool { trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    var isNotEmpty: Bool { !isEmpty }
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }

    var isValidEmail: Bool {
        let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: self)
    }

    var isValidPhone: Bool {
        let regex = "^[0-9+]{9,15}$"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: self)
    }

    var isValidURL: Bool { URL(string: self) != nil }

    var isNumeric: Bool {
        !isEmpty && rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil
    }

    var capitalizingFirst: String { prefix(1).uppercased() + dropFirst() }

    func limit(_ max: Int) -> String { String(prefix(max)) }

    var maskedEmail: String {
        guard let at = firstIndex(of: "@") else { return self }
        let name = String(prefix(upTo: at))
        let domain = String(suffix(from: at))
        if name.count <= 1 { return self }
        return "\(name.prefix(1))\(String(repeating: "*", count: min(name.count - 1, 3)))\(domain)"
    }

    var maskedPhone: String {
        if count <= 4 { return self }
        return String(repeating: "*", count: count - 4) + suffix(4)
    }

    var toInt: Int? { Int(self) }
    var toDouble: Double? { Double(self) }
    var localized: String { NSLocalizedString(self, comment: "") }
    var orEmpty: String { self }

    var formattedNumber: String {
        guard let number = Double(self) else { return self }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: number)) ?? self
    }

    func toDate(_ format: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale.current
        return formatter.date(from: self)
    }

    func ifEmpty(_ defaultValue: () -> String) -> String {
        isEmpty ? defaultValue() : self
    }

    func ifBlank(_ defaultValue: () -> String) -> String {
        isBlank ? defaultValue() : self
    }

    func takeIf(_ predicate: (String) -> Bool) -> String? {
        predicate(self) ? self : nil
    }
}

// ============================================================
// MARK: - OPTIONAL STRING
// ============================================================

extension Optional where Wrapped == String {
    var isNilOrEmpty: Bool { self?.isEmpty ?? true }
    var isNilOrBlank: Bool { self?.isBlank ?? true }
    var orEmpty: String { self ?? "" }

    func orDefault(_ defaultValue: String = "") -> String {
        isNilOrEmpty ? defaultValue : self!
    }
}

// ============================================================
// MARK: - DATE
// ============================================================

extension Date {
    func format(_ pattern: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = pattern
        formatter.locale = Locale.current
        return formatter.string(from: self)
    }

    var ddMMyyyy: String { format("dd/MM/yyyy") }
    var HHmm: String { format("HH:mm") }
    var ddMMyyyyHHmm: String { format("dd/MM/yyyy HH:mm") }
    var iso8601: String { format("yyyy-MM-dd'T'HH:mm:ss'Z'") }
    var relative: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    var timeAgo: String { relative }

    var isToday: Bool { Calendar.current.isDateInToday(self) }
    var isYesterday: Bool { Calendar.current.isDateInYesterday(self) }
    var isTomorrow: Bool { Calendar.current.isDateInTomorrow(self) }
    var isWeekend: Bool { Calendar.current.isDateInWeekend(self) }

    var year: Int { Calendar.current.component(.year, from: self) }
    var month: Int { Calendar.current.component(.month, from: self) }
    var day: Int { Calendar.current.component(.day, from: self) }
    var hour: Int { Calendar.current.component(.hour, from: self) }
    var minute: Int { Calendar.current.component(.minute, from: self) }

    func adding(days: Int) -> Date { Calendar.current.date(byAdding: .day, value: days, to: self) ?? self }
    func adding(hours: Int) -> Date { Calendar.current.date(byAdding: .hour, value: hours, to: self) ?? self }
    func adding(minutes: Int) -> Date { Calendar.current.date(byAdding: .minute, value: minutes, to: self) ?? self }
    func adding(months: Int) -> Date { Calendar.current.date(byAdding: .month, value: months, to: self) ?? self }

    func daysBetween(_ date: Date) -> Int {
        abs(Calendar.current.dateComponents([.day], from: self, to: date).day ?? 0)
    }

    var startOfDay: Date { Calendar.current.startOfDay(for: self) }
    var endOfDay: Date { Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)?.addingTimeInterval(-1) ?? self }
}

// ============================================================
// MARK: - ARRAY
// ============================================================

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }

    mutating func move(where predicate: (Element) -> Bool, to index: Int) {
        guard let fromIndex = firstIndex(where: predicate),
              fromIndex != index else { return }
        let item = remove(at: fromIndex)
        insert(item, at: Swift.min(index, count))
    }

    func sortedBy<T: Comparable>(_ keyPath: KeyPath<Element, T>) -> [Element] {
        sorted { $0[keyPath: keyPath] < $1[keyPath: keyPath] }
    }

    func sortedByDescending<T: Comparable>(_ keyPath: KeyPath<Element, T>) -> [Element] {
        sorted { $0[keyPath: keyPath] > $1[keyPath: keyPath] }
    }

    mutating func sortBy<T: Comparable>(_ keyPath: KeyPath<Element, T>) {
        sort { $0[keyPath: keyPath] < $1[keyPath: keyPath] }
    }

    mutating func sortByDescending<T: Comparable>(_ keyPath: KeyPath<Element, T>) {
        sort { $0[keyPath: keyPath] > $1[keyPath: keyPath] }
    }

    func chunked(_ size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }

    func forEachIndexed(_ body: (Int, Element) -> Void) {
        for (index, element) in enumerated() {
            body(index, element)
        }
    }

    func mapIndexed<T>(_ transform: (Int, Element) -> T) -> [T] {
        enumerated().map { transform($0.offset, $0.element) }
    }

    func filterIndexed(_ predicate: (Int, Element) -> Bool) -> [Element] {
        enumerated().filter { predicate($0.offset, $0.element) }.map(\.element)
    }

    func none(_ predicate: (Element) -> Bool) -> Bool {
        !contains(where: predicate)
    }

    func groupBy<K: Hashable>(_ keySelector: (Element) -> K) -> [K: [Element]] {
        Dictionary(grouping: self, by: keySelector)
    }

    func associateBy<K: Hashable>(_ keySelector: (Element) -> K) -> [K: Element] {
        Dictionary(uniqueKeysWithValues: map { (keySelector($0), $0) })
    }

    func distinctBy<K: Hashable>(_ keySelector: (Element) -> K) -> [Element] {
        var seen = Set<K>()
        return filter { seen.insert(keySelector($0)).inserted }
    }

    func takeIf(_ predicate: ([Element]) -> Bool) -> [Element]? {
        predicate(self) ? self : nil
    }

    var orEmpty: [Element] { self }
}

extension Array where Element: Equatable {
    var unique: [Element] {
        var result: [Element] = []
        for item in self where !result.contains(item) {
            result.append(item)
        }
        return result
    }

    mutating func appendIfNotExists(_ element: Element) {
        if !contains(element) { append(element) }
    }

    mutating func toggle(_ element: Element) {
        if let index = firstIndex(of: element) {
            remove(at: index)
        } else {
            append(element)
        }
    }
}

extension Optional where Wrapped: Collection {
    var orEmpty: [Wrapped.Element] {
        (self as? [Wrapped.Element]) ?? []
    }
}

// ============================================================
// MARK: - DICTIONARY
// ============================================================

extension Dictionary {
    func merged(with other: [Key: Value]) -> [Key: Value] {
        var result = self
        other.forEach { result[$0.key] = $0.value }
        return result
    }

    var jsonString: String? {
        guard let data = try? JSONSerialization.data(withJSONObject: self) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}

// ============================================================
// MARK: - COLLECTION
// ============================================================

extension Collection {
    var isNotEmpty: Bool { !isEmpty }
}
