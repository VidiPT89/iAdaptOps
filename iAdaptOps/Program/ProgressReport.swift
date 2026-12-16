import UIKit

/// A PDF of the workout log to take to a doctor or physiotherapist. It holds
/// only what the history shows: the questionnaire's conditions stay out.
@MainActor
enum ProgressReport {
    private nonisolated static let page = CGRect(x: 0, y: 0, width: 595, height: 842) // A4
    private nonisolated static let margin: CGFloat = 48

    /// Writes the report to a temporary file named after today.
    static func write(sessions: [CompletedSession], name: String?) -> URL? {
        let stamp = Date().formatted(.iso8601.year().month().day())
        let url = URL.temporaryDirectory.appending(path: "iAdaptOps-\(stamp).pdf")
        do {
            try data(sessions: sessions, name: name).write(to: url, options: [.atomic, .completeFileProtection])
            return url
        } catch {
            return nil
        }
    }

    static func data(sessions: [CompletedSession], name: String?) -> Data {
        let ordered = sessions.sorted { $0.date < $1.date }
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextTitle as String: t("report.title")]
        return UIGraphicsPDFRenderer(bounds: page, format: format).pdfData { context in
            var y = margin
            context.beginPage()

            func draw(_ text: String, _ font: UIFont, _ color: UIColor = .black, gap: CGFloat = 4) {
                let string = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color])
                let width = page.width - margin * 2
                let height = ceil(string.boundingRect(
                    with: CGSize(width: width, height: .greatestFiniteMagnitude),
                    options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil
                ).height)
                if y + height > page.height - margin {
                    context.beginPage()
                    y = margin
                }
                string.draw(with: CGRect(x: margin, y: y, width: width, height: height),
                            options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
                y += height + gap
            }

            draw(t("report.title"), .boldSystemFont(ofSize: 22))
            if let name, !name.isEmpty { draw(name, .systemFont(ofSize: 13)) }
            if let first = ordered.first, let last = ordered.last {
                draw("\(day(first.date)) – \(day(last.date))", .systemFont(ofSize: 13), .darkGray, gap: 14)
            }
            for line in summary(ordered) { draw(line, .systemFont(ofSize: 12)) }
            y += 12

            draw(t("history.title"), .boldSystemFont(ofSize: 15), gap: 8)
            for session in ordered {
                draw(line(for: session), .systemFont(ofSize: 11), gap: session.note == nil ? 7 : 2)
                if let note = session.note {
                    draw("\(t("checkin.note")): \(note)", .italicSystemFont(ofSize: 11), .darkGray, gap: 7)
                }
            }
            y += 10
            draw(t("report.footer"), .systemFont(ofSize: 9), .darkGray)
        }
    }

    static func summary(_ sessions: [CompletedSession]) -> [String] {
        let minutes = Int((Double(sessions.reduce(0) { $0 + $1.durationSeconds }) / 60).rounded())
        var lines = [t("report.totals", sessions.count, minutes)]
        let hard = sessions.filter(\.lowEnergy).count
        if hard > 0 { lines.append(t("report.lowEnergy", hard)) }
        if let energy = average(sessions.compactMap(\.energy)) { lines.append(t("report.energy", energy)) }
        if let discomfort = average(sessions.compactMap(\.discomfort)) { lines.append(t("report.discomfort", discomfort)) }
        return lines
    }

    private static func average(_ values: [Int]) -> Double? {
        values.isEmpty ? nil : Double(values.reduce(0, +)) / Double(values.count)
    }

    private static func line(for session: CompletedSession) -> String {
        var parts = [day(session.date), t("day.n", session.dayIndex), "\(session.minutes) min"]
        if session.lowEnergy { parts.append(t("lowEnergy.title")) }
        if let energy = session.energy { parts.append(t("history.energyLabel", energy)) }
        if let discomfort = session.discomfort { parts.append(t("history.discomfortLabel", discomfort)) }
        return parts.joined(separator: " · ")
    }

    private static func day(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.abbreviated).year().locale(LocalizationManager.shared.current.locale))
    }
}
