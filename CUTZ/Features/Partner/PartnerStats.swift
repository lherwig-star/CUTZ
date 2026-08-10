import Foundation

/// Die Zahlen zu einem Zeitraum: Termine, Umsatz, Kunden, gefragteste
/// Leistungen.
///
/// ── Warum das rechnet und nicht anzeigt ───────────────────
///
/// Zusammenzählen ist die Sorte Arbeit, bei der man Fehler erst
/// bemerkt, wenn die Zahl schon falsch dasteht: Zählt eine abgesagte
/// Buchung mit? Ein Termin genau um Mitternacht? Deshalb steht hier
/// nur die Rechnung, geprüft in `PartnerStatsTests`. Wie es aussieht,
/// steht in `PartnerStatsScreen`.
///
/// ── Warum der Umsatz geschätzt ist ────────────────────────
///
/// In der Buchung steht kein Preis, nur die Leistung. Den Preis holen
/// wir uns aus der aktuellen Leistungsliste des Ladens. Ändert der
/// Friseur später einen Preis, ändert sich damit auch der Umsatz von
/// letzter Woche — ein echtes Kassenbuch wäre das nicht. Für "läuft es
/// gerade gut?" reicht es, und der Bildschirm sagt es auch dazu.
///
/// Sauber wird das erst, wenn `Booking` den bezahlten Preis selbst
/// mitspeichert. Das gehört in Phase 2 zum Datenbankschema.
struct PartnerStats {

    /// Wie oft eine Leistung gebucht wurde.
    struct ServiceCount: Identifiable, Hashable {
        let name: String
        let count: Int

        /// Der Name ist innerhalb einer Auswertung eindeutig — es wird
        /// ja genau nach ihm gruppiert.
        var id: String { name }
    }

    let bookingCount: Int
    let cancelledCount: Int

    /// Wie viele verschiedene Menschen da waren. Namenlose
    /// Laufkundschaft zählt nicht mit — sonst wäre jeder leere Name
    /// derselbe Kunde.
    let customerCount: Int

    let revenueCents: Int
    let bookedMinutes: Int

    /// Absteigend sortiert, die gefragteste zuerst.
    let services: [ServiceCount]

    /// Nichts los im Zeitraum — dann zeigt der Bildschirm lieber einen
    /// Satz als sechs Nullen.
    var isEmpty: Bool {
        bookingCount == 0 && cancelledCount == 0
    }

    /// Wertet einen Zeitraum aus.
    ///
    /// - Parameters:
    ///   - from: Beginn, wird mitgezählt.
    ///   - to: Ende, wird NICHT mehr mitgezählt. So kann man zwei
    ///     Zeiträume aneinanderlegen, ohne dass ein Termin genau auf
    ///     der Grenze doppelt zählt.
    static func from(
        bookings: [Booking],
        services: [BarberService],
        from start: Date,
        to end: Date
    ) -> PartnerStats {

        let inRange = bookings.filter { $0.startsAt >= start && $0.startsAt < end }

        let active = inRange.filter { !$0.isCancelled }
        let cancelled = inRange.filter { $0.isCancelled }

        // Preisliste einmal als Nachschlagewerk aufbauen. Für jede
        // Buchung die ganze Liste zu durchsuchen wäre bei zwanzig
        // Leistungen zwar egal — aber so liest es sich auch besser.
        var priceByService: [UUID: Int] = [:]
        for service in services {
            priceByService[service.id] = service.priceCents
        }

        var revenue = 0
        var minutes = 0
        var countByName: [String: Int] = [:]
        var names = Set<String>()

        for booking in active {
            revenue += priceByService[booking.serviceID] ?? 0
            minutes += booking.durationMinutes
            countByName[booking.serviceName, default: 0] += 1

            let name = booking.customerName.trimmingCharacters(in: .whitespaces)
            if !name.isEmpty {
                names.insert(name)
            }
        }

        // Bei Gleichstand nach Namen — sonst springen zwei gleich
        // häufige Leistungen bei jedem Neuzeichnen die Plätze.
        let ranked = countByName
            .map { ServiceCount(name: $0.key, count: $0.value) }
            .sorted { left, right in
                left.count == right.count ? left.name < right.name : left.count > right.count
            }

        return PartnerStats(
            bookingCount: active.count,
            cancelledCount: cancelled.count,
            customerCount: names.count,
            revenueCents: revenue,
            bookedMinutes: minutes,
            services: ranked
        )
    }

    // MARK: - Anzeigetexte

    /// "1.240 €" — ohne Cent, weil hier Größenordnungen interessieren
    /// und keine Kassenabrechnung.
    var revenueFormatted: String {
        let euros = Double(revenueCents) / 100
        return euros.formatted(
            .currency(code: "EUR").precision(.fractionLength(0)).locale(AppText.locale)
        )
    }

    /// "12 Std 30 Min"
    var bookedText: String {
        PartnerDaySummary.durationText(minutes: bookedMinutes)
    }
}

/// Über welchen Zeitraum ausgewertet wird.
///
/// Bewusst nur zwei Möglichkeiten und beide rückwärts ab heute. Ein
/// freier Zeitraum mit zwei Datumsfeldern wäre mehr Bedienung als
/// Erkenntnis — die Frage lautet "wie lief die Woche", nicht "wie lief
/// der 3. bis 11. Mai".
enum StatsPeriod: String, CaseIterable, Identifiable {
    case week
    case month

    var id: String { rawValue }

    var days: Int {
        switch self {
        case .week:  return 7
        case .month: return 30
        }
    }

    var label: String {
        switch self {
        case .week:  return AppText.string("Letzte 7 Tage")
        case .month: return AppText.string("Letzte 30 Tage")
        }
    }

    /// Ab wann gezählt wird — der Beginn des Tages vor `days` Tagen.
    ///
    /// Ab Tagesbeginn und nicht ab "genau jetzt minus sieben mal 24
    /// Stunden": Sonst fiele der Termin von heute vor einer Woche um
    /// 9:00 heraus, wenn man mittags nachsieht.
    func start(now: Date = .now, calendar: Calendar = .current) -> Date {
        let midnight = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: -(days - 1), to: midnight) ?? midnight
    }
}
