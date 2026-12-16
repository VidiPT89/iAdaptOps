import SwiftUI

/// Asks, from the day after a workout, how the body took it. The plan's pace
/// follows the answer.
struct RecoveryCard: View {
    let onAnswer: (RecoveryAnswer) -> Void

    let theme = Theme.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardTitle(titleKey: "recovery.title", icon: "heart.text.square.fill")
            Text(t("recovery.body"))
                .font(.subheadline)
                .foregroundStyle(theme.textDim)
                .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 8) {
                ForEach(RecoveryAnswer.allCases) { answer in
                    Button {
                        Haptics.selection()
                        onAnswer(answer)
                    } label: {
                        Text(t(answer.titleKey))
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(theme.text)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(theme.panel2)
                            )
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
        }
        .padding(18)
        .panelBackground(highlighted: true)
    }
}

/// What the app did with the answer, with the option to stop for a while when
/// the answer was a bad one.
struct RecoveryFeedbackCard: View {
    let answer: RecoveryAnswer
    let onPause: () -> Void

    let theme = Theme.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: answer == .worse ? "leaf.fill" : "checkmark.circle.fill")
                    .foregroundStyle(theme.ok)
                Text(t(answer.feedbackKey))
                    .font(.subheadline)
                    .foregroundStyle(theme.textDim)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            if answer == .worse {
                OutlineButton(titleKey: "pause.action", icon: "pause.fill", action: onPause)
            }
        }
        .padding(18)
        .panelBackground()
    }
}

/// Offers one step up after several good recoveries. Never automatic.
struct StepUpCard: View {
    let onAnswer: (Bool) -> Void

    let theme = Theme.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CardTitle(titleKey: "stepUp.title", icon: "arrow.up.heart.fill")
            Text(t("stepUp.body"))
                .font(.subheadline)
                .foregroundStyle(theme.textDim)
                .fixedSize(horizontal: false, vertical: true)
            OutlineButton(titleKey: "stepUp.stay", icon: "equal") { onAnswer(false) }
            OutlineButton(titleKey: "stepUp.accept", icon: "arrow.up") { onAnswer(true) }
        }
        .padding(18)
        .panelBackground(highlighted: true)
    }
}

/// Replaces the workout while the plan is on hold.
struct PausedCard: View {
    /// Fixed plans come back exactly as they were.
    let easesBack: Bool
    let onResume: () -> Void

    let theme = Theme.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardTitle(titleKey: "pause.title", icon: "pause.circle.fill")
            Text(t(easesBack ? "pause.body" : "pause.bodyFixed"))
                .font(.subheadline)
                .foregroundStyle(theme.textDim)
                .fixedSize(horizontal: false, vertical: true)
            OutlineButton(titleKey: "pause.resume", icon: "play.fill", action: onResume)
        }
        .padding(18)
        .panelBackground()
    }
}

private struct CardTitle: View {
    let titleKey: String
    let icon: String

    let theme = Theme.shared

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(theme.accent)
                .symbolRenderingMode(.hierarchical)
            Text(t(titleKey))
                .font(.headline)
                .foregroundStyle(theme.text)
            Spacer(minLength: 0)
        }
    }
}
