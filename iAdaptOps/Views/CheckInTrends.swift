import Charts
import SwiftUI

/// Energy and discomfort over the latest workouts. Two small charts rather
/// than one, because the scales differ (1 to 5 and 0 to 10) and up is good in
/// one and bad in the other.
struct CheckInTrends: View {
    let sessions: [CompletedSession]

    let theme = Theme.shared

    struct Point: Identifiable, Equatable {
        let id: String
        let date: Date
        let value: Int
    }

    private static let limit = 20

    /// Oldest first; workouts without that answer are left out, not drawn as zero.
    static func points(_ sessions: [CompletedSession], _ value: KeyPath<CompletedSession, Int?>) -> [Point] {
        sessions
            .compactMap { session in
                session[keyPath: value].map { Point(id: session.uuid, date: session.date, value: $0) }
            }
            .sorted { $0.date < $1.date }
            .suffix(limit)
    }

    var body: some View {
        let energy = Self.points(sessions, \.energy)
        let discomfort = Self.points(sessions, \.discomfort)
        // A single answer is not a trend.
        if energy.count > 1 || discomfort.count > 1 {
            VStack(alignment: .leading, spacing: 18) {
                SectionHeader(titleKey: "trends.title", icon: "chart.xyaxis.line")
                if energy.count > 1 {
                    chart("trends.energy", energy, range: 1...5, ticks: [1, 3, 5])
                }
                if discomfort.count > 1 {
                    chart("trends.discomfort", discomfort, range: 0...10, ticks: [0, 5, 10])
                }
            }
            .padding(18)
            .panelBackground()
        }
    }

    private func chart(_ titleKey: String, _ points: [Point], range: ClosedRange<Int>, ticks: [Int]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(t(titleKey))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.text)
                Spacer()
                if let last = points.last {
                    Text(t("trends.latest", last.value, range.upperBound))
                        .font(.caption)
                        .foregroundStyle(theme.textDim)
                }
            }
            Chart(points) { point in
                LineMark(x: .value(t("trends.date"), point.date), y: .value(t(titleKey), point.value))
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                PointMark(x: .value(t("trends.date"), point.date), y: .value(t(titleKey), point.value))
                    .symbolSize(50)
            }
            .foregroundStyle(theme.accent)
            .chartYScale(domain: range.lowerBound...range.upperBound)
            .chartYAxis {
                AxisMarks(position: .leading, values: ticks) { _ in
                    AxisGridLine().foregroundStyle(theme.textFaint.opacity(0.25))
                    AxisValueLabel().foregroundStyle(theme.textDim)
                }
            }
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 3)) { _ in
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated).locale(LocalizationManager.shared.current.locale))
                        .foregroundStyle(theme.textDim)
                }
            }
            .frame(height: 120)
        }
    }
}
