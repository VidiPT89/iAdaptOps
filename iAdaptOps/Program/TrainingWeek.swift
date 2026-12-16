import Foundation

/// The weekdays someone trains on, and when to remind them.
/// Weekday numbers are the calendar's: 1 = Sunday ... 7 = Saturday.
enum TrainingWeek {
    /// Zero when `date` is itself a training day.
    static func daysUntilNext(from date: Date, weekdays: Set<Int>, calendar: Calendar = .current) -> Int {
        let today = calendar.component(.weekday, from: date)
        return (0..<7).first { weekdays.contains((today - 1 + $0) % 7 + 1) } ?? 0
    }

    /// iOS keeps at most 64 pending notifications per app. Sixty cover fifteen
    /// weeks of four days, and are renewed every time the app opens.
    static let reminderLimit = 60

    /// The moments to ring at, soonest first: the training days from the start
    /// date on, leaving out today once it is trained on or the time has passed.
    static func reminders(
        at time: Date,
        weekdays: Set<Int>,
        from start: Date,
        hasTrainedToday: Bool,
        now: Date,
        calendar: Calendar = .current
    ) -> [DateComponents] {
        guard !weekdays.isEmpty else { return [] }
        let clock = calendar.dateComponents([.hour, .minute], from: time)
        let today = calendar.startOfDay(for: now)
        let firstDay = max(today, calendar.startOfDay(for: start))
        var moments: [DateComponents] = []
        var offset = 0
        while moments.count < reminderLimit, offset < reminderLimit * 7 {
            defer { offset += 1 }
            guard let day = calendar.date(byAdding: .day, value: offset, to: firstDay),
                  weekdays.contains(calendar.component(.weekday, from: day)),
                  !(hasTrainedToday && day == today) else { continue }
            var moment = calendar.dateComponents([.year, .month, .day], from: day)
            moment.hour = clock.hour
            moment.minute = clock.minute
            if let date = calendar.date(from: moment), date > now { moments.append(moment) }
        }
        return moments
    }
}
