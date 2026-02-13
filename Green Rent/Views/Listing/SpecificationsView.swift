//
//  SpecificationsView.swift
//  GreenRent
//
//  View for showing item specifications / technical details
//

import SwiftUI

struct SpecificationsView: View {
    
    // MARK: - Props
    
    let title: String
    let specifications: [String: String]
    var icon: String = "wrench.and.screwdriver"
    var showCard: Bool = true
    
    // MARK: - Body
    
    var body: some View {
        Group {
            if showCard {
                GRCard {
                    content
                }
            } else {
                content
            }
        }
        .opacity(specifications.isEmpty ? 0 : 1)
    }
    
    // MARK: - Content
    
    private var content: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            headerSection
            
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(sortedSpecs, id: \.key) { spec in
                    specRow(label: spec.key, value: spec.value)
                    
                    if spec.key != sortedSpecs.last?.key {
                        Divider()
                            .background(Theme.Colors.divider)
                    }
                }
            }
        }
    }
    
    private var headerSection: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(Theme.Colors.primary)
            
            Text(title)
                .font(Theme.Typography.subheadline)
                .foregroundColor(Theme.Colors.text)
            
            Spacer()
        }
    }
    
    // MARK: - Row
    
    private func specRow(label: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.md) {
            Text(label)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.Colors.textSecondary)
                .frame(width: 120, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
            
            Text(value)
                .font(Theme.Typography.body)
                .foregroundColor(Theme.Colors.text)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer(minLength: 0)
        }
        .padding(.vertical, Theme.Spacing.xs)
    }
    
    // MARK: - Helpers
    
    private var sortedSpecs: [(key: String, value: String)] {
        specifications
            .sorted { $0.key.localizedCaseInsensitiveCompare($1.key) == .orderedAscending }
    }
}

// MARK: - Preview

#Preview("Specifications View") {
    VStack(spacing: Theme.Spacing.md) {
        SpecificationsView(
            title: "Specifications",
            specifications: MockData.camera.specifications ?? [:]
        )
        
        SpecificationsView(
            title: "Tent Details",
            specifications: MockData.tent.specifications ?? [:],
            icon: "tent",
            showCard: true
        )
    }
    .padding()
    .background(Theme.Colors.background)
}
