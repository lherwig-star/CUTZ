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

    private func at(_ minute: Int) -> Date {
        nine.addingTimeInterval(TimeInterval(minute * 60))
    }

    /// Die Startzeiten als "09:00" — liest sich in den Tests besser als
    /// nackte Zeitstempel. Ist gar nichts frei, wirft der Test.
    private func times(
        from: Int,
        to: Int,
        minimumMinutes: Int = 30,
        now: Date? = nil
    ) throws -> [String] {
        let result = FreeSlots.availability(
            from: at(from),
            to: at(to),
            minimumMinutes: minimumMinutes,
            // Vorgabe weit in der Vergangenheit: Dann fällt nichts
            // wegen "schon vorbei" heraus, außer wenn ein Test das
            // ausdrücklich prüft.
            now: now ?? nine.addingTimeInterval(-24 * 3600),
            calendar: calendar
        )

        guard case .slots(let starts) = result else {
            XCTFail("Erwartet waren freie Plätze, bekommen: \(result)")
            return []
        }
        return starts.map { AvailabilityText.timeText(for: $0, calendar: calendar) }
    }

    private func availability(
        from: Int,
        to: Int,
        minimumMinutes: Int = 30,
        now: Date? = nil
    ) -> FreeSlots.Availability {
        FreeSlots.availability(
            from: at(from),
            to: at(to),
            minimumMinutes: minimumMinutes,
            now: now ?? nine.addingTimeInterval(-24 * 3600),
            calendar: calendar
        )
    }

    // MARK: - Das Raster

    func testSlotsFollowTheFifteenMinuteGrid() throws {
        XCTAssertEqual(FreeSlots.stepMinutes, SlotCalculator.stepMinutes)

        XCTAssertEqual(
            try times(from: 0, to: 90),
            ["09:00", "09:15", "09:30", "09:45", "10:00"]
        )
    }

    func testCrookedStartIsRoundedUpToTheGrid() throws {
        // Endet ein Termin um 09:20, ist der nächste Platz 09:30 —
        // nicht 09:20. Sonst entstehen krumme Zeiten, die zu keinem
        // Kundentermin mehr passen.
        XCTAssertEqual(try times(from: 20, to: 90).first, "09:30")
    }

    func testAnAlreadyAlignedStartIsKept() throws {
        XCTAssertEqual(try times(from: 30, to: 90).first, "09:30")
    }

    // MARK: - Was noch hineinpasst

    func testTheLastSlotStillFitsTheShortestService() throws {
        // Lücke bis 10:30, kürzeste Leistung 30 Minuten: Der letzte
        // Platz ist 10:00. Ein Platz um 10:15 wäre um 10:45 fertig —
        // mitten im nächsten Termin.
        XCTAssertEqual(try times(from: 0, to: 90).last, "10:00")
    }

    func testAGapShorterThanTheShortestServiceIsTooShort() {
        XCTAssertEqual(availability(from: 0, to: 20), .tooShort)
    }

    func testALongerServiceLeavesFewerSlots() throws {
        let short = try times(from: 0, to: 90, minimumMinutes: 15)
        let long = try times(from: 0, to: 90, minimumMinutes: 60)

        XCTAssertGreaterThan(short.count, long.count)
        XCTAssertEqual(long, ["09:00", "09:15", "09:30"])
    }

    // MARK: - Vergangenes
    //
    // Der Fehler, der diese drei Fälle nötig gemacht hat: Abends um elf
    // stand vor JEDER Lücke des Tages "Zu kurz für einen Termin" — auch
    // vor einer, die siebzig Minuten lang war. Leer heißt eben zweierlei,
    // und die erste Fassung hat beides in denselben Satz gegossen.

    func testAGapThatIsCompletelyOverSaysSo() {
        // 23:00 abends, die Lücke lag am Vormittag. Sie ist nicht zu
        // kurz — sie ist vorbei.
        let lateEvening = nine.addingTimeInterval(14 * 3600)

        XCTAssertEqual(availability(from: 20, to: 90, now: lateEvening), .over)
    }

    func testALongGapIsNeverCalledTooShort() {
        // Genau der gemeldete Fall: siebzig Minuten frei, kürzeste
        // Leistung zwanzig Minuten — das darf niemals "zu kurz" heißen.
        let lateEvening = nine.addingTimeInterval(14 * 3600)

        XCTAssertNotEqual(
            availability(from: 20, to: 90, minimumMinutes: 20, now: lateEvening),
            .tooShort
        )
    }

    func testSlotsThatWouldAlreadyBeOverAreGone() throws {
        // Es ist 09:40, die kürzeste Leistung dauert 30 Minuten. Ein
        // Platz um 09:00 wäre um 09:30 fertig gewesen — der ist durch.
        XCTAssertEqual(
            try times(from: 0, to: 120, now: at(40)),
            ["09:15", "09:30", "09:45", "10:00", "10:15", "10:30"]
        )
    }

    func testTheRunningSlotStaysTappable() throws {
        // 09:32: Der Platz um 09:15 läuft noch (bis 09:45). Jemand, der
        // jetzt im Laden steht, bekommt genau den — er darf also nicht
        // verschwinden.
        XCTAssertEqual(try times(from: 0, to: 90, now: at(32)).first, "09:15")
    }

    // MARK: - Grenzfälle

    func testWithoutAServiceDurationThereAreNoSlots() {
        // Ein Laden ohne Leistungen. Lieber keine Plätze anbieten als
        // welche, die man nicht füllen kann.
        XCTAssertEqual(availability(from: 0, to: 120, minimumMinutes: 0), .tooShort)
    }

    func testTheConvenienceOverloadMatchesTheDirectOne() {
        // Die Kachel im Tagesplan ruft die Fassung mit `DayEntry` auf.
        // Beide müssen dasselbe sagen.
        let entry = DayEntry(kind: .free, startsAt: at(0), endsAt: at(90))

        XCTAssertEqual(
            FreeSlots.availability(in: entry, minimumMinutes: 30,
                                   now: at(-60), calendar: calendar),
            FreeSlots.availability(from: at(0), to: at(90), minimumMinutes: 30,
                                   now: at(-60), calendar: calendar)
        )
    }
}
