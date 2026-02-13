//
//  DurationPickerView.swift
//  GreenRent
//
//  Duration picker for selecting rental period with presets and calendar
//

import SwiftUI

struct DurationPickerView: View {
    
    // MARK: - Bindings
    
    @Binding var selectedDays: Int
    @Binding var startDate: Date
    @Binding var endDate: Date
    
    // MARK: - Configuration
    
    let minDays: Int
    let maxDays: Int
    let pricePerDay: Double
    
    var title: String = "Select Rental Duration"
    var subtitle: String? = "Choose how many days you need this item"
    var showPresets: Bool = true
    var showCalendar: Bool = true
    var showPriceBreakdown: Bool = true
    
    // MARK: - Local State
    
    @State private var showCalendarExpanded = false
    @State private var selectedPreset: DurationPreset?
    @State private var internalDays: Double = 1
    
    // MARK: - Initialization
    
    init(
        selectedDays: Binding<Int>,
        startDate: Binding<Date>,
        endDate: Binding<Date>,
        minDays: Int = 1,
        maxDays: Int = 90,
        pricePerDay: Double,
        title: String = "Select Rental Duration",
        subtitle: String? = "Choose how many days you need this item",
        showPresets: Bool = true,
        showCalendar: Bool = true,
        showPriceBreakdown: Bool = true
    ) {
        self._selectedDays = selectedDays
        self._startDate = startDate
        self._endDate = endDate
        self.minDays = max(1, minDays)
        self.maxDays = max(maxDays, minDays)
        self.pricePerDay = pricePerDay
        self.title = title
        self.subtitle = subtitle
        self.showPresets = showPresets
        self.showCalendar = showCalendar
        self.showPriceBreakdown = showPriceBreakdown
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            // Header
            headerSection
            
            // Quick presets
            if showPresets {
                presetsSection
            }
            
            // Custom duration picker with slider
            customDurationSection
            
            // Calendar date picker
            if showCalendar {
                calendarSection
            }
            
            // Summary with price breakdown
            if showPriceBreakdown {
                summarySection
            }
        }
        .onAppear {
            syncFromExternal()
        }
        .onChange(of: selectedDays) { oldValue, newValue in
            updateEndDate()
            updatePreset()
            syncFromExternal()
        }
        .onChange(of: startDate) { _, _ in
            updateEndDate()
        }
        .onChange(of: endDate) { _, newValue in
            updateDaysFromEndDate()
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typography.headline)
                .foregroundColor(Theme.Colors.text)
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
    }
    
    // MARK: - Presets Section
    
    private var presetsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Quick Select")
                .font(Theme.Typography.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(Theme.Colors.text)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Theme.Spacing.sm) {
                    ForEach(DurationPreset.allCases, id: \.self) { preset in
                        if isPresetWithinLimits(preset) {
                            PresetButton(
                                preset: preset,
                                isSelected: selectedPreset == preset,
                                pricePerDay: pricePerDay
                            ) {
                                selectPreset(preset)
                            }
                        }
                    }
                }
            }
        }
    }
    
    // MARK: - Custom Duration Section
    
    private var customDurationSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text("Custom Duration")
                    .font(Theme.Typography.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.text)
                
                Spacer()
                
                Text("\(selectedDays) \(selectedDays == 1 ? "day" : "days")")
                    .font(Theme.Typography.body)
                    .fontWeight(.semibold)
                    .foregroundColor(Theme.Colors.primary)
            }
            
            // Slider
            VStack(spacing: Theme.Spacing.xs) {
                Slider(
                    value: $internalDays,
                    in: Double(minDays)...Double(maxDays),
                    step: 1
                ) { editing in
                    if editing {
                        selectedPreset = nil
                    } else {
                        selectedDays = Int(internalDays)
                    }
                }
                .accentColor(Theme.Colors.primary)
                
                // Min/Max labels
                HStack {
                    Text("\(minDays) day\(minDays == 1 ? "" : "s")")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Spacer()
                    
                    Text("\(maxDays) days")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }
            
            // Stepper controls
            HStack(spacing: Theme.Spacing.md) {
                Button(action: decrementDays) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title2)
                        .foregroundColor(selectedDays > minDays ? Theme.Colors.primary : Theme.Colors.textTertiary)
                }
                .disabled(selectedDays <= minDays)
                
                Spacer()
                
                VStack(spacing: 2) {
                    Text("\(selectedDays)")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(Theme.Colors.text)
                    
                    Text(selectedDays == 1 ? "day" : "days")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                
                Spacer()
                
                Button(action: incrementDays) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(selectedDays < maxDays ? Theme.Colors.primary : Theme.Colors.textTertiary)
                }
                .disabled(selectedDays >= maxDays)
            }
            .padding(.vertical, Theme.Spacing.sm)
            
            // Info footer
            HStack(spacing: Theme.Spacing.xs) {
                Image(systemName: "info.circle")
                    .font(.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text("Minimum \(minDays) day\(minDays == 1 ? "" : "s"), maximum \(maxDays) days.")
                    .font(Theme.Typography.caption2)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.surface)
        .cornerRadius(Theme.Layout.cornerRadius)
    }
    
    // MARK: - Calendar Section
    
    private var calendarSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Button(action: {
                withAnimation(.spring(response: 0.3)) {
                    showCalendarExpanded.toggle()
                }
            }) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Pick Specific Dates")
                            .font(Theme.Typography.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(Theme.Colors.text)
                        
                        Text("\(startDate.formatted(date: .abbreviated, time: .omitted)) - \(endDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: showCalendarExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(Theme.Colors.textSecondary)
                }
                .padding(Theme.Spacing.md)
                .background(Theme.Colors.surface)
                .cornerRadius(Theme.Layout.cornerRadius)
            }
            .buttonStyle(.plain)
            
            if showCalendarExpanded {
                VStack(spacing: Theme.Spacing.md) {
                    // Start Date
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("Start Date")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        DatePicker(
                            "",
                            selection: $startDate,
                            in: Date()...,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .accentColor(Theme.Colors.primary)
                    }
                    
                    // End Date
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("End Date")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.Colors.textSecondary)
                        
                        DatePicker(
                            "",
                            selection: $endDate,
                            in: (Calendar.current.date(byAdding: .day, value: 1, to: startDate) ?? startDate)...,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .accentColor(Theme.Colors.primary)
                    }
                }
                .padding(Theme.Spacing.md)
                .background(Theme.Colors.surface)
                .cornerRadius(Theme.Layout.cornerRadius)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
    
    // MARK: - Summary Section
    
    private var summarySection: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Divider()
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Rental Period")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Text(formattedDateRange)
                        .font(Theme.Typography.body)
                        .fontWeight(.medium)
                        .foregroundColor(Theme.Colors.text)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Total Cost")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                    
                    Text("₹\(totalCost, specifier: "%.2f")")
                        .font(Theme.Typography.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Theme.Colors.primary)
                }
            }
            .padding(Theme.Spacing.md)
            .background(Theme.Colors.primary.opacity(0.1))
            .cornerRadius(Theme.Layout.cornerRadius)
            
            // Price breakdown
            HStack(spacing: Theme.Spacing.xs) {
                Text("₹\(pricePerDay, specifier: "%.0f")/day")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
                
                Text("×")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textTertiary)
                
                Text("\(selectedDays) \(selectedDays == 1 ? "day" : "days")")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var totalCost: Double {
        Double(selectedDays) * pricePerDay
    }
    
    private var formattedDateRange: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let start = formatter.string(from: startDate)
        formatter.dateFormat = "MMM d, yyyy"
        let end = formatter.string(from: endDate)
        return "\(start) - \(end)"
    }
    
    // MARK: - Actions
    
    private func selectPreset(_ preset: DurationPreset) {
        withAnimation(.spring(response: 0.3)) {
            selectedPreset = preset
            selectedDays = preset.days
            internalDays = Double(preset.days)
        }
    }
    
    private func incrementDays() {
        if selectedDays < maxDays {
            withAnimation(.spring(response: 0.3)) {
                selectedDays += 1
                internalDays = Double(selectedDays)
                selectedPreset = nil
            }
        }
    }
    
    private func decrementDays() {
        if selectedDays > minDays {
            withAnimation(.spring(response: 0.3)) {
                selectedDays -= 1
                internalDays = Double(selectedDays)
                selectedPreset = nil
            }
        }
    }
    
    private func updateEndDate() {
        if let newEndDate = Calendar.current.date(byAdding: .day, value: selectedDays, to: startDate) {
            endDate = newEndDate
        }
    }
    
    private func updateDaysFromEndDate() {
        let components = Calendar.current.dateComponents([.day], from: startDate, to: endDate)
        if let days = components.day, days >= minDays && days <= maxDays {
            selectedDays = days
            internalDays = Double(days)
        }
    }
    
    private func updatePreset() {
        selectedPreset = DurationPreset.allCases.first { $0.days == selectedDays }
    }
    
    private func syncFromExternal() {
        let clamped = min(max(selectedDays, minDays), maxDays)
        
        if clamped != selectedDays {
            selectedDays = clamped
        }
        
        internalDays = Double(clamped)
        
        // Try to match to one of the presets
        selectedPreset = DurationPreset.allCases.first { $0.days == clamped }
    }
    
    private func isPresetWithinLimits(_ preset: DurationPreset) -> Bool {
        return preset.days >= minDays && preset.days <= maxDays
    }
}

// MARK: - Duration Preset

enum DurationPreset: CaseIterable, Hashable {
    case oneDay
    case threeDays
    case oneWeek
    case twoWeeks
    case oneMonth
    
    var days: Int {
        switch self {
        case .oneDay: return 1
        case .threeDays: return 3
        case .oneWeek: return 7
        case .twoWeeks: return 14
        case .oneMonth: return 30
        }
    }
    
    var title: String {
        switch self {
        case .oneDay: return "1 Day"
        case .threeDays: return "3 Days"
        case .oneWeek: return "1 Week"
        case .twoWeeks: return "2 Weeks"
        case .oneMonth: return "1 Month"
        }
    }
    
    var subtitle: String {
        switch self {
        case .oneDay: return "Quick rental"
        case .threeDays: return "Weekend"
        case .oneWeek: return "Short term"
        case .twoWeeks: return "Medium term"
        case .oneMonth: return "Long term"
        }
    }
    
    var icon: String {
        switch self {
        case .oneDay: return "clock"
        case .threeDays: return "calendar"
        case .oneWeek: return "calendar.badge.clock"
        case .twoWeeks: return "calendar.badge.plus"
        case .oneMonth: return "calendar.circle"
        }
    }
}

// MARK: - Preset Button

struct PresetButton: View {
    let preset: DurationPreset
    let isSelected: Bool
    let pricePerDay: Double
    let action: () -> Void
    
    private var totalPrice: Double {
        Double(preset.days) * pricePerDay
    }
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: preset.icon)
                        .font(.system(size: 16))
                    
                    Text(preset.title)
                        .font(Theme.Typography.subheadline)
                        .fontWeight(.semibold)
                }
                
                Text(preset.subtitle)
                    .font(Theme.Typography.caption)
                    .foregroundColor(isSelected ? Theme.Colors.primary.opacity(0.8) : Theme.Colors.textSecondary)
                
                Divider()
                    .padding(.vertical, 2)
                
                Text("₹\(totalPrice, specifier: "%.0f")")
                    .font(Theme.Typography.body)
                    .fontWeight(.bold)
            }
            .padding(Theme.Spacing.md)
            .frame(width: 120)
            .background(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .fill(isSelected ? Theme.Colors.primary.opacity(0.1) : Theme.Colors.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.cornerRadius)
                    .stroke(
                        isSelected ? Theme.Colors.primary : Theme.Colors.border,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .foregroundColor(isSelected ? Theme.Colors.primary : Theme.Colors.text)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview

#Preview("Duration Picker - Default") {
    ScrollView {
        DurationPickerView(
            selectedDays: .constant(3),
            startDate: .constant(Date()),
            endDate: .constant(Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date()),
            pricePerDay: 150
        )
        .padding()
    }
    .background(Theme.Colors.background)
}

#Preview("Duration Picker - Long Duration") {
    ScrollView {
        DurationPickerView(
            selectedDays: .constant(30),
            startDate: .constant(Date()),
            endDate: .constant(Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()),
            minDays: 1,
            maxDays: 90,
            pricePerDay: 75
        )
        .padding()
    }
    .background(Theme.Colors.background)
}

#Preview("Duration Picker - Compact") {
    ScrollView {
        DurationPickerView(
            selectedDays: .constant(7),
            startDate: .constant(Date()),
            endDate: .constant(Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date()),
            pricePerDay: 200,
            showCalendar: false,
            showPriceBreakdown: false
        )
        .padding()
    }
    .background(Theme.Colors.background)
}

#Preview("Preset Button") {
    HStack {
        PresetButton(
            preset: .oneWeek,
            isSelected: true,
            pricePerDay: 150
        ) {}
        
        PresetButton(
            preset: .oneMonth,
            isSelected: false,
            pricePerDay: 150
        ) {}
    }
    .padding()
    .background(Theme.Colors.background)
}
