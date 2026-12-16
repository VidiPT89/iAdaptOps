import Foundation
import UserNotifications

/// Local-only workout reminders. Nothing leaves the device: these are
/// scheduled by iOS and delivered by iOS.
@MainActor
enum ReminderManager {
    /// Calendar weekday numbers (1 = Sunday ... 7 = Saturday) in the order the
    /// week is shown, Monday first.
    static let weekOrder = [2, 3, 4, 5, 6, 7, 1]

    /// Monday to Thursday, the training days.
    static let defaultWeekdays: Set<Int> = [2, 3, 4, 5]

    private static let weekdaysKey = "reminderWeekdays"
    /// Goes up with every change, so an older set still being added stops.
    private static var generation = 0

    /// The days the user wants to be reminded on. Never empty.
    static var weekdays: Set<Int> {
        get {
            let stored = UserDefaults.standard.array(forKey: weekdaysKey) as? [Int] ?? []
            let valid = Set(stored.filter { (1...7).contains($0) })
            return valid.isEmpty ? defaultWeekdays : valid
        }
        set {
            let value = newValue.isEmpty ? defaultWeekdays : newValue
            UserDefaults.standard.set(value.sorted(), forKey: weekdaysKey)
        }
    }

    static func weekdayKey(_ weekday: Int) -> String {
        ["weekday.sun", "weekday.mon", "weekday.tue", "weekday.wed",
         "weekday.thu", "weekday.fri", "weekday.sat"][(weekday - 1) % 7]
    }

    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound])
        } catch {
            return false
        }
    }

    /// Reminders are the only notifications the app has, so this clears
    /// everything, including the weekly ones version 1.0 left behind.
    static func cancelAll() {
        generation += 1
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    /// Replaces any pending reminders. Does nothing when notifications are
    /// not allowed.
    static func schedule(_ moments: [DateComponents]) async {
        cancelAll()
        let current = generation
        guard await requestAuthorization() else { return }

        let content = UNMutableNotificationContent()
        content.title = t("reminder.title")
        content.body = t("reminder.body")
        content.sound = .default

        let center = UNUserNotificationCenter.current()
        for (index, moment) in moments.enumerated() {
            // A later change has already replaced this set.
            guard current == generation else { return }
            let request = UNNotificationRequest(
                identifier: "iadaptops.reminder.\(current).\(index)",
                content: content,
                trigger: UNCalendarNotificationTrigger(dateMatching: moment, repeats: false)
            )
            try? await center.add(request)
        }
    }
}
