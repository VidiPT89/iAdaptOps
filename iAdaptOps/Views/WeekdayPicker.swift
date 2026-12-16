import SwiftUI

/// The seven weekdays as toggles, Monday first. At least one stays selected.
struct WeekdayPicker: View {
    @Binding var selection: Set<Int>

    let theme = Theme.shared

    var body: some View {
        HStack(spacing: 5) {
            ForEach(ReminderManager.weekOrder, id: \.self) { weekday in
                let isOn = selection.contains(weekday)
                Button {
                    guard !(isOn && selection.count == 1) else { return }
                    Haptics.selection()
                    withAnimation(theme.snappyAnimation) {
                        if isOn { selection.remove(weekday) } else { selection.insert(weekday) }
                    }
                } label: {
                    Text(t(ReminderManager.weekdayKey(weekday)))
                        .font(.caption.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .foregroundStyle(isOn ? theme.onAccent : theme.textDim)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background {
                            if isOn {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(theme.accentGradient)
                            } else {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(theme.panel2)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? [.isSelected] : [])
            }
        }
    }
}
