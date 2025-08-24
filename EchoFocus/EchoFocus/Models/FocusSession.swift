import Foundation

/// Represents a single focus session
struct FocusSession: Identifiable, Codable {
    /// Unique identifier for the session
    let id: UUID
    
    /// When the session started
    let startTime: Date
    
    /// When the session ended (nil if still in progress)
    var endTime: Date?
    
    /// The planned duration in seconds
    let duration: TimeInterval
    
    /// The environment profile at the start of the session
    let environment: EnvironmentProfile?
    
    /// The soundscape used for this session
    let soundscape: Soundscape
    
    /// Any pauses that occurred during the session
    var pauses: [SessionPause] = []
    
    /// User rating of the session effectiveness (1-5)
    var userRating: Int?
    
    /// User notes about the session
    var notes: String?
    
    /// Initialize a new focus session
    /// - Parameters:
    ///   - id: Unique identifier (defaults to a new UUID)
    ///   - startTime: When the session started
    ///   - endTime: When the session ended (nil if still in progress)
    ///   - duration: The planned duration in seconds
    ///   - environment: The environment profile at the start
    ///   - soundscape: The soundscape used
    init(
        id: UUID = UUID(),
        startTime: Date,
        endTime: Date? = nil,
        duration: TimeInterval,
        environment: EnvironmentProfile?,
        soundscape: Soundscape,
        pauses: [SessionPause] = [],
        userRating: Int? = nil,
        notes: String? = nil
    ) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.duration = duration
        self.environment = environment
        self.soundscape = soundscape
        self.pauses = pauses
        self.userRating = userRating
        self.notes = notes
    }
    
    /// Calculate the actual duration of the session
    var actualDuration: TimeInterval {
        guard let endTime = endTime else {
            // If session is still in progress, calculate duration until now
            return Date().timeIntervalSince(startTime) - totalPauseDuration
        }
        
        return endTime.timeIntervalSince(startTime) - totalPauseDuration
    }
    
    /// Calculate the total duration of all pauses
    var totalPauseDuration: TimeInterval {
        pauses.reduce(0) { total, pause in
            total + pause.duration
        }
    }
    
    /// Check if the session is currently active
    var isActive: Bool {
        return endTime == nil
    }
    
    /// Calculate the completion percentage of the session
    var completionPercentage: Double {
        if duration <= 0 {
            return isActive ? 0 : 100
        }
        
        let percentage = (actualDuration / duration) * 100
        return min(percentage, 100)
    }
    
    /// Add a pause to the session
    /// - Parameter pause: The pause to add
    mutating func addPause(_ pause: SessionPause) {
        pauses.append(pause)
    }
    
    /// Set the user rating for this session
    /// - Parameter rating: The rating (1-5)
    mutating func setRating(_ rating: Int) {
        guard (1...5).contains(rating) else { return }
        userRating = rating
    }
    
    /// Set user notes for this session
    /// - Parameter notes: The notes text
    mutating func setNotes(_ notes: String) {
        self.notes = notes
    }
}

/// Represents a pause during a focus session
struct SessionPause: Codable {
    /// When the pause started
    let startTime: Date
    
    /// When the pause ended (nil if still paused)
    var endTime: Date?
    
    /// Calculate the duration of the pause
    var duration: TimeInterval {
        guard let endTime = endTime else {
            // If still paused, calculate duration until now
            return Date().timeIntervalSince(startTime)
        }
        
        return endTime.timeIntervalSince(startTime)
    }
    
    /// Initialize a new session pause
    /// - Parameters:
    ///   - startTime: When the pause started
    ///   - endTime: When the pause ended (nil if still paused)
    init(startTime: Date, endTime: Date? = nil) {
        self.startTime = startTime
        self.endTime = endTime
    }
}

