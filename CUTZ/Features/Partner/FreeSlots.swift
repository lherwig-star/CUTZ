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

    /// Abstand zwischen zwei angebotenen Startzeiten.
    static var stepMinutes: Int { SlotCalculator.stepMinutes }

    /// Die Startzeiten innerhalb einer freien Lücke.
    ///
    /// - Parameters:
    ///   - entry: Die Lücke. Andere Einträge ergeben eine leere Liste —
    ///     in einen laufenden Termin lässt sich nichts eintragen.
    ///   - minimumMinutes: Wie viel Zeit ab dem Platz mindestens übrig
    ///     sein muss. Sinnvollerweise die kürzeste Leistung des Ladens:
    ///     Ein Platz, in den nicht einmal die kürzeste hineinpasst,
    ///     ist keiner.
    ///   - now: Alles, was schon vorbei wäre, fällt weg.
    static func starts(
        in entry: DayEntry,
        minimumMinutes: Int,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [Date] {

        guard case .free = entry.kind, minimumMinutes > 0 else { return [] }

        let step = TimeInterval(stepMinutes * 60)
        let needed = TimeInterval(minimumMinutes * 60)

        var result: [Date] = []
        var candidate = alignedStart(of: entry.startsAt, calendar: calendar)

        // Höchstens ein Tag voller Plätze — eine Schleife ohne
        // Obergrenze ist eine Schleife, die irgendwann nicht endet.
        while candidate.addingTimeInterval(needed) <= entry.endsAt,
              result.count < 96 {

            // Ein Platz, der abgelaufen wäre, bevor die kürzeste
            // Leistung fertig ist, nützt niemandem mehr. Der gerade
            // laufende bleibt dagegen stehen — jemand, der jetzt im
            // Laden steht, bekommt genau den.
            if candidate.addingTimeInterval(needed) > now {
                result.append(candidate)
            }

            candidate = candidate.addingTimeInterval(step)
        }

        return result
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
