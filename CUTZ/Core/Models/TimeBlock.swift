import Foundation

/// Eine Zeit, in der nicht gearbeitet wird, obwohl der Laden laut
/// Öffnungszeiten offen hätte: Mittagspause, halber Tag zu, Urlaub.
///
/// ── Warum das nicht über die Öffnungszeiten geht ──────────
///
/// `OpeningHour` beschreibt den Regelfall — "montags 9 bis 19". Ein
/// Urlaub ist aber keine Regel, sondern eine Ausnahme an bestimmten
/// Tagen. Beides in einen Topf zu werfen hieße, jede Woche die
/// Öffnungszeiten umzuschreiben und danach wieder zurück.
///
/// ── Warum das wichtiger ist, als es aussieht ──────────────
///
/// Ohne Ausnahmen lügt der Kalender. Der Friseur macht Mittwoch früher
/// zu, die App verkauft trotzdem einen Termin um 17:00, und der Kunde
/// steht vor verschlossener Tür. Genau einmal — danach ist er weg.
struct TimeBlock: Identifiable, Codable, Hashable {

    /// Wie oft sich die Sperre wiederholt.
    ///
    /// ── Warum das kein eigener Typ ist ────────────────────
    ///
    /// Man könnte eine zweite Sorte "wiederkehrende Sperre" anlegen.
    /// Dann gäbe es aber zwei Listen, zwei Editoren und zwei Stellen,
    /// an denen der Tagesplan nachsehen muss. Eine Mittagspause ist
    /// aber dasselbe Ding wie ein einzelner gesperrter Nachmittag —
    /// nur dass sie jeden Tag gilt.
    ///
    /// Deshalb hier nur ein Feld mehr. `startsAt` und `endsAt` sind
    /// dann das ERSTE Vorkommen; die Uhrzeit daraus wiederholt sich.
    /// Welche Sperre an einem bestimmten Tag greift, rechnet
    /// `occurrence(on:)` weiter unten aus.
    enum Repetition: String, Codable, CaseIterable, Identifiable {
        case once
        case daily
        case weekly

        var id: String { rawValue }

        var label: String {
            switch self {
            case .once:   return AppText.string("Einmalig")
            case .daily:  return AppText.string("Jeden Tag")
            case .weekly: return AppText.string("Jede Woche")
            }
        }
    }

    /// Wofür die Zeit blockiert ist.
    enum Reason: String, Codable, CaseIterable, Identifiable {
        case pause
        case vacation
        case other

        var id: String { rawValue }

        var label: String {
            switch self {
            case .pause:    return AppText.string("Pause")
            case .vacation: return AppText.string("Urlaub")
            case .other:    return AppText.string("Geschlossen")
            }
        }
    }

    let id: UUID

    var shopID: UUID

    /// Betrifft die Sperre nur eine Person? `nil` heißt: der ganze
    /// Laden. Eine Mittagspause nimmt meist einer allein, in den Urlaub
    /// fährt auch nicht das ganze Team gleichzeitig.
    var employeeID: UUID? = nil

    var startsAt: Date
    var endsAt: Date

    var reason: Reason = .pause

    /// Wiederholt sich die Sperre? Vorgabe ist einmalig.
    var repetition: Repetition = .once

    /// Freitext, falls der Grund nicht in die drei Fälle passt.
    var note: String = ""

    /// Was in der Tagesleiste steht — der Freitext, wenn es einen gibt,
    /// sonst der Grund.
    var title: String {
        note.isEmpty ? reason.label : note
    }

    /// "Einmalig", "Jeden Tag", "Jeden Montag".
    var repetitionText: String {
        switch repetition {
        case .once:
            return AppText.string("Einmalig")
        case .daily:
            return AppText.string("Jeden Tag")
        case .weekly:
            // Der Wochentag kommt aus `AvailabilityText` und nicht aus
            // `Calendar.weekdaySymbols` — sonst folgte er der Region
            // des Geräts statt dem Sprachschalter im Profil.
            return AppText.format(
                "timeBlock.everyWeekday",
                AvailabilityText.longWeekday(of: startsAt)
            )
        }
    }

    init(
        id: UUID = UUID(),
        shopID: UUID,
        employeeID: UUID? = nil,
        startsAt: Date,
        endsAt: Date,
        reason: Reason = .pause,
        repetition: Repetition = .once,
        note: String = ""
    ) {
        self.id = id
        self.shopID = shopID
        self.employeeID = employeeID
        self.startsAt = startsAt
        self.endsAt = endsAt
        self.reason = reason
        self.repetition = repetition
        self.note = note
    }

    // MARK: - An welchem Tag greift die Sperre?

    /// Von wann bis wann diese Sperre an einem bestimmten Tag gilt —
    /// oder `nil`, wenn sie den Tag nicht betrifft.
    ///
    /// ── Warum das hier steht und nicht im Tagesplan ───────
    ///
    /// Weil es Rechnung ist und die Sorte Rechnung, bei der man sich
    /// vertut: Wochentage, Tagesgrenzen, ein Urlaub über zwei Wochen.
    /// Hier lässt es sich ohne Oberfläche prüfen
    /// (`TimeBlockRepetitionTests`).
    ///
    /// Bei einmaligen Sperren wird auf den Tag zugeschnitten. Ein
    /// Urlaub von Montag bis Freitag liefert also für jeden dieser
    /// Tage die Zeit, die AN DIESEM Tag gesperrt ist. Vorher tauchte
    /// so ein Urlaub nur am ersten Tag auf und der Rest der Woche sah
    /// frei aus.
    func occurrence(
        on day: Date,
        calendar: Calendar = .current
    ) -> (starts: Date, ends: Date)? {

        let dayStart = calendar.startOfDay(for: day)
        guard let nextDayStart = calendar.date(byAdding: .day, value: 1, to: dayStart) else {
            return nil
        }

        switch repetition {
        case .once:
            // Überlappen sich Sperre und Tag überhaupt?
            guard startsAt < nextDayStart, endsAt > dayStart else { return nil }
            return (max(startsAt, dayStart), min(endsAt, nextDayStart))

        case .daily:
            guard dayStart >= calendar.startOfDay(for: startsAt) else { return nil }
            return sameTime(on: dayStart, calendar: calendar)

        case .weekly:
            guard dayStart >= calendar.startOfDay(for: startsAt),
                  calendar.component(.weekday, from: day)
                    == calendar.component(.weekday, from: startsAt)
            else { return nil }
            return sameTime(on: dayStart, calendar: calendar)
        }
    }

    /// Dieselbe Uhrzeit, anderer Tag.
    ///
    /// Über `date(bySettingHour:…)` und nicht durch Addieren von
    /// Sekunden: An den zwei Tagen im Jahr, an denen die Uhr umgestellt
    /// wird, hat ein Tag 23 oder 25 Stunden. Gerechnete Sekunden
    /// verschöben die Pause dann um eine Stunde.
    private func sameTime(
        on dayStart: Date,
        calendar: Calendar
    ) -> (starts: Date, ends: Date)? {

        let time = calendar.dateComponents([.hour, .minute], from: startsAt)

        guard let start = calendar.date(
            bySettingHour: time.hour ?? 0,
            minute: time.minute ?? 0,
            second: 0,
            of: dayStart
        ) else { return nil }

        let length = endsAt.timeIntervalSince(startsAt)
        return (start, start.addingTimeInterval(length))
    }
}
