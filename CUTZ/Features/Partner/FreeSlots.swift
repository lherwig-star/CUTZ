import Foundation

/// Zerlegt eine freie Lücke in einzelne, antippbare Startzeiten.
///
/// ── Warum nicht einfach "09:20 – 10:30 frei" ──────────────
///
/// Weil man damit nichts anfangen kann. Der Friseur sieht eine Lücke
/// und muss sich selbst ausdenken, wann darin ein Termin anfangen
/// könnte. Steht dagegen 09:30 · 09:45 · 10:00 da, tippt er auf die
/// Uhrzeit und trägt ein — dieselbe Bedienung, die der Kunde beim
/// Buchen hat.
///
/// ── Warum dasselbe Raster wie beim Kunden ─────────────────
///
/// `SlotCalculator.stepMinutes` ist das Raster, in dem CUTZ Kunden
/// Termine anbietet: 09:00, 09:15, 09:30 … Böte die Friseurseite
/// andere Zeiten an, entstünden Termine, die nicht ins Kundenraster
/// passen — und danach Lücken, in die nichts mehr hineingeht.
///
/// Eigener Typ statt Code in der View, weil Uhrzeiten und Tagesränder
/// die übliche Fehlerquelle sind (`FreeSlotsTests`).
enum FreeSlots {

    /// Was in einer Lücke möglich ist.
    ///
    /// ── Warum drei Fälle und nicht nur eine Liste ─────────
    ///
    /// Eine leere Liste kann zwei völlig verschiedene Dinge heißen, und
    /// die erste Fassung hat sie verwechselt: Sie schrieb bei jeder
    /// leeren Lücke "Zu kurz für einen Termin" — auch abends um elf,
    /// wenn der ganze Tag längst vorbei war. Dann stand vor einer
    /// siebzig Minuten langen Lücke "zu kurz", und das ist schlicht
    /// gelogen.
    ///
    /// Für den Friseur ist der Unterschied entscheidend: "zu kurz"
    /// heißt, er könnte die Öffnungszeit oder die Leistungsdauer
    /// ändern. "Vorbei" heißt, er soll auf morgen tippen.
    enum Availability: Equatable {

        /// Diese Startzeiten sind frei. Nie leer.
        case slots([Date])

        /// Die Lücke liegt komplett in der Vergangenheit.
        case over

        /// Es ist noch Zeit, aber weniger als die kürzeste Leistung
        /// dauert.
        case tooShort
    }

    /// Abstand zwischen zwei angebotenen Startzeiten.
    static var stepMinutes: Int { SlotCalculator.stepMinutes }

    /// Was in einer freien Lücke geht.
    ///
    /// - Parameters:
    ///   - start: Beginn der Lücke.
    ///   - end: Ende der Lücke.
    ///   - minimumMinutes: Wie viel Zeit ab dem Platz mindestens übrig
    ///     sein muss. Sinnvollerweise die kürzeste Leistung des Ladens:
    ///     Ein Platz, in den nicht einmal die kürzeste hineinpasst,
    ///     ist keiner.
    ///   - now: Alles, was schon vorbei wäre, fällt weg.
    static func availability(
        from start: Date,
        to end: Date,
        minimumMinutes: Int,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> Availability {

        // Zuerst der einfache Fall: Der Zug ist abgefahren.
        guard end > now else { return .over }
        guard minimumMinutes > 0 else { return .tooShort }

        let step = TimeInterval(stepMinutes * 60)
        let needed = TimeInterval(minimumMinutes * 60)

        var result: [Date] = []
        var candidate = alignedStart(of: start, calendar: calendar)

        // Höchstens ein Tag voller Plätze — eine Schleife ohne
        // Obergrenze ist eine Schleife, die irgendwann nicht endet.
        while candidate.addingTimeInterval(needed) <= end, result.count < 96 {

            // Ein Platz, der abgelaufen wäre, bevor die kürzeste
            // Leistung fertig ist, nützt niemandem mehr. Der gerade
            // laufende bleibt dagegen stehen — jemand, der jetzt im
            // Laden steht, bekommt genau den.
            if candidate.addingTimeInterval(needed) > now {
                result.append(candidate)
            }

            candidate = candidate.addingTimeInterval(step)
        }

        return result.isEmpty ? .tooShort : .slots(result)
    }

    /// Bequemer Zugang für eine Kachel des Tagesplans.
    static func availability(
        in entry: DayEntry,
        minimumMinutes: Int,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> Availability {
        availability(
            from: entry.startsAt,
            to: entry.endsAt,
            minimumMinutes: minimumMinutes,
            now: now,
            calendar: calendar
        )
    }

    /// Die nächste Rasterzeit ab einem Zeitpunkt.
    ///
    /// Endet ein Termin um 09:20, ist der nächste angebotene Platz
    /// 09:30 und nicht 09:20. Krumme Startzeiten summieren sich sonst
    /// über den Tag zu Resten, die zu keinem Kundentermin mehr passen.
    static func alignedStart(of date: Date, calendar: Calendar = .current) -> Date {
        let dayStart = calendar.startOfDay(for: date)
        let minutes = Int(date.timeIntervalSince(dayStart) / 60)

        let rest = minutes % stepMinutes
        guard rest != 0 else { return date }

        return date.addingTimeInterval(TimeInterval((stepMinutes - rest) * 60))
    }
}
