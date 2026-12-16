import Foundation

extension Translations {
    /// Recovery questions, pausing, new cycles, trends and the report.
    static let pacing: [String: [Lang: String]] = [
        // MARK: Recovery
        "recovery.title": [.pt: "Como ficaste depois do último treino?", .en: "How were you after your last workout?"],
        "recovery.body": [
            .pt: "Pensa nas horas e no dia a seguir. A resposta ajusta o ritmo do plano e só tu a vês.",
            .en: "Think of the hours and the day after. Your answer adjusts the plan's pace and only you can see it."
        ],
        "recovery.good": [.pt: "Bem, como de costume", .en: "Fine, same as usual"],
        "recovery.tired": [.pt: "Com mais cansaço, mas já passou", .en: "More tired, but it passed"],
        "recovery.worse": [.pt: "Pior, e ainda sinto", .en: "Worse, and I still feel it"],
        "recovery.feedback.good": [.pt: "Que bom. O plano continua ao teu ritmo.", .en: "Good to hear. The plan carries on at your pace."],
        "recovery.feedback.tired": [
            .pt: "Obrigado por dizeres. O ritmo não sobe por agora. Se hoje custar, liga o Dia difícil.",
            .en: "Thanks for telling us. The pace will not go up for now. If today is hard, turn on Low-energy day."
        ],
        "recovery.feedback.worse": [
            .pt: "Os próximos treinos ficam no ritmo mais calmo que for possível. Descansa hoje e, se não melhorar, fala com o teu médico.",
            .en: "Your next workouts will be kept as gentle as possible. Rest today and, if it does not improve, talk to your doctor."
        ],

        // MARK: Stepping up
        "stepUp.title": [.pt: "Queres subir um pouco o ritmo?", .en: "Would you like to pick up the pace a little?"],
        "stepUp.body": [
            .pt: "Recuperaste bem dos últimos treinos. Podes fazer um pouco mais de tempo em cada exercício, ou ficar como estás. As duas escolhas são boas.",
            .en: "You recovered well from your last workouts. You can spend a little more time on each exercise, or stay as you are. Both are good choices."
        ],
        "stepUp.accept": [.pt: "Subir um pouco", .en: "Go up a little"],
        "stepUp.stay": [.pt: "Ficar como estou", .en: "Stay as I am"],
        "pace.heldBack": [
            .pt: "O plano está num ritmo mais calmo, ajustado a ti.",
            .en: "The plan is at a calmer pace, adjusted to you."
        ],

        // MARK: Pausing
        "pause.action": [.pt: "Pausar o plano", .en: "Put the plan on hold"],
        "pause.title": [.pt: "Plano em pausa", .en: "Plan on hold"],
        "pause.body": [
            .pt: "Sem treinos nem lembretes até quereres. Descansar também é cuidar de ti. Quando voltares, continuas no mesmo dia e num ritmo mais calmo.",
            .en: "No workouts or reminders until you want them. Resting is taking care of yourself too. When you come back, you carry on from the same day at a calmer pace."
        ],
        "pause.bodyFixed": [
            .pt: "Sem treinos nem lembretes até quereres. Descansar também é cuidar de ti. Quando voltares, continuas no mesmo dia.",
            .en: "No workouts or reminders until you want them. Resting is taking care of yourself too. When you come back, you carry on from the same day."
        ],
        "pause.resume": [.pt: "Retomar o plano", .en: "Take the plan up again"],

        // MARK: New cycle
        "cycle.start": [.pt: "Começar um novo ciclo", .en: "Start a new cycle"],
        "cycle.body": [
            .pt: "Quando quiseres, começa outra volta de 28 sessões. O histórico e as conquistas ficam guardados.",
            .en: "Whenever you like, start another round of 28 sessions. Your history and achievements are kept."
        ],
        "cycle.n": [.pt: "Ciclo %d", .en: "Cycle %d"],

        // MARK: Ending early
        "session.exitBodySave": [
            .pt: "O que fizeste hoje conta. Se guardares, o dia fica feito.",
            .en: "What you did today counts. If you save it, the day is done."
        ],
        "session.saveEarly": [.pt: "Guardar e terminar", .en: "Save and finish"],
        "session.discard": [.pt: "Sair sem guardar", .en: "Leave without saving"],

        // MARK: Training days
        "training.days": [.pt: "Dias de treino", .en: "Training days"],
        "training.hint": [
            .pt: "O plano foi pensado para quatro dias por semana. Escolhe os que te dão mais jeito e deixa dias de descanso.",
            .en: "The plan is designed for four days a week. Pick the ones that suit you and leave some rest days."
        ],

        // MARK: Trends and report
        "trends.title": [.pt: "Como te tens sentido", .en: "How you have been feeling"],
        "trends.energy": [.pt: "Energia no fim do treino", .en: "Energy after the workout"],
        "trends.discomfort": [.pt: "Desconforto no fim do treino", .en: "Discomfort after the workout"],
        "trends.latest": [.pt: "Último: %d em %d", .en: "Latest: %d of %d"],
        "trends.date": [.pt: "Data", .en: "Date"],
        "report.share": [.pt: "Partilhar relatório em PDF", .en: "Share a PDF report"],
        "report.note": [
            .pt: "Para levares ao médico ou fisioterapeuta. Inclui as tuas notas, mas não o questionário de saúde.",
            .en: "To take to your doctor or physiotherapist. It includes your notes, but not the health questionnaire."
        ],
        "report.title": [.pt: "Relatório de treinos iAdaptOps", .en: "iAdaptOps workout report"],
        "report.totals": [.pt: "Treinos: %d · Minutos: %d", .en: "Workouts: %d · Minutes: %d"],
        "report.lowEnergy": [.pt: "Em dias difíceis: %d", .en: "On low-energy days: %d"],
        "report.energy": [.pt: "Energia média no fim do treino: %.1f em 5", .en: "Average energy after the workout: %.1f of 5"],
        "report.discomfort": [.pt: "Desconforto médio no fim do treino: %.1f em 10", .en: "Average discomfort after the workout: %.1f of 10"],
        "report.footer": [
            .pt: "Valores indicados pela própria pessoa. O iAdaptOps é um guia de exercício geral e não é um dispositivo médico.",
            .en: "Values reported by the person. iAdaptOps is a general fitness guide and not a medical device."
        ]
    ]
}
