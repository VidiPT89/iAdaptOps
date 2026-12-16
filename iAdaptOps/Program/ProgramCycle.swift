import Foundation

/// Where the person is when they go round the 28 sessions more than once.
/// Worked out from the workout log itself, so it needs nothing stored and is
/// the same on every device.
struct ProgramCycle: Equatable {
    /// 1 the first time round.
    var number = 1
    /// Days done in this cycle.
    var completedDays: Set<Int> = []
    /// When this cycle's first workout was logged; nil during the first one.
    var startedAt: Date?

    var isComplete: Bool { completedDays.count >= ProgramData.totalDays }

    /// Once all 28 days are done, doing Day 1 again starts the next cycle.
    /// Repeating any other day leaves the finished cycle as it is.
    static func current(of workouts: [(dayIndex: Int, date: Date)]) -> ProgramCycle {
        var cycle = ProgramCycle()
        for workout in workouts.sorted(by: { $0.date < $1.date }) {
            if cycle.isComplete, workout.dayIndex == 1 {
                cycle = ProgramCycle(number: cycle.number + 1, startedAt: workout.date)
            }
            cycle.completedDays.insert(workout.dayIndex)
        }
        return cycle
    }
}
