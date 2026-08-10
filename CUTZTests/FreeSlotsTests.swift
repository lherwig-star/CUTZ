import XCTest
@testable import CUTZ

/// Tests für die antippbaren Startzeiten in einer freien Lücke.
///
/// Der Friseur tippt hier auf eine Uhrzeit und trägt einen Kunden ein.
/// Ist eine Uhrzeit dabei, in die der Termin nicht mehr passt, steht
/// der nächste Kunde vor einem besetzten Stuhl.
final class FreeSlotsTests: XCTestCase {

    private let calendar = Calendar.current

    /// 09:00 an einem festen Tag.
    private var nine: Date {
        var parts = DateComponents()
        parts.year = 2026
        parts.month = 8
        parts.day = 10
        parts.hour = 9
        parts.minute = 0
        parts.second = 0
        return calendar.date(from: parts)!
    }

    private func gap(fromMinute: Int, toMinute: Int) -> DayEntry {
        DayEntry(
            kind: .free,
            startsAt: nine.addingTimeInterval(TimeInterval(fromMinute * 60)),
            endsAt: nine.addingTimeInterval(TimeInterval(toMinute * 60))
        )
    }

    /// Die Startzeiten als "09:00" — liest sich in den Tests besser als
    /// nackte Zeitstempel.
    private func times(
        _ entry: DayEntry,
        minimumMinutes: Int = 30,
        now: Date? = nil
    ) -> [String] {
        FreeSlots.starts(
            in: entry,
            minimumMinutes: minimumMinutes,
            // Vorgabe weit in der Vergangenheit: Dann fällt nichts
            // wegen "schon vorbei" heraus, außer wenn ein Test das
            // ausdrücklich prüft.
            now: now ?? nine.addingTimeInterval(-24 * 3600),
            calendar: calendar
        ).map { AvailabilityText.timeText(for: $0, calendar: calendar) }
    }

    // MARK: - Das Raster

    func testSlotsFollowTheFifteenMinuteGrid() {
        XCTAssertEqual(FreeSlots.stepMinutes, SlotCalculator.stepMinutes)

        XCTAssertEqual(
            times(gap(fromMinute: 0, toMinute: 90)),
            ["09:00", "09:15", "09:30", "09:45", "10:00"]
        )
    }

    func testCrookedStartIsRoundedUpToTheGrid() {
        // Endet ein Termin um 09:20, ist der nächste Platz 09:30 —
        // nicht 09:20. Sonst entstehen krumme Zeiten, die zu keinem
        // Kundentermin mehr passen.
        XCTAssertEqual(
            times(gap(fromMinute: 20, toMinute: 90)).first, "09:30"
        )
    }

    func testAnAlreadyAlignedStartIsKept() {
        XCTAssertEqual(times(gap(fromMinute: 30, toMinute: 90)).first, "09:30")
    }

    // MARK: - Was noch hineinpasst

    func testTheLastSlotStillFitsTheShortestService() {
        // Lücke bis 10:30, kürzeste Leistung 30 Minuten: Der letzte
        // Platz ist 10:00. Ein Platz um 10:15 wäre um 10:45 fertig —
        // mitten im nächsten Termin.
        XCTAssertEqual(times(gap(fromMinute: 0, toMinute: 90)).last, "10:00")
    }

    func testAGapShorterThanTheShortestServiceHasNoSlots() {
        XCTAssertTrue(times(gap(fromMinute: 0, toMinute: 20)).isEmpty)
    }

    func testALongerServiceLeavesFewerSlots() {
        let short = times(gap(fromMinute: 0, toMinute: 90), minimumMinutes: 15)
        let long = times(gap(fromMinute: 0, toMinute: 90), minimumMinutes: 60)

        XCTAssertGreaterThan(short.count, long.count)
        XCTAssertEqual(long, ["09:00", "09:15", "09:30"])
    }

    // MARK: - Vergangenes

    func testSlotsThatWouldAlreadyBeOverAreGone() {
        // Es ist 09:40, die kürzeste Leistung dauert 30 Minuten. Ein
        // Platz um 09:00 wäre um 09:30 fertig gewesen — der ist durch.
        let now = nine.addingTimeInterval(40 * 60)

        XCTAssertEqual(
            times(gap(fromMinute: 0, toMinute: 120), now: now),
            ["09:15", "09:30", "09:45", "10:00", "10:15", "10:30"]
        )
    }

    func testTheRunningSlotStaysTappable() {
        // 09:32: Der Platz um 09:15 läuft noch (bis 09:45). Jemand, der
        // jetzt im Laden steht, bekommt genau den — er darf also nicht
        // verschwinden.
        let now = nine.addingTimeInterval(32 * 60)

        XCTAssertEqual(times(gap(fromMinute: 0, toMinute: 90), now: now).first, "09:15")
    }

    // MARK: - Andere Einträge

    func testOnlyFreeGapsHaveSlots() {
        let booking = Booking(
            id: UUID(), shopID: UUID(), shopName: "Laden", shopAddress: "",
            serviceID: UUID(), serviceName: "Haarschnitt",
            customerName: "Max", startsAt: nine, durationMinutes: 60
        )
        let busy = DayEntry(
            kind: .booking(booking),
            startsAt: nine,
            endsAt: nine.addingTimeInterval(3600)
        )

        XCTAssertTrue(times(busy).isEmpty, "In einen laufenden Termin passt nichts.")
    }

    func testWithoutAServiceDurationThereAreNoSlots() {
        // Ein Laden ohne Leistungen. Lieber keine Plätze anbieten als
        // welche, die man nicht füllen kann.
        XCTAssertTrue(times(gap(fromMinute: 0, toMinute: 120), minimumMinutes: 0).isEmpty)
    }
}
