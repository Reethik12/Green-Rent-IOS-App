//
//  SearchBarView.swift
//  GreenRent
//
//  Reusable search bar with clear button & dynamic placeholder
//

import SwiftUI

struct SearchBarView: View {
    
    // MARK: - Props
    
    @Binding var text: String
    var placeholder: String = "Search items..."
    var onClear: (() -> Void)? = nil
    
    // Focus state for iOS 16+ UI handling
    @FocusState private var isFocused: Bool
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            
            Image(systemName: "magnifyingglass")
                .foregroundColor(Theme.Colors.textSecondary)
            
            TextField(placeholder, text: $text)
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.text)
                .focused($isFocused)
                .onSubmit {
                    /// Optional: trigger manual search
                }
            
            if !text.isEmpty {
                Button {
                    text = ""
                    onClear?()
                    isFocused = true
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                .fill(Theme.Colors.surfaceSecondary)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                .stroke(Theme.Colors.border, lineWidth: 0.8)
        )
        .padding(.horizontal)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        SearchBarView(text: .constant("Laptop"))
        SearchBarView(text: .constant(""))
        SearchBarView(text: .constant(""), placeholder: "Search rentals...") {}
    }
    .padding()
    .background(Theme.Colors.background)
}
