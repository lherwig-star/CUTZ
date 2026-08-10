import XCTest
@testable import CUTZ

/// Tests für die Zahlen im Statistik-Tab.
///
/// Hier gilt dasselbe wie beim Tagesplan: Eine falsche Zahl fällt nicht
/// auf. Sie sieht genauso plausibel aus wie die richtige.
final class PartnerStatsTests: XCTestCase {

    private let calendar = Calendar.current

    /// Referenzzeitpunkt. Fest, damit die Tests nicht davon abhängen,
    /// wann sie laufen.
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private let haircut = BarberService(
        id: UUID(), name: "Herrenhaarschnitt", durationMinutes: 30, priceCents: 2600
    )
    private let beard = BarberService(
        id: UUID(), name: "Bart trimmen", durationMinutes: 20, priceCents: 1600
    )

    private var services: [BarberService] { [haircut, beard] }

    /// Ein Termin, der `daysAgo` Tage zurückliegt.
    ///
    /// Die zusätzliche Stunde Abstand ist Absicht: Der Zeitraum endet
    /// bei "jetzt" und zählt diesen Zeitpunkt selbst nicht mehr mit.
    /// Ein Termin exakt auf der Sekunde fiele sonst heraus — im echten
    /// Leben gibt es diesen Fall nicht, im Test schon.
    private func booking(
        _ service: BarberService,
        daysAgo: Int,
        customer: String = "Max",
        status: BookingStatus = .confirmed
    ) -> Booking {
        Booking(
            id: UUID(), shopID: UUID(), shopName: "Laden", shopAddress: "",
            serviceID: service.id, serviceName: service.name,
            customerName: customer,
            startsAt: now.addingTimeInterval(TimeInterval(-daysAgo * 24 * 3600 - 3600)),
            durationMinutes: service.durationMinutes,
            status: status
        )
    }

    /// Wertet die letzten sieben Tage aus.
    private func stats(_ bookings: [Booking]) -> PartnerStats {
        PartnerStats.from(
            bookings: bookings,
            services: services,
            from: StatsPeriod.week.start(now: now, calendar: calendar),
            to: now
        )
    }

    // MARK: - Zählen

    func testCountsBookingsInThePeriod() {
        let result = stats([
            booking(haircut, daysAgo: 1),
            booking(beard, daysAgo: 2)
        ])

        XCTAssertEqual(result.bookingCount, 2)
    }

    func testCancelledBookingsAreCountedSeparately() {
        // Eine Absage ist kein Umsatz und kein Termin — aber sie ist
        // eine Information. Deshalb steht sie daneben und nicht mittendrin.
        let result = stats([
            booking(haircut, daysAgo: 1),
            booking(haircut, daysAgo: 2, status: .cancelled)
        ])

        XCTAssertEqual(result.bookingCount, 1)
        XCTAssertEqual(result.cancelledCount, 1)
        XCTAssertEqual(result.revenueCents, 2600)
    }

    func testOlderBookingsAreOutsideThePeriod() {
        let result = stats([
            booking(haircut, daysAgo: 1),
            booking(haircut, daysAgo: 40)
        ])

        XCTAssertEqual(result.bookingCount, 1)
    }

    func testTodayIsIncluded() {
        // Ein Termin von heute Morgen zählt zur laufenden Woche.
        let result = stats([booking(haircut, daysAgo: 0)])

        XCTAssertEqual(result.bookingCount, 1)
    }

    // MARK: - Umsatz und Zeit

    func testRevenueUsesTheCurrentPriceList() {
        let result = stats([
            booking(haircut, daysAgo: 1),
            booking(beard, daysAgo: 1)
        ])

        XCTAssertEqual(result.revenueCents, 2600 + 1600)
        XCTAssertEqual(result.bookedMinutes, 50)
    }

    func testUnknownServiceCostsNothing() {
        // Wurde eine Leistung inzwischen gelöscht, kennen wir ihren
        // Preis nicht mehr. Lieber nichts dazuzählen als raten.
        let deleted = BarberService(
            id: UUID(), name: "Rasur", durationMinutes: 30, priceCents: 2000
        )
        let result = stats([booking(deleted, daysAgo: 1)])

        XCTAssertEqual(result.bookingCount, 1)
        XCTAssertEqual(result.revenueCents, 0)
    }

    // MARK: - Kunden

    func testTheSamePersonCountsOnce() {
        let result = stats([
            booking(haircut, daysAgo: 1, customer: "Max"),
            booking(beard, daysAgo: 2, customer: "Max"),
            booking(haircut, daysAgo: 3, customer: "Erol")
        ])

        XCTAssertEqual(result.customerCount, 2)
    }

    func testNamelessWalkInsAreNotCounted() {
        // Ohne Namen wären alle Laufkunden derselbe Mensch.
        let result = stats([
            booking(haircut, daysAgo: 1, customer: ""),
            booking(beard, daysAgo: 2, customer: "  ")
        ])

        XCTAssertEqual(result.bookingCount, 2)
        XCTAssertEqual(result.customerCount, 0)
    }

    // MARK: - Gefragteste Leistungen

    func testServicesAreRankedByCount() {
        let result = stats([
            booking(beard, daysAgo: 1),
            booking(haircut, daysAgo: 1),
            booking(haircut, daysAgo: 2)
        ])

        XCTAssertEqual(result.services.first?.name, "Herrenhaarschnitt")
        XCTAssertEqual(result.services.first?.count, 2)
        XCTAssertEqual(result.services.last?.name, "Bart trimmen")
    }

    func testEqualCountsKeepAStableOrder() {
        // Ohne feste Reihenfolge tauschten zwei gleich häufige
        // Leistungen bei jedem Neuzeichnen die Plätze.
        let result = stats([
            booking(haircut, daysAgo: 1),
            booking(beard, daysAgo: 1)
        ])

        XCTAssertEqual(result.services.map(\.name), ["Bart trimmen", "Herrenhaarschnitt"])
    }

    // MARK: - Leerer Zeitraum

    func testEmptyPeriodIsMarkedAsEmpty() {
        XCTAssertTrue(stats([]).isEmpty)
    }

    func testAPeriodWithOnlyCancellationsIsNotEmpty() {
        // Fünf Absagen sind keine leere Woche, sondern ein Problem.
        let result = stats([booking(haircut, daysAgo: 1, status: .cancelled)])

        XCTAssertFalse(result.isEmpty)
    }

    // MARK: - Zeitraum

    func testTheWeekStartsSevenDaysBack() {
        let start = StatsPeriod.week.start(now: now, calendar: calendar)
        let days = calendar.dateComponents(
            [.day], from: start, to: calendar.startOfDay(for: now)
        ).day

        XCTAssertEqual(days, 6, "Sieben Tage einschließlich heute.")
    }

    func testTheMonthIsThirtyDays() {
        XCTAssertEqual(StatsPeriod.month.days, 30)
    }
}
