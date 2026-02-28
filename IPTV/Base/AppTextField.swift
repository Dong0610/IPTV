import SwiftUI
import Combine

// ============================================================
// MARK: - APP TEXT FIELD
// ============================================================

struct AppTextField: View {
    let placeholder: String
    @Binding var text: String

    var _style: Style = .outlined
    var _keyboardType: UIKeyboardType = .default
    var _isSecure: Bool = false
    var _maxLength: Int?
    var _leadingIcon: String?
    var _trailingIcon: String?
    var _trailingAction: (() -> Void)?
    var _bgColor: Color?
    var _textColor: Color?
    var _placeholderColor: Color?
    var _borderColor: Color?
    var _focusBorderColor: Color?
    var _cornerRadius: CGFloat = 12
    var _height: CGFloat = 50
    var _font: Font?
    var _disabled: Bool = false
    var _errorMessage: String?
    var _autocapitalization: TextInputAutocapitalization = .sentences
    var _autocorrection: Bool = true
    var _submitLabel: SubmitLabel = .done
    var _onSubmit: (() -> Void)?
    var _onChange: ((String) -> Void)?

    @Environment(\.theme) private var theme
    @FocusState private var isFocused: Bool

    enum Style { case outlined, filled, underline }

    init(_ placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self._text = text
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                if let _leadingIcon {
                    Image(systemName: _leadingIcon)
                        .foregroundColor(isFocused ? resolvedFocusBorderColor : .gray)
                        .frame(width: 20)
                }

                Group {
                    if _isSecure {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                    }
                }
                .font(resolvedFont)
                .foregroundColor(resolvedTextColor)
                .keyboardType(_keyboardType)
                .textInputAutocapitalization(_autocapitalization)
                .autocorrectionDisabled(!_autocorrection)
                .submitLabel(_submitLabel)
                .focused($isFocused)
                .disabled(_disabled)
                .onSubmit { _onSubmit?() }
                .onChange(of: text) {
                    if let max = _maxLength, text.count > max {
                        text = String(text.prefix(max))
                    }
                    _onChange?(text)
                }

                if let _trailingIcon {
                    Button {
                        _trailingAction?()
                    } label: {
                        Image(systemName: _trailingIcon)
                            .foregroundColor(.gray)
                            .frame(width: 20)
                    }
                } else if !text.isEmpty && isFocused {
                    Button { text = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray.opacity(0.5))
                            .frame(width: 20)
                    }
                }
            }
            .padding(.horizontal, 16)
            .frame(height: _height)
            .background(resolvedBackground)
            .overlay(resolvedBorder)
            .opacity(_disabled ? 0.5 : 1)

            if let error = _errorMessage {
                Text(error)
                    .font(.system(size: 12))
                    .foregroundColor(.red)
                    .padding(.leading, 4)
            }

            if let max = _maxLength {
                Text("\(text.count)/\(max)")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.trailing, 4)
            }
        }
    }

    // MARK: - Resolved

    private var resolvedFont: Font { _font ?? theme.bodyFont }
    private var resolvedTextColor: Color { _textColor ?? theme.textPrimary }
    private var resolvedFocusBorderColor: Color { _focusBorderColor ?? theme.primaryColor }

    @ViewBuilder
    private var resolvedBackground: some View {
        switch _style {
        case .outlined:
            Color.clear
        case .filled:
            (_bgColor ?? Color.gray.opacity(0.1)).cornerRadius(_cornerRadius)
        case .underline:
            Color.clear
        }
    }

    @ViewBuilder
    private var resolvedBorder: some View {
        let hasError = _errorMessage != nil
        let borderColor = hasError ? Color.red : (isFocused ? resolvedFocusBorderColor : (_borderColor ?? .gray.opacity(0.3)))

        switch _style {
        case .outlined:
            RoundedRectangle(cornerRadius: _cornerRadius)
                .stroke(borderColor, lineWidth: isFocused ? 2 : 1)
        case .filled:
            RoundedRectangle(cornerRadius: _cornerRadius)
                .stroke(hasError ? .red : .clear, lineWidth: hasError ? 1 : 0)
        case .underline:
            VStack {
                Spacer()
                Rectangle()
                    .fill(borderColor)
                    .frame(height: isFocused ? 2 : 1)
            }
        }
    }

    // MARK: - Chaining

    func style(_ style: Style) -> AppTextField { var c = self; c._style = style; return c }
    func keyboard(_ type: UIKeyboardType) -> AppTextField { var c = self; c._keyboardType = type; return c }
    func secure(_ value: Bool = true) -> AppTextField { var c = self; c._isSecure = value; return c }
    func maxLength(_ max: Int) -> AppTextField { var c = self; c._maxLength = max; return c }
    func leadingIcon(_ name: String) -> AppTextField { var c = self; c._leadingIcon = name; return c }
    func trailingIcon(_ name: String, action: (() -> Void)? = nil) -> AppTextField { var c = self; c._trailingIcon = name; c._trailingAction = action; return c }
    func bgColor(_ color: Color) -> AppTextField { var c = self; c._bgColor = color; return c }
    func textColor(_ color: Color) -> AppTextField { var c = self; c._textColor = color; return c }
    func borderColor(_ color: Color) -> AppTextField { var c = self; c._borderColor = color; return c }
    func focusBorderColor(_ color: Color) -> AppTextField { var c = self; c._focusBorderColor = color; return c }
    func cornerRadius(_ value: CGFloat) -> AppTextField { var c = self; c._cornerRadius = value; return c }
    func height(_ value: CGFloat) -> AppTextField { var c = self; c._height = value; return c }
    func textFont(_ font: Font) -> AppTextField { var c = self; c._font = font; return c }
    func disabled(_ value: Bool = true) -> AppTextField { var c = self; c._disabled = value; return c }
    func error(_ message: String?) -> AppTextField { var c = self; c._errorMessage = message; return c }
    func autocapitalization(_ type: TextInputAutocapitalization) -> AppTextField { var c = self; c._autocapitalization = type; return c }
    func autocorrection(_ enabled: Bool) -> AppTextField { var c = self; c._autocorrection = enabled; return c }
    func submitLabel(_ label: SubmitLabel) -> AppTextField { var c = self; c._submitLabel = label; return c }
    func onSubmit(_ action: @escaping () -> Void) -> AppTextField { var c = self; c._onSubmit = action; return c }
    func onChange(_ action: @escaping (String) -> Void) -> AppTextField { var c = self; c._onChange = action; return c }
}

// ============================================================
// MARK: - APP TEXT EDITOR
// ============================================================

struct AppTextEditor: View {
    let placeholder: String
    @Binding var text: String

    var _maxLength: Int?
    var _minHeight: CGFloat = 100
    var _maxHeight: CGFloat = 300
    var _bgColor: Color?
    var _textColor: Color?
    var _borderColor: Color?
    var _cornerRadius: CGFloat = 12
    var _font: Font?
    var _disabled: Bool = false
    var _errorMessage: String?

    @Environment(\.theme) private var theme
    @FocusState private var isFocused: Bool

    init(_ placeholder: String, text: Binding<String>) {
        self.placeholder = placeholder
        self._text = text
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(_font ?? theme.bodyFont)
                        .foregroundColor(.gray.opacity(0.5))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                }

                TextEditor(text: $text)
                    .font(_font ?? theme.bodyFont)
                    .foregroundColor(_textColor ?? theme.textPrimary)
                    .scrollContentBackground(.hidden)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .focused($isFocused)
                    .disabled(_disabled)
                    .onChange(of: text) {
                        if let max = _maxLength, text.count > max {
                            text = String(text.prefix(max))
                        }
                    }
            }
            .frame(minHeight: _minHeight, maxHeight: _maxHeight)
            .background((_bgColor ?? Color.gray.opacity(0.05)).cornerRadius(_cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: _cornerRadius)
                    .stroke(
                        _errorMessage != nil ? .red : (isFocused ? theme.primaryColor : (_borderColor ?? .gray.opacity(0.3))),
                        lineWidth: isFocused ? 2 : 1
                    )
            )
            .opacity(_disabled ? 0.5 : 1)

            HStack {
                if let error = _errorMessage {
                    Text(error)
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                }
                Spacer()
                if let max = _maxLength {
                    Text("\(text.count)/\(max)")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal, 4)
        }
    }

    // MARK: - Chaining

    func maxLength(_ max: Int) -> AppTextEditor { var c = self; c._maxLength = max; return c }
    func minHeight(_ value: CGFloat) -> AppTextEditor { var c = self; c._minHeight = value; return c }
    func maxHeight(_ value: CGFloat) -> AppTextEditor { var c = self; c._maxHeight = value; return c }
    func bgColor(_ color: Color) -> AppTextEditor { var c = self; c._bgColor = color; return c }
    func textColor(_ color: Color) -> AppTextEditor { var c = self; c._textColor = color; return c }
    func borderColor(_ color: Color) -> AppTextEditor { var c = self; c._borderColor = color; return c }
    func cornerRadius(_ value: CGFloat) -> AppTextEditor { var c = self; c._cornerRadius = value; return c }
    func textFont(_ font: Font) -> AppTextEditor { var c = self; c._font = font; return c }
    func disabled(_ value: Bool = true) -> AppTextEditor { var c = self; c._disabled = value; return c }
    func error(_ message: String?) -> AppTextEditor { var c = self; c._errorMessage = message; return c }
}

// ============================================================
// MARK: - APP SEARCH BAR
// ============================================================

struct AppSearchBar: View {
    let placeholder: String
    @Binding var text: String
    var _onSearch: ((String) -> Void)?
    var _debounce: Double = 0.3

    @Environment(\.theme) private var theme
    @FocusState private var isFocused: Bool

    init(_ placeholder: String = "Tìm kiếm...", text: Binding<String>) {
        self.placeholder = placeholder
        self._text = text
    }

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)

            TextField(placeholder, text: $text)
                .focused($isFocused)
                .onSubmit { _onSearch?(text) }

            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray.opacity(0.5))
                }
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 44)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(22)
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(isFocused ? theme.primaryColor : .clear, lineWidth: 1.5)
        )
    }

    func onSearch(_ action: @escaping (String) -> Void) -> AppSearchBar { var c = self; c._onSearch = action; return c }
}

// ============================================================
// MARK: - KEYBOARD
// ============================================================

extension View {
    func hideKeyboardOnTap() -> some View {
        onTapGesture { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
    }

    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
