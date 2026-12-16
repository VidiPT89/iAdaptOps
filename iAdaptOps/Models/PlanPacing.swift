import Foundation

/// How the person felt the day after a session. Asked then, not right after
/// the workout, because with many of these conditions the cost of doing too
/// much only shows up hours or days later.
enum RecoveryAnswer: String, CaseIterable, Identifiable {
    case good, tired, worse

    var id: String { rawValue }
    var titleKey: String { "recovery.\(rawValue)" }
    var feedbackKey: String { "recovery.feedback.\(rawValue)" }
}

/// What the plan has learned from those answers. It lives inside the health
/// profile, so it syncs with it and stays in the private document only the
/// owner can read.
struct PlanPacing: Codable, Equatable {
    /// The highest of the four phases (0 to 3) the plan may reach for now.
    /// Nil means nobody has changed it, so the default for the profile applies.
    var stage: Int?
    /// Good recoveries in a row since the last change of pace.
    var goodInARow: Int = 0
    /// The workout the last answer was about, so it is only asked once.
    var answeredSession: String?

    static let lastStage = 3
    /// How many good recoveries it takes before a step up is offered.
    static let goodNeeded = 3
}

extension HealthProfile {
    /// Illnesses where effort beyond the person's limit can cause a relapse.
    /// Their plans never get harder on their own, only when the person agrees.
    var isEnergyLimited: Bool {
        !conditions.isDisjoint(with: [.chronicFatigue, .longCovid, .pots])
    }

    /// The highest phase the plan may use today.
    var allowedStage: Int {
        let fallback = isEnergyLimited ? 0 : PlanPacing.lastStage
        return min(max(pacing?.stage ?? fallback, 0), PlanPacing.lastStage)
    }

    /// Takes in one answer. `phase` is the phase the calendar is in and
    /// `isConclusive` whether a good answer can be trusted: not after strong
    /// discomfort, nor before a delayed setback would have shown.
    func answering(_ answer: RecoveryAnswer, session: String, phase: Int, isConclusive: Bool) -> HealthProfile {
        var copy = self
        var pacing = self.pacing ?? PlanPacing()
        pacing.answeredSession = session
        switch answer {
        case .good where isConclusive:
            pacing.goodInARow = min(pacing.goodInARow + 1, PlanPacing.goodNeeded)
        case .good, .tired:
            pacing.goodInARow = 0
        case .worse:
            pacing.goodInARow = 0
            pacing.stage = max(0, min(allowedStage, phase) - 1)
        }
        copy.pacing = pacing
        return copy
    }

    /// One phase gentler, used when coming back from a pause.
    func easedBack(phase: Int) -> HealthProfile {
        var copy = self
        var pacing = self.pacing ?? PlanPacing()
        pacing.stage = max(0, min(allowedStage, phase) - 1)
        pacing.goodInARow = 0
        copy.pacing = pacing
        return copy
    }

    /// A step up is only ever offered, and only when the calendar is ahead of
    /// the pace and the last few recoveries were good.
    func canStepUp(phase: Int) -> Bool {
        allowedStage < phase && (pacing?.goodInARow ?? 0) >= PlanPacing.goodNeeded
    }

    /// Answers the offer: either way the count starts again.
    func steppingUp(_ accepted: Bool) -> HealthProfile {
        var copy = self
        var pacing = self.pacing ?? PlanPacing()
        if accepted { pacing.stage = min(allowedStage + 1, PlanPacing.lastStage) }
        pacing.goodInARow = 0
        copy.pacing = pacing
        return copy
    }
}
