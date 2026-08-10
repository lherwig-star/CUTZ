import Foundation

/// Wie voll ein Tag ist, in drei Zahlen: Termine, gebuchte Zeit, freie
/// Zeit.
///
/// ── Warum das die vier Kacheln ersetzt ────────────────────
///
/// Oben in der Übersicht standen "Statistiken", "Bewertungen",
/// "Services" und "Einstellungen". Drei davon führten ins Leere — es
/// gibt die Bildschirme noch nicht —, und der vierte, "Services", steht
/// ohnehin im Profil. Vier Knöpfe an der auffälligsten Stelle des
/// Bildschirms, von denen einer tut, was er verspricht.
///
/// An dieser Stelle steht jetzt die Antwort auf die Frage, wegen der
/// man den Bildschirm überhaupt aufmacht: Wie sieht mein Tag aus?
///
/// ── Warum ein eigener Typ ───────────────────────────────────
///
/// Weil Zusammenzählen Rechnung ist. In der View ließe sich nicht
/// prüfen, dass eine abgesagte Buchung nicht mitzählt — und genau das
/// merkt man sonst erst, wenn die Zahl im Laden falsch dasteht.
struct PartnerDaySummary {

    /// Wie viele Termine an diesem Tag anstehen.
    let bookingCount: Int

    /// Wie viele Minuten davon belegt sind. Pausen zählen mit: Die Zeit
    /// ist weg, egal wofür.
    let bookedMinutes: Int

    /// Was übrig bleibt — die Summe der freien Lücken.
    let freeMinutes: Int

    /// Zählt einen fertigen Tagesplan zusammen.
    ///
    /// Nimmt bewusst die `DayEntry`-Liste entgegen und nicht die
    /// Buchungen: Die Lücken stehen dort schon drin, und abgesagte
    /// Termine hat `DaySchedule` bereits aussortiert. Zweimal
    /// dieselbe Regel zu schreiben heißt, sie zweimal falsch zu
    /// schreiben.
    static func from(entries: [DayEntry]) -> PartnerDaySummary {
        var bookings = 0
        var booked = 0
        var free = 0

        for entry in entries {
            switch entry.kind {
            case .booking:
                bookings += 1
                booked += entry.durationMinutes
            case .blocked:
                booked += entry.durationMinutes
            case .free:
                free += entry.durationMinutes
            }
        }

        return PartnerDaySummary(
            bookingCount: bookings,
            bookedMinutes: booked,
            freeMinutes: free
        )
    }

    var bookedText: String { Self.durationText(minutes: bookedMinutes) }
    var freeText: String { Self.durationText(minutes: freeMinutes) }

    /// "20 Min", "3 Std", "2 Std 20 Min".
    ///
    /// Von Hand und nicht über einen `DateComponentsFormatter`: Der
    /// richtet sich nach der Region des Geräts, nicht nach dem
    /// Sprachschalter im Profil. Dieselbe Überlegung wie in
    /// `AvailabilityText`.
    static func durationText(minutes: Int) -> String {
        let hours = minutes / 60
        let rest = minutes % 60

        if hours == 0 {
            return AppText.format("duration.short.minutes", rest)
        }
        if rest == 0 {
            return AppText.format("duration.short.hours", hours)
        }
        return AppText.format("duration.short.hoursMinutes", hours, rest)
    }
}
