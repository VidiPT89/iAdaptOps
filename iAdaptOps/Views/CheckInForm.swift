import SwiftUI

/// How the person felt in a workout, as it is being filled in.
struct CheckIn: Equatable {
    var energy: Int?
    var discomfort: Int?
    var note = ""

    /// Matches the limit enforced by the database rules.
    static let noteLimit = 500

    /// Nil when nothing was written.
    var trimmedNote: String? {
        let trimmed = String(note.trimmingCharacters(in: .whitespacesAndNewlines).prefix(Self.noteLimit))
        return trimmed.isEmpty ? nil : trimmed
    }
}

/// Energy, discomfort and a note, all optional. Shown when a workout ends and
/// when correcting it later from the history.
struct CheckInForm: View {
    @Binding var checkIn: CheckIn

    let theme = Theme.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 3) {
                Text(t("checkin.title"))
                    .font(.headline)
                    .foregroundStyle(theme.text)
                Text(t("checkin.optional"))
                    .font(.caption)
                    .foregroundStyle(theme.textFaint)
            }

            scale(titleKey: "checkin.energy", range: 1...5, selection: $checkIn.energy)
            scale(titleKey: "checkin.discomfort", range: 0...10, selection: $checkIn.discomfort)

            VStack(alignment: .leading, spacing: 7) {
                Text(t("checkin.note"))
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.textDim)
                TextField(t("checkin.notePlaceholder"), text: $checkIn.note, axis: .vertical)
                    .font(.subheadline)
                    .lineLimit(1...3)
                    .onChange(of: checkIn.note) { _, value in
                        if value.count > CheckIn.noteLimit { checkIn.note = String(value.prefix(CheckIn.noteLimit)) }
                    }
                    .padding(11)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(theme.panel2)
                    )
            }
        }
        .padding(18)
        .panelBackground()
    }

    private func scale(titleKey: String, range: ClosedRange<Int>, selection: Binding<Int?>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(t(titleKey))
                .font(.caption.weight(.semibold))
                .foregroundStyle(theme.textDim)

            HStack(spacing: 5) {
                ForEach(Array(range), id: \.self) { value in
                    let isSelected = selection.wrappedValue == value
                    Button {
                        Haptics.selection()
                        withAnimation(theme.snappyAnimation) {
                            selection.wrappedValue = isSelected ? nil : value
                        }
                    } label: {
                        Text("\(value)")
                            .font(.caption.weight(.semibold).monospacedDigit())
                            .foregroundStyle(isSelected ? theme.onAccent : theme.textDim)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background {
                                if isSelected {
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .fill(theme.accentGradient)
                                } else {
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .fill(theme.panel2)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    // A bare number says nothing without the question.
                    .accessibilityLabel("\(t(titleKey)) \(value)")
                    .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                }
            }
        }
    }
}

/// The check-in of a workout already in the history.
struct CheckInSheet: View {
    let session: CompletedSession
    let viewModel: ProgramViewModel

    @Environment(\.dismiss) private var dismiss
    @State private var checkIn: CheckIn

    let theme = Theme.shared

    init(session: CompletedSession, viewModel: ProgramViewModel) {
        self.session = session
        self.viewModel = viewModel
        _checkIn = State(initialValue: CheckIn(
            energy: session.energy, discomfort: session.discomfort, note: session.note ?? ""
        ))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    CheckInForm(checkIn: $checkIn)
                    GradientButton(titleKey: "action.save", icon: "checkmark") {
                        Haptics.success()
                        viewModel.updateCheckIn(
                            session.uuid, energy: checkIn.energy,
                            discomfort: checkIn.discomfort, note: checkIn.trimmedNote
                        )
                        dismiss()
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(theme.background.ignoresSafeArea())
            .navigationTitle(t("day.n", session.dayIndex))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(t("action.cancel")) { dismiss() }
                        .tint(theme.accent)
                }
            }
        }
    }
}
