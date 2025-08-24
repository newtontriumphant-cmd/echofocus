import Foundation

/// Manages focus session statistics and analytics
class StatisticsManager {
    // MARK: - Private Properties
    
    /// The key for storing session history
    private let sessionHistoryKey = "com.echofocus.sessionHistory"
    
    /// The key for storing weekly statistics
    private let weeklyStatsKey = "com.echofocus.weeklyStats"
    
    /// The key for storing achievement progress
    private let achievementsKey = "com.echofocus.achievements"
    
    // MARK: - Public Methods
    
    /// Load session history from storage
    /// - Returns: Array of focus sessions
    func loadSessionHistory() -> [FocusSession] {
        guard let data = UserDefaults.standard.data(forKey: sessionHistoryKey),
              let sessions = try? JSONDecoder().decode([FocusSession].self, from: data) else {
            return []
        }
        
        return sessions
    }
    
    /// Save a completed focus session
    /// - Parameter session: The session to save
    func saveSession(_ session: FocusSession) {
        var sessions = loadSessionHistory()
        
        // Add the new session
        sessions.append(session)
        
        // Limit history to last 100 sessions
        if sessions.count > 100 {
            sessions = Array(sessions.suffix(100))
        }
        
        // Save updated sessions
        if let data = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(data, forKey: sessionHistoryKey)
        }
        
        // Update weekly statistics
        updateWeeklyStats(with: session)
        
        // Update achievements
        updateAchievements(with: session)
    }
    
    /// Get total focus time in seconds
    /// - Returns: Total focus time
    func getTotalFocusTime() -> TimeInterval {
        let sessions = loadSessionHistory()
        
        return sessions.reduce(0) { total, session in
            total + session.actualDuration
        }
    }
    
    /// Get average session duration in seconds
    /// - Returns: Average session duration
    func getAverageSessionDuration() -> TimeInterval {
        let sessions = loadSessionHistory()
        
        guard !sessions.isEmpty else { return 0 }
        
        let totalDuration = sessions.reduce(0) { total, session in
            total + session.actualDuration
        }
        
        return totalDuration / Double(sessions.count)
    }
    
    /// Get average session rating
    /// - Returns: Average rating (1-5)
    func getAverageRating() -> Double {
        let sessions = loadSessionHistory().filter { $0.userRating != nil }
        
        guard !sessions.isEmpty else { return 0 }
        
        let totalRating = sessions.reduce(0) { total, session in
            total + (session.userRating ?? 0)
        }
        
        return Double(totalRating) / Double(sessions.count)
    }
    
    /// Get most used soundscape
    /// - Returns: The most frequently used soundscape name
    func getMostUsedSoundscape() -> String? {
        let sessions = loadSessionHistory()
        
        guard !sessions.isEmpty else { return nil }
        
        // Count soundscape usage
        var soundscapeCounts: [String: Int] = [:]
        
        for session in sessions {
            let name = session.soundscape.name
            soundscapeCounts[name] = (soundscapeCounts[name] ?? 0) + 1
        }
        
        // Find the most used soundscape
        return soundscapeCounts.max(by: { $0.value < $1.value })?.key
    }
    
    /// Get weekly focus statistics
    /// - Returns: Dictionary of week start dates to total focus time
    func getWeeklyStats() -> [Date: TimeInterval] {
        guard let data = UserDefaults.standard.data(forKey: weeklyStatsKey),
              let stats = try? JSONDecoder().decode([String: TimeInterval].self, from: data) else {
            return [:]
        }
        
        // Convert string keys back to dates
        var result: [Date: TimeInterval] = [:]
        let dateFormatter = ISO8601DateFormatter()
        
        for (dateString, duration) in stats {
            if let date = dateFormatter.date(from: dateString) {
                result[date] = duration
            }
        }
        
        return result
    }
    
    /// Get focus time for the current week
    /// - Returns: Total focus time for this week
    func getCurrentWeekFocusTime() -> TimeInterval {
        let weeklyStats = getWeeklyStats()
        let currentWeekStart = startOfWeek(for: Date())
        
        return weeklyStats[currentWeekStart] ?? 0
    }
    
    /// Get focus time for the previous week
    /// - Returns: Total focus time for last week
    func getPreviousWeekFocusTime() -> TimeInterval {
        let weeklyStats = getWeeklyStats()
        let calendar = Calendar.current
        
        guard let previousWeekDate = calendar.date(byAdding: .weekOfYear, value: -1, to: Date()) else {
            return 0
        }
        
        let previousWeekStart = startOfWeek(for: previousWeekDate)
        
        return weeklyStats[previousWeekStart] ?? 0
    }
    
    /// Get week-over-week change in focus time
    /// - Returns: Percentage change from last week to this week
    func getWeekOverWeekChange() -> Double {
        let currentWeekTime = getCurrentWeekFocusTime()
        let previousWeekTime = getPreviousWeekFocusTime()
        
        guard previousWeekTime > 0 else {
            return currentWeekTime > 0 ? 100 : 0
        }
        
        return ((currentWeekTime - previousWeekTime) / previousWeekTime) * 100
    }
    
    /// Get daily focus times for the current week
    /// - Returns: Dictionary of weekday to focus time
    func getDailyFocusTimes() -> [Int: TimeInterval] {
        let sessions = loadSessionHistory()
        let calendar = Calendar.current
        let currentWeekStart = startOfWeek(for: Date())
        let nextWeekStart = calendar.date(byAdding: .weekOfYear, value: 1, to: currentWeekStart)!
        
        // Filter sessions for the current week
        let thisWeekSessions = sessions.filter { session in
            let sessionDate = session.startTime
            return sessionDate >= currentWeekStart && sessionDate < nextWeekStart
        }
        
        // Group by weekday
        var dailyTimes: [Int: TimeInterval] = [:]
        
        for session in thisWeekSessions {
            let weekday = calendar.component(.weekday, from: session.startTime)
            let duration = session.actualDuration
            
            dailyTimes[weekday] = (dailyTimes[weekday] ?? 0) + duration
        }
        
        return dailyTimes
    }
    
    /// Get achievements progress
    /// - Returns: Dictionary of achievement IDs to progress (0-1)
    func getAchievementsProgress() -> [String: Double] {
        guard let data = UserDefaults.standard.data(forKey: achievementsKey),
              let progress = try? JSONDecoder().decode([String: Double].self, from: data) else {
            return [:]
        }
        
        return progress
    }
    
    /// Get most productive time of day
    /// - Returns: Hour of day (0-23) with most focus time
    func getMostProductiveHour() -> Int? {
        let sessions = loadSessionHistory()
        
        guard !sessions.isEmpty else { return nil }
        
        // Group sessions by hour
        var hourlyTimes: [Int: TimeInterval] = [:]
        let calendar = Calendar.current
        
        for session in sessions {
            let hour = calendar.component(.hour, from: session.startTime)
            hourlyTimes[hour] = (hourlyTimes[hour] ?? 0) + session.actualDuration
        }
        
        // Find hour with most focus time
        return hourlyTimes.max(by: { $0.value < $1.value })?.key
    }
    
    // MARK: - Private Methods
    
    /// Update weekly statistics with a new session
    /// - Parameter session: The completed session
    private func updateWeeklyStats(with session: FocusSession) {
        var weeklyStats = getWeeklyStats()
        let weekStart = startOfWeek(for: session.startTime)
        
        // Add session duration to the week's total
        weeklyStats[weekStart] = (weeklyStats[weekStart] ?? 0) + session.actualDuration
        
        // Convert dates to strings for storage
        var stringStats: [String: TimeInterval] = [:]
        let dateFormatter = ISO8601DateFormatter()
        
        for (date, duration) in weeklyStats {
            let dateString = dateFormatter.string(from: date)
            stringStats[dateString] = duration
        }
        
        // Save updated stats
        if let data = try? JSONEncoder().encode(stringStats) {
            UserDefaults.standard.set(data, forKey: weeklyStatsKey)
        }
    }
    
    /// Update achievements with a new session
    /// - Parameter session: The completed session
    private func updateAchievements(with session: FocusSession) {
        var achievements = getAchievementsProgress()
        
        // Update total focus time achievement
        let totalTime = getTotalFocusTime() + session.actualDuration
        let hourTarget = 10 * 60 * 60 // 10 hours
        achievements["total_focus_time"] = min(1.0, totalTime / Double(hourTarget))
        
        // Update session streak achievement
        if let streakCount = calculateCurrentStreak() {
            let streakTarget = 7 // 7 day streak
            achievements["focus_streak"] = min(1.0, Double(streakCount) / Double(streakTarget))
        }
        
        // Update session count achievement
        let sessionCount = loadSessionHistory().count + 1
        let sessionTarget = 50 // 50 sessions
        achievements["session_count"] = min(1.0, Double(sessionCount) / Double(sessionTarget))
        
        // Save updated achievements
        if let data = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(data, forKey: achievementsKey)
        }
    }
    
    /// Calculate the current focus streak in days
    /// - Returns: Number of consecutive days with focus sessions
    private func calculateCurrentStreak() -> Int? {
        let sessions = loadSessionHistory()
        
        guard !sessions.isEmpty else { return nil }
        
        // Sort sessions by date (newest first)
        let sortedSessions = sessions.sorted { $0.startTime > $1.startTime }
        
        // Get unique days with sessions
        let calendar = Calendar.current
        var uniqueDays: Set<Date> = []
        
        for session in sortedSessions {
            let day = calendar.startOfDay(for: session.startTime)
            uniqueDays.insert(day)
        }
        
        // Convert to array and sort (newest first)
        let sortedDays = Array(uniqueDays).sorted(by: >)
        
        // Calculate streak
        var streak = 1
        let today = calendar.startOfDay(for: Date())
        
        // Check if there's a session today
        guard let firstDay = sortedDays.first,
              calendar.isDate(firstDay, inSameDayAs: today) else {
            return 0
        }
        
        // Count consecutive days
        for i in 0..<(sortedDays.count - 1) {
            let currentDay = sortedDays[i]
            let nextDay = sortedDays[i + 1]
            
            // Check if days are consecutive
            let daysBetween = calendar.dateComponents([.day], from: nextDay, to: currentDay).day ?? 0
            
            if daysBetween == 1 {
                streak += 1
            } else {
                break
            }
        }
        
        return streak
    }
    
    /// Get the start of the week containing a date
    /// - Parameter date: The date
    /// - Returns: Start of the week
    private func startOfWeek(for date: Date) -> Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return calendar.date(from: components)!
    }
}

