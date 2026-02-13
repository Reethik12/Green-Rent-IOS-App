//
//  Date+Extensions.swift
//  GreenRent
//
//  Date extensions for formatting, calculations, and utilities
//

import Foundation

extension Date {
    
    // MARK: - Formatting
    
    /// Format date to readable string
    /// - Parameter style: DateFormatter style
    /// - Returns: Formatted date string
    func formatted(style: DateFormatter.Style) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        formatter.timeStyle = .none
        formatter.locale = Locale.current
        return formatter.string(from: self)
    }
    
    /// Format date with custom format
    func formatted(_ format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale.current
        return formatter.string(from: self)
    }
    
    /// Format time to readable string
    func timeString(style: DateFormatter.Style = .short) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = style
        formatter.locale = Locale.current
        return formatter.string(from: self)
    }
    
    /// Format date and time together
    func dateTimeString(dateStyle: DateFormatter.Style = .medium, timeStyle: DateFormatter.Style = .short) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = dateStyle
        formatter.timeStyle = timeStyle
        formatter.locale = Locale.current
        return formatter.string(from: self)
    }
    
    // MARK: - Relative Time Formatting
    
    /// Returns relative time string (e.g., "2 hours ago", "Just now")
    var relativeTimeString: String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.year, .month, .weekOfYear, .day, .hour, .minute, .second], from: self, to: now)
        
        if let years = components.year, years > 0 {
            return years == 1 ? "1 year ago" : "\(years) years ago"
        }
        
        if let months = components.month, months > 0 {
            return months == 1 ? "1 month ago" : "\(months) months ago"
        }
        
        if let weeks = components.weekOfYear, weeks > 0 {
            return weeks == 1 ? "1 week ago" : "\(weeks) weeks ago"
        }
        
        if let days = components.day, days > 0 {
            return days == 1 ? "Yesterday" : "\(days) days ago"
        }
        
        if let hours = components.hour, hours > 0 {
            return hours == 1 ? "1 hour ago" : "\(hours) hours ago"
        }
        
        if let minutes = components.minute, minutes > 0 {
            return minutes == 1 ? "1 minute ago" : "\(minutes) minutes ago"
        }
        
        return "Just now"
    }
    
    /// Returns short relative time (e.g., "2h", "3d")
    var shortRelativeTime: String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.year, .month, .weekOfYear, .day, .hour, .minute], from: self, to: now)
        
        if let years = components.year, years > 0 {
            return "\(years)y"
        }
        
        if let months = components.month, months > 0 {
            return "\(months)mo"
        }
        
        if let weeks = components.weekOfYear, weeks > 0 {
            return "\(weeks)w"
        }
        
        if let days = components.day, days > 0 {
            return "\(days)d"
        }
        
        if let hours = components.hour, hours > 0 {
            return "\(hours)h"
        }
        
        if let minutes = components.minute, minutes > 0 {
            return "\(minutes)m"
        }
        
        return "now"
    }
    
    /// Returns chat-style time format
    /// - Today: "10:30 AM"
    /// - Yesterday: "Yesterday"
    /// - This week: "Monday"
    /// - Older: "Jan 15"
    var chatTimeString: String {
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDateInToday(self) {
            return formatted("h:mm a")
        }
        
        if calendar.isDateInYesterday(self) {
            return "Yesterday"
        }
        
        if let daysAgo = calendar.dateComponents([.day], from: self, to: now).day, daysAgo < 7 {
            return formatted("EEEE") // Day name
        }
        
        if calendar.component(.year, from: self) == calendar.component(.year, from: now) {
            return formatted("MMM d") // Month and day
        }
        
        return formatted("MMM d, yyyy") // Full date
    }
    
    // MARK: - Date Components
    
    /// Get day of month
    var day: Int {
        Calendar.current.component(.day, from: self)
    }
    
    /// Get month
    var month: Int {
        Calendar.current.component(.month, from: self)
    }
    
    /// Get year
    var year: Int {
        Calendar.current.component(.year, from: self)
    }
    
    /// Get hour
    var hour: Int {
        Calendar.current.component(.hour, from: self)
    }
    
    /// Get minute
    var minute: Int {
        Calendar.current.component(.minute, from: self)
    }
    
    /// Get weekday (1 = Sunday, 7 = Saturday)
    var weekday: Int {
        Calendar.current.component(.weekday, from: self)
    }
    
    /// Get weekday name
    var weekdayName: String {
        formatted("EEEE")
    }
    
    /// Get month name
    var monthName: String {
        formatted("MMMM")
    }
    
    // MARK: - Date Calculations
    
    /// Add days to date
    func adding(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
    
    /// Add hours to date
    func adding(hours: Int) -> Date {
        Calendar.current.date(byAdding: .hour, value: hours, to: self) ?? self
    }
    
    /// Add minutes to date
    func adding(minutes: Int) -> Date {
        Calendar.current.date(byAdding: .minute, value: minutes, to: self) ?? self
    }
    
    /// Add months to date
    func adding(months: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: months, to: self) ?? self
    }
    
    /// Add years to date
    func adding(years: Int) -> Date {
        Calendar.current.date(byAdding: .year, value: years, to: self) ?? self
    }
    
    /// Get start of day
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    /// Get end of day
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
    }
    
    /// Get start of month
    var startOfMonth: Date {
        let components = Calendar.current.dateComponents([.year, .month], from: self)
        return Calendar.current.date(from: components) ?? self
    }
    
    /// Get end of month
    var endOfMonth: Date {
        var components = DateComponents()
        components.month = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfMonth) ?? self
    }
    
    // MARK: - Date Comparisons
    
    /// Check if date is today
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }
    
    /// Check if date is yesterday
    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }
    
    /// Check if date is tomorrow
    var isTomorrow: Bool {
        Calendar.current.isDateInTomorrow(self)
    }
    
    /// Check if date is in current week
    var isThisWeek: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }
    
    /// Check if date is in current month
    var isThisMonth: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .month)
    }
    
    /// Check if date is in current year
    var isThisYear: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .year)
    }
    
    /// Check if date is in the past
    var isPast: Bool {
        self < Date()
    }
    
    /// Check if date is in the future
    var isFuture: Bool {
        self > Date()
    }
    
    /// Check if date is within a range
    func isBetween(_ startDate: Date, and endDate: Date) -> Bool {
        return self >= startDate && self <= endDate
    }
    
    // MARK: - Days Between
    
    /// Calculate number of days between two dates
    func daysBetween(_ date: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: self.startOfDay, to: date.startOfDay)
        return abs(components.day ?? 0)
    }
    
    /// Calculate number of hours between two dates
    func hoursBetween(_ date: Date) -> Int {
        let components = Calendar.current.dateComponents([.hour], from: self, to: date)
        return abs(components.hour ?? 0)
    }
    
    /// Calculate number of minutes between two dates
    func minutesBetween(_ date: Date) -> Int {
        let components = Calendar.current.dateComponents([.minute], from: self, to: date)
        return abs(components.minute ?? 0)
    }
    
    // MARK: - Rental-Specific Formatting
    
    /// Format rental duration
    /// - Parameter endDate: End date of rental
    /// - Returns: Formatted duration string
    func rentalDuration(to endDate: Date) -> String {
        let days = daysBetween(endDate)
        
        if days == 0 {
            return "Same day"
        } else if days == 1 {
            return "1 day"
        } else if days < 7 {
            return "\(days) days"
        } else if days < 30 {
            let weeks = days / 7
            return weeks == 1 ? "1 week" : "\(weeks) weeks"
        } else {
            let months = days / 30
            return months == 1 ? "1 month" : "\(months) months"
        }
    }
    
    /// Format booking date range
    func bookingDateRange(to endDate: Date) -> String {
        let startFormatted = formatted("MMM d")
        let endFormatted = endDate.formatted("MMM d, yyyy")
        return "\(startFormatted) - \(endFormatted)"
    }
    
    /// Check if rental is overdue
    func isRentalOverdue(expectedReturnDate: Date) -> Bool {
        return Date() > expectedReturnDate
    }
    
    /// Calculate overdue days
    func overdueDays(from expectedReturnDate: Date) -> Int {
        guard Date() > expectedReturnDate else { return 0 }
        return Date().daysBetween(expectedReturnDate)
    }
    
    // MARK: - ISO8601 Support
    
    /// Convert to ISO8601 string for API
    var iso8601String: String {
        ISO8601DateFormatter().string(from: self)
    }
    
    /// Create date from ISO8601 string
    static func from(iso8601: String) -> Date? {
        ISO8601DateFormatter().date(from: iso8601)
    }
    
    // MARK: - Timestamp Support
    
    /// Convert to Unix timestamp (seconds)
    var timestamp: TimeInterval {
        timeIntervalSince1970
    }
    
    /// Convert to Unix timestamp (milliseconds)
    var timestampMilliseconds: Int64 {
        Int64(timeIntervalSince1970 * 1000)
    }
    
    /// Create date from Unix timestamp (seconds)
    static func from(timestamp: TimeInterval) -> Date {
        Date(timeIntervalSince1970: timestamp)
    }
    
    /// Create date from Unix timestamp (milliseconds)
    static func from(timestampMilliseconds: Int64) -> Date {
        Date(timeIntervalSince1970: TimeInterval(timestampMilliseconds) / 1000)
    }
    
    // MARK: - Supabase Timestamp Support
    
    /// Format for Supabase timestamp with timezone
    var supabaseTimestamp: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: self)
    }
    
    /// Parse Supabase timestamp
    static func fromSupabase(_ timestamp: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: timestamp)
    }
    
    // MARK: - Age Calculation
    
    /// Calculate age from date of birth
    var age: Int {
        let calendar = Calendar.current
        let ageComponents = calendar.dateComponents([.year], from: self, to: Date())
        return ageComponents.year ?? 0
    }
    
    // MARK: - Validation
    
    /// Check if date is valid for rental (not in past)
    var isValidRentalStartDate: Bool {
        self >= Date().startOfDay
    }
    
    /// Check if date is valid for rental end (after start)
    func isValidRentalEndDate(after startDate: Date) -> Bool {
        self > startDate
    }
    
    // MARK: - Business Days
    
    /// Check if date is a weekend
    var isWeekend: Bool {
        let weekday = Calendar.current.component(.weekday, from: self)
        return weekday == 1 || weekday == 7 // Sunday or Saturday
    }
    
    /// Check if date is a weekday
    var isWeekday: Bool {
        !isWeekend
    }
    
    /// Add business days (skipping weekends)
    func addingBusinessDays(_ days: Int) -> Date {
        var date = self
        var daysAdded = 0
        
        while daysAdded < abs(days) {
            date = date.adding(days: days > 0 ? 1 : -1)
            if date.isWeekday {
                daysAdded += 1
            }
        }
        
        return date
    }
}

// MARK: - DateRange Helper

struct DateRange {
    let start: Date
    let end: Date
    
    var duration: TimeInterval {
        end.timeIntervalSince(start)
    }
    
    var durationInDays: Int {
        start.daysBetween(end)
    }
    
    var formattedRange: String {
        start.bookingDateRange(to: end)
    }
    
    func contains(_ date: Date) -> Bool {
        date.isBetween(start, and: end)
    }
    
    func overlaps(with other: DateRange) -> Bool {
        start <= other.end && end >= other.start
    }
}

// MARK: - Calendar Extensions

extension Calendar {
    /// Get number of days in current month
    func daysInMonth(for date: Date) -> Int {
        range(of: .day, in: .month, for: date)?.count ?? 0
    }
}
