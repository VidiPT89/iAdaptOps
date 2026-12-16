import SwiftData
import XCTest
@testable import iAdaptOps

/// Every answer has to count, and the pace has to follow the person.
final class PlanPacingTests: XCTestCase {
    private func effort(_ day: ProgramDay) -> Int { day.params.work * day.params.rounds }

    // MARK: - Every answer changes something

    func testEveryConditionAndLimitationAffectsThePlan() {
        let baseline = CarePlanGenerator.rules(for: HealthProfile(activity: .regular))
        for condition in ChronicCondition.allCases {
            let rules = CarePlanGenerator.rules(for: HealthProfile(conditions: [condition], activity: .regular))
            XCTAssertNotEqual(rules, baseline, "\(condition) changes nothing")
            XCTAssertLessThanOrEqual(rules.tier, baseline.tier)
        }
        for limitation in PhysicalLimitation.allCases {
            let rules = CarePlanGenerator.rules(for: HealthProfile(limitations: [limitation], activity: .regular))
            XCTAssertNotEqual(rules, baseline, "\(limitation) changes nothing")
        }
    }

    func testPlansAfterBirthAvoidLungesAndHolds() {
        for day in CarePlanGenerator.days(for: HealthProfile(conditions: [.postpartum], energy: 5, activity: .regular)) {
            for ref in day.exercises {
                let info = ExerciseCareInfo.info(ref.exercise)
                XCTAssertLessThanOrEqual(info.level, 2)
                XCTAssertTrue(info.loads.isDisjoint(with: [.isometric, .deepRange]))
            }
        }
    }

    // MARK: - Pace

    func testEnergyLimitedPlansNeverGetHarderOnTheirOwn() {
        for condition in [ChronicCondition.chronicFatigue, .longCovid, .pots] {
            let days = CarePlanGenerator.days(for: HealthProfile(conditions: [condition]))
            XCTAssertEqual(Set(days.map(effort)), [40], "\(condition)")
        }
    }

    func testThreeGoodRecoveriesOfferAStepAndOnlyAcceptingTakesIt() {
        var profile = HealthProfile(conditions: [.chronicFatigue])
        for index in 1...3 {
            XCTAssertFalse(profile.canStepUp(phase: 2))
            profile = profile.answering(.good, session: "\(index)", phase: 2, isConclusive: true)
        }
        XCTAssertEqual(profile.allowedStage, 0)
        XCTAssertTrue(profile.canStepUp(phase: 2))
        XCTAssertFalse(profile.canStepUp(phase: 0), "Nothing to step up to yet")

        XCTAssertEqual(profile.steppingUp(false).allowedStage, 0)
        XCTAssertFalse(profile.steppingUp(false).canStepUp(phase: 2))
        XCTAssertEqual(profile.steppingUp(true).allowedStage, 1)
    }

    func testTirednessOrStrongDiscomfortStartTheCountAgain() {
        var profile = HealthProfile(conditions: [.pots])
        profile = profile.answering(.good, session: "1", phase: 3, isConclusive: true)
        XCTAssertEqual(profile.pacing?.goodInARow, 1)
        XCTAssertEqual(profile.answering(.tired, session: "2", phase: 3, isConclusive: true).pacing?.goodInARow, 0)
        XCTAssertEqual(profile.answering(.good, session: "2", phase: 3, isConclusive: false).pacing?.goodInARow, 0)
    }

    func testABadRecoveryMakesThePlanGentlerAndStopsAtTheGentlest() {
        var profile = HealthProfile(activity: .regular)
        let before = CarePlanGenerator.days(for: profile)[27]
        profile = profile.answering(.worse, session: "1", phase: 3, isConclusive: true)
        XCTAssertEqual(profile.allowedStage, 2)
        XCTAssertLessThan(effort(CarePlanGenerator.days(for: profile)[27]), effort(before))
        for index in 2...6 {
            profile = profile.answering(.worse, session: "\(index)", phase: 3, isConclusive: true)
        }
        XCTAssertEqual(profile.allowedStage, 0)
    }

    func testProfilesFromVersionOneStillOpen() throws {
        let old = #"{"age":50,"conditions":["lupus"],"limitations":[],"energy":3,"activity":"light"}"#
        let profile = try HealthProfile(json: old)
        XCTAssertNil(profile.pacing)
        XCTAssertEqual(profile.allowedStage, PlanPacing.lastStage)
    }

    func testTheFullestProfileFitsTheSecurityRules() throws {
        let profile = HealthProfile(
            age: 110, weightKg: 123.456, heightCm: 187.654,
            conditions: Set(ChronicCondition.allCases), otherConditions: String(repeating: "\u{1F9E1}", count: 200),
            limitations: Set(PhysicalLimitation.allCases), energy: 5, activity: .regular,
            pacing: PlanPacing(stage: 3, goodInARow: 3, answeredSession: UUID().uuidString)
        )
        XCTAssertLessThanOrEqual(try XCTUnwrap(profile.sanitized.encoded).count, 4000)
    }

    // MARK: - Cycles

    private func log(_ days: [Int], from start: TimeInterval = 0) -> [(dayIndex: Int, date: Date)] {
        days.enumerated().map { ($0.element, Date(timeIntervalSince1970: start + Double($0.offset) * 86_400)) }
    }

    func testDayOneAfterAFullCycleStartsTheNext() {
        let full = log(Array(1...28))
        XCTAssertTrue(ProgramCycle.current(of: full).isComplete)

        let repeated = ProgramCycle.current(of: full + log([14], from: 1e8))
        XCTAssertEqual(repeated.number, 1)
        XCTAssertTrue(repeated.isComplete)

        let second = ProgramCycle.current(of: (full + log([1, 2], from: 1e8)).reversed())
        XCTAssertEqual(second.number, 2)
        XCTAssertEqual(second.completedDays, [1, 2])
    }

    func testRepeatingDayOneEarlyDoesNotStartACycle() {
        let cycle = ProgramCycle.current(of: log([1, 2, 1, 3]))
        XCTAssertEqual(cycle.number, 1)
        XCTAssertEqual(cycle.completedDays, [1, 2, 3])
    }

    func testEveryCycleIsASafeAndDifferentPlan() {
        let profile = HealthProfile(limitations: [.kneePain], activity: .light)
        let rules = CarePlanGenerator.rules(for: profile)
        let first = CarePlanGenerator.days(for: profile)
        for cycle in 2...6 {
            let days = CarePlanGenerator.days(for: profile, cycle: cycle)
            XCTAssertTrue(days.allSatisfy { day in
                Set(day.exercises).count == 4 && day.exercises.allSatisfy { rules.allows($0.exercise) }
            })
        }
        XCTAssertNotEqual(CarePlanGenerator.days(for: profile, cycle: 2).map(\.exercises), first.map(\.exercises))
    }

    // MARK: - Training days

    func testTheNextTrainingDayFollowsTheChosenWeekdays() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Lisbon")!
        let friday = calendar.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 10))!
        XCTAssertEqual(TrainingWeek.daysUntilNext(from: friday, weekdays: [2, 3, 4, 5], calendar: calendar), 3)
        XCTAssertEqual(TrainingWeek.daysUntilNext(from: friday, weekdays: [6], calendar: calendar), 0)
        XCTAssertEqual(TrainingWeek.daysUntilNext(from: friday, weekdays: [5], calendar: calendar), 6)

        var snapshot = WidgetSnapshot(
            language: "pt", completed: 1, total: 28, startDate: .distantPast,
            next: .init(dayIndex: 2, week: 1, title: "x", minutes: 10)
        )
        XCTAssertEqual(snapshot.status(at: friday, calendar: calendar), .restDay)
        snapshot.trainingWeekdays = [6]
        XCTAssertEqual(snapshot.status(at: friday, calendar: calendar), .workout)
        snapshot.isPaused = true
        XCTAssertEqual(snapshot.status(at: friday, calendar: calendar), .paused)
    }
}

final class ReminderTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Lisbon")!
        return calendar
    }()

    private func date(_ day: Int, _ hour: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    /// The days of December 2026 the first reminders fall on.
    private func firstDays(now: Date, start: Date, trained: Bool = false, weekdays: Set<Int> = [2, 3, 4, 5]) -> [Int?] {
        TrainingWeek.reminders(
            at: date(1, 9), weekdays: weekdays, from: start,
            hasTrainedToday: trained, now: now, calendar: calendar
        ).prefix(3).map(\.day)
    }

    func testRemindersFollowTheTrainingDays() {
        // Wednesday 16 December 2026, before nine.
        XCTAssertEqual(firstDays(now: date(16, 8), start: date(1, 0)), [16, 17, 21])
        XCTAssertEqual(firstDays(now: date(16, 8), start: date(1, 0), weekdays: [7]), [19, 26, 2])
    }

    func testNothingRingsBeforeTheStartNorAfterTraining() {
        XCTAssertEqual(firstDays(now: date(16, 8), start: date(21, 0)), [21, 22, 23])
        XCTAssertEqual(firstDays(now: date(16, 8), start: date(1, 0), trained: true), [17, 21, 22])
        XCTAssertEqual(firstDays(now: date(16, 10), start: date(1, 0)), [17, 21, 22], "Nine has passed")
    }

    func testRemindersStayUnderTheSystemLimitAndKeepTheHour() {
        let all = TrainingWeek.reminders(
            at: date(1, 9), weekdays: Set(1...7), from: date(1, 0),
            hasTrainedToday: false, now: date(16, 8), calendar: calendar
        )
        XCTAssertEqual(all.count, 60)
        XCTAssertTrue(all.allSatisfy { $0.hour == 9 && $0.minute == 0 })
        XCTAssertEqual(TrainingWeek.reminders(
            at: date(1, 9), weekdays: [2], from: .distantPast,
            hasTrainedToday: false, now: date(16, 8), calendar: calendar
        ).count, 60)
    }
}

@MainActor
final class PlanFollowsThePersonTests: XCTestCase {
    private var context: ModelContext!

    private func makeProgram(_ profile: HealthProfile? = HealthProfile(activity: .light)) throws -> ProgramViewModel {
        let container = try ModelContainer(
            for: ProgramState.self, CompletedSession.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        context = ModelContext(container)
        let viewModel = ProgramViewModel()
        viewModel.load(context: context)
        viewModel.startProgram(startDate: .distantPast, reminderTime: nil, medicalClearance: true, healthProfile: profile)
        return viewModel
    }

    private func log(_ day: Int, daysAgo: Int, in viewModel: ProgramViewModel, discomfort: Int? = nil) {
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date())!
        context.insert(CompletedSession(dayIndex: day, date: date, durationSeconds: 600, energy: 4, discomfort: discomfort))
        viewModel.refresh()
    }

    func testRecoveryIsAskedOnceFromTheNextDay() throws {
        let viewModel = try makeProgram()
        XCTAssertNil(viewModel.sessionAwaitingRecovery)
        log(1, daysAgo: 1, in: viewModel)
        XCTAssertNotNil(viewModel.sessionAwaitingRecovery)
        viewModel.answerRecovery(.good)
        XCTAssertNil(viewModel.sessionAwaitingRecovery)
        log(2, daysAgo: 0, in: viewModel)
        XCTAssertNil(viewModel.sessionAwaitingRecovery, "Too soon to tell")
    }

    func testWithEnergyLimitingIllnessAnEarlyGoodAnswerIsNotTrusted() throws {
        let everyDay = Set(1...7)
        let before = ReminderManager.weekdays
        defer { ReminderManager.weekdays = before }

        // Trained yesterday, and today is a training day: asked, not counted.
        let viewModel = try makeProgram(HealthProfile(conditions: [.chronicFatigue]))
        viewModel.updateTrainingWeekdays(everyDay)
        log(1, daysAgo: 1, in: viewModel)
        viewModel.answerRecovery(.good)
        XCTAssertEqual(viewModel.healthProfile?.pacing?.goodInARow, 0)

        // On a rest day it waits until the setback would have shown.
        let resting = try makeProgram(HealthProfile(conditions: [.chronicFatigue]))
        let tomorrow = Calendar.current.component(.weekday, from: .now) % 7 + 1
        resting.updateTrainingWeekdays([tomorrow])
        log(1, daysAgo: 1, in: resting)
        XCTAssertNil(resting.sessionAwaitingRecovery)
        log(2, daysAgo: 0, in: resting)
        resting.refresh(now: Calendar.current.date(byAdding: .hour, value: 49, to: .now)!)
        resting.answerRecovery(.good)
        XCTAssertEqual(resting.healthProfile?.pacing?.goodInARow, 1)
    }

    func testOldWorkoutsAndUnansweredQuestionnairesAreNotAskedAbout() throws {
        let stale = try makeProgram()
        log(1, daysAgo: 9, in: stale)
        XCTAssertNil(stale.sessionAwaitingRecovery)
        let blank = try makeProgram(nil)
        log(1, daysAgo: 1, in: blank)
        XCTAssertNil(blank.sessionAwaitingRecovery)
    }

    func testPausingHoldsThePlanAndResumingEasesIt() throws {
        let viewModel = try makeProgram()
        for day in 1...20 { log(day, daysAgo: 30 - day, in: viewModel) }
        let next = viewModel.nextDayIndex
        viewModel.pauseProgram()
        XCTAssertTrue(viewModel.isPaused)
        viewModel.resumeProgram()
        XCTAssertFalse(viewModel.isPaused)
        XCTAssertEqual(viewModel.nextDayIndex, next)
        XCTAssertEqual(viewModel.healthProfile?.allowedStage, 1, "Week 6 is phase 2, so one below")
        XCTAssertTrue(viewModel.isPaceHeldBack)
    }

    func testANewFatigueConditionDropsAnEarlierPace() throws {
        let viewModel = try makeProgram(HealthProfile(pacing: PlanPacing(stage: 2)))
        var profile = try XCTUnwrap(viewModel.healthProfile)
        profile.conditions = [.longCovid]
        viewModel.updateHealthProfile(profile)
        XCTAssertEqual(viewModel.healthProfile?.allowedStage, 0)
    }

    func testTheCheckInIsAddedToTheLoggedWorkout() throws {
        let viewModel = try makeProgram()
        let day = try XCTUnwrap(viewModel.nextDay)
        let id = try XCTUnwrap(viewModel.complete(day: day, durationSeconds: 300, lowEnergy: false))
        XCTAssertEqual(viewModel.completedCount, 1, "Counts before the check-in")
        viewModel.updateCheckIn(id, energy: 4, discomfort: 2, note: "Bem")
        XCTAssertEqual(viewModel.sessions.count, 1)
        XCTAssertEqual(viewModel.sessions.first?.energy, 4)
        XCTAssertEqual(viewModel.sessions.first?.note, "Bem")
    }

    func testANewDayClearsTheLowEnergyChoiceAndAsksForTheNextWorkout() throws {
        let viewModel = try makeProgram()
        viewModel.complete(day: try XCTUnwrap(viewModel.nextDay), durationSeconds: 300, lowEnergy: false)
        viewModel.lowEnergyToday = true
        viewModel.seatedToday = true
        viewModel.refresh()
        XCTAssertTrue(viewModel.lowEnergyToday)
        XCTAssertTrue(viewModel.hasTrainedToday)

        viewModel.refresh(now: Calendar.current.date(byAdding: .day, value: 1, to: .now)!)
        XCTAssertFalse(viewModel.lowEnergyToday)
        XCTAssertFalse(viewModel.seatedToday)
        XCTAssertFalse(viewModel.hasTrainedToday)
        XCTAssertNotNil(viewModel.sessionAwaitingRecovery)
    }

    func testACheckInCanBeCorrectedAndCleared() throws {
        let viewModel = try makeProgram()
        let id = try XCTUnwrap(viewModel.complete(day: try XCTUnwrap(viewModel.nextDay), durationSeconds: 300, lowEnergy: false, energy: 1, note: "x"))
        viewModel.updateCheckIn(id, energy: nil, discomfort: 3, note: nil)
        XCTAssertNil(viewModel.sessions.first?.energy)
        XCTAssertNil(viewModel.sessions.first?.note)
        XCTAssertEqual(viewModel.sessions.first?.discomfort, 3)
        XCTAssertNil(CheckIn(note: "  \n").trimmedNote)
        XCTAssertEqual(CheckIn(note: String(repeating: "a", count: 600)).trimmedNote?.count, CheckIn.noteLimit)
    }

    func testANewCycleKeepsHistoryAndAchievements() throws {
        let viewModel = try makeProgram()
        for day in 1...28 { log(day, daysAgo: 40 - day, in: viewModel) }
        XCTAssertTrue(viewModel.isProgramComplete)
        let planned = try XCTUnwrap(viewModel.day(at: 1))
        viewModel.complete(day: planned, durationSeconds: 600, lowEnergy: false)
        XCTAssertFalse(viewModel.isProgramComplete)
        XCTAssertEqual(viewModel.cycle.number, 2)
        XCTAssertEqual(viewModel.nextDayIndex, 2)
        XCTAssertEqual(viewModel.day(at: 1), planned, "The plan shown before starting is the one that is used")
        XCTAssertEqual(viewModel.sessions.count, 29)
        XCTAssertTrue(viewModel.isUnlocked(Achievement.finalChallenge))
    }

    func testStoppingEarlyCountsOnlyOnceTheMainBlockIsUnderWay() throws {
        let day = try XCTUnwrap(CarePlanGenerator.days(for: .empty).first)
        let player = SessionPlayerViewModel(day: day, lowEnergy: false)
        while player.currentStep.block == .warmup {
            XCTAssertFalse(player.canSaveEarly)
            player.skipForward()
        }
        XCTAssertFalse(player.canSaveEarly, "The first exercise has only just started")
        player.skipForward()
        XCTAssertTrue(player.canSaveEarly)
        player.finishEarly()
        XCTAssertTrue(player.isFinished)
    }

    func testTrendsSkipMissingAnswersAndRunOldestFirst() throws {
        let viewModel = try makeProgram()
        log(1, daysAgo: 3, in: viewModel, discomfort: 5)
        log(2, daysAgo: 2, in: viewModel)
        log(3, daysAgo: 1, in: viewModel, discomfort: 0)
        XCTAssertEqual(CheckInTrends.points(viewModel.sessions, \.discomfort).map(\.value), [5, 0])
    }

    func testTheReportIsAPDFInBothLanguages() throws {
        let manager = LocalizationManager.shared
        let original = manager.current
        defer { manager.current = original }
        let viewModel = try makeProgram()
        for day in 1...28 { log(day, daysAgo: 40 - day, in: viewModel, discomfort: 2) }
        for language in Lang.allCases {
            manager.current = language
            let data = ProgressReport.data(sessions: viewModel.sessions, name: "Ana")
            XCTAssertEqual(data.prefix(4), Data("%PDF".utf8))
            XCTAssertEqual(ProgressReport.summary(viewModel.sessions).count, 3)
        }
    }

    func testNewTextsExist() {
        for answer in RecoveryAnswer.allCases {
            XCTAssertNotNil(tIfPresent(answer.titleKey))
            XCTAssertNotNil(tIfPresent(answer.feedbackKey))
        }
    }
}
