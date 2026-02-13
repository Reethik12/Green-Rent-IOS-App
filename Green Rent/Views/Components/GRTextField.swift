//
//  GRTextField.swift
//  GreenRent
//
//  Reusable themed text field with validation & icons
//

import SwiftUI

struct GRTextField: View {
    
    // MARK: - Style
    
    enum FieldStyle {
        case standard      // Rounded rectangle
        case pill          // More rounded (for search, etc)
        case underline     // Bottom line only
    }
    
    // MARK: - Properties
    
    let title: String?
    let placeholder: String
    let leadingIcon: String?
    let trailingIcon: String?
    let style: FieldStyle
    let keyboardType: UIKeyboardType
    let textContentType: UITextContentType?
    let isSecure: Bool
    let maxLines: Int
    let helperText: String?
    let errorText: String?
    let isRequired: Bool
    let onCommit: (() -> Void)?
    
    @Binding var text: String
    @Binding var isDisabled: Bool
    
    // Local state (for secure toggle)
    @State private var isPasswordVisible = false
    @FocusState private var isFocused: Bool
    
    // MARK: - Init
    
    init(
        title: String? = nil,
        text: Binding<String>,
        isDisabled: Binding<Bool> = .constant(false),
        placeholder: String = "",
        leadingIcon: String? = nil,
        trailingIcon: String? = nil,
        style: FieldStyle = .standard,
        keyboardType: UIKeyboardType = .default,
        textContentType: UITextContentType? = nil,
        isSecure: Bool = false,
        maxLines: Int = 1,
        helperText: String? = nil,
        errorText: String? = nil,
        isRequired: Bool = false,
        onCommit: (() -> Void)? = nil
    ) {
        self.title = title
        self._text = text
        self._isDisabled = isDisabled
        self.placeholder = placeholder
        self.leadingIcon = leadingIcon
        self.trailingIcon = trailingIcon
        self.style = style
        self.keyboardType = keyboardType
        self.textContentType = textContentType
        self.isSecure = isSecure
        self.maxLines = maxLines
        self.helperText = helperText
        self.errorText = errorText
        self.isRequired = isRequired
        self.onCommit = onCommit
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            if let title = title {
                HStack(spacing: 4) {
                    Text(title)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    if isRequired {
                        Text("*")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.error)
                    }
                }
            }
            
            fieldContainer
            
            if let error = errorText, !error.isEmpty {
                Text(error)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.error)
            } else if let helper = helperText, !helper.isEmpty {
                Text(helper)
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .opacity(isDisabled ? 0.6 : 1.0)
        .animation(.easeInOut(duration: 0.15), value: errorText)
        .animation(.easeInOut(duration: 0.15), value: isFocused)
    }
    
    // MARK: - Field Container
    
    private var fieldContainer: some View {
        HStack(spacing: Theme.Spacing.xs) {
            if let leadingIcon = leadingIcon {
                Image(systemName: leadingIcon)
                    .font(.subheadline)
                    .foregroundColor(iconColor)
            }
            
            if maxLines > 1 {
                textEditor
            } else {
                textField
            }
            
            if isSecure {
                Button {
                    isPasswordVisible.toggle()
                } label: {
                    Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                        .font(.subheadline)
                        .foregroundColor(iconColor)
                }
                .disabled(isDisabled)
            } else if let trailingIcon = trailingIcon {
                Image(systemName: trailingIcon)
                    .font(.subheadline)
                    .foregroundColor(iconColor)
            }
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
        .background(backgroundShape.fill(backgroundColor))
        .overlay(
            backgroundShape
                .stroke(borderColor, lineWidth: borderWidth)
        )
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(focusRingColor, lineWidth: isFocused ? 1.5 : 0)
        )
        .contentShape(backgroundShape)
    }
    
    // MARK: - Field Types
    
    private var textField: some View {
        Group {
            if isSecure && !isPasswordVisible {
                SecureField(placeholder, text: $text)
                    .textContentType(textContentType)
                    .keyboardType(keyboardType)
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.text)
                    .focused($isFocused)
                    .disabled(isDisabled)
                    .submitLabel(.done)
                    .onSubmit {
                        onCommit?()
                    }
            } else {
                TextField(placeholder, text: $text)
                    .textContentType(textContentType)
                    .keyboardType(keyboardType)
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.text)
                    .focused($isFocused)
                    .disabled(isDisabled)
                    .submitLabel(.done)
                    .onSubmit {
                        onCommit?()
                    }
            }
        }
    }
    
    private var textEditor: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text(placeholder)
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.Colors.textSecondary.opacity(0.7))
                    .padding(.top, 3)
            }
            
            TextEditor(text: $text)
                .frame(minHeight: CGFloat(maxLines) * 22, alignment: .topLeading)
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.text)
                .keyboardType(keyboardType)
                .disabled(isDisabled)
                .focused($isFocused)
                .padding(.leading, -4)  // compensate TextEditor insets a bit
                .padding(.trailing, -4)
                .scrollContentBackground(.hidden)
        }
    }
    
    // MARK: - Computed Styling
    
    private var horizontalPadding: CGFloat {
        switch style {
        case .pill:
            return Theme.Spacing.md
        default:
            return Theme.Spacing.sm
        }
    }
    
    private var verticalPadding: CGFloat {
        maxLines > 1 ? Theme.Spacing.sm : Theme.Spacing.xs
    }
    
    private var backgroundShape: some InsettableShape {
        switch style {
        case .standard, .pill:
            return AnyInsettableShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        case .underline:
            return AnyInsettableShape(RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM, style: .continuous))
        }
    }
    
    private var cornerRadius: CGFloat {
        switch style {
        case .standard, .underline:
            return Theme.Layout.cornerRadiusSM
        case .pill:
            return Theme.Layout.cornerRadiusCircular
        }
    }
    
    private var backgroundColor: Color {
        switch style {
        case .standard, .pill:
            return Theme.Colors.surface
        case .underline:
            return .clear
        }
    }
    
    private var borderColor: Color {
        if let errorText, !errorText.isEmpty {
            return Theme.Colors.error
        }
        
        switch style {
        case .standard, .pill:
            return Theme.Colors.surfaceBorder
        case .underline:
            return Theme.Colors.surfaceBorder
        }
    }
    
    private var borderWidth: CGFloat {
        style == .underline ? 1 : 1
    }
    
    private var focusRingColor: Color {
        if let errorText, !errorText.isEmpty {
            return Theme.Colors.error
        }
        return isFocused ? Theme.Colors.primary : .clear
    }
    
    private var iconColor: Color {
        if let errorText, !errorText.isEmpty {
            return Theme.Colors.error
        }
        return isFocused ? Theme.Colors.primary : Theme.Colors.textSecondary
    }
}

// MARK: - Type Erased InsettableShape Helper

fileprivate struct AnyInsettableShape: InsettableShape {
    private let _path: (CGRect) -> Path
    private let _inset: (CGFloat) -> AnyInsettableShape
    
    init<S: InsettableShape>(_ shape: S) {
        _path = { rect in shape.path(in: rect) }
        _inset = { amount in AnyInsettableShape(shape.inset(by: amount)) }
    }
    
    func path(in rect: CGRect) -> Path {
        _path(rect)
    }
    
    func inset(by amount: CGFloat) -> AnyInsettableShape {
        _inset(amount)
    }
}

// MARK: - Convenience Modifiers

extension View {
    /// Wrap an existing TextField/TextEditor in a standard GreenRent container
    func grTextFieldContainer(
        style: GRTextField.FieldStyle = .standard,
        hasError: Bool = false,
        isFocused: Bool = false
    ) -> some View {
        self
            .padding(.horizontal, Theme.Spacing.sm)
            .padding(.vertical, Theme.Spacing.xs)
            .background(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                    .fill(Theme.Colors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadiusSM)
                    .stroke(
                        hasError ? Theme.Colors.error :
                            (isFocused ? Theme.Colors.primary : Theme.Colors.surfaceBorder),
                        lineWidth: 1
                    )
            )
    }
}

// MARK: - Preview

#Preview("GRTextField Variants") {
    @State var text1 = ""
    @State var text2 = "john.doe@example.com"
    @State var text3 = ""
    @State var text4 = "Some notes about this rental..."
    @State var disabled = false
    
    return ScrollView {
        VStack(spacing: Theme.Spacing.lg) {
            GRTextField(
                title: "Email",
                text: $text2,
                placeholder: "Enter your email",
                leadingIcon: "envelope",
                keyboardType: .emailAddress,
                textContentType: .emailAddress,
                helperText: "We will never share your email.",
                isRequired: true
            )
            
            GRTextField(
                title: "Password",
                text: $text1,
                placeholder: "Create a password",
                leadingIcon: "lock",
                isSecure: true,
                helperText: "Minimum 8 characters",
                isRequired: true
            )
            
            GRTextField(
                title: "Phone Number",
                text: $text3,
                placeholder: "Enter your phone number",
                leadingIcon: "phone",
                keyboardType: .phonePad,
                errorText: text3.isEmpty ? "Phone number is required" : nil,
                isRequired: true
            )
            
            GRTextField(
                title: "Listing Notes",
                text: $text4,
                placeholder: "Add any special conditions or details...",
                leadingIcon: "note.text",
                style: .standard,
                maxLines: 4,
                helperText: "These notes will be visible to renters."
            )
            
            GRTextField(
                title: "Disabled Field",
                text: .constant("You cannot edit this"),
                isDisabled: .constant(true),
                placeholder: "",
                leadingIcon: "lock.slash",
                style: .underline
            )
        }
        .padding()
        .background(Theme.Colors.background)
    }
}
