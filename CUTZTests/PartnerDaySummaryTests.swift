import XCTest
@testable import CUTZ

/// Tests für die drei Zahlen über dem Tagesplan.
///
/// Die Zahlen stehen an der auffälligsten Stelle der Übersicht. Sind
/// sie falsch, merkt es der Friseur erst, wenn er sich auf sie verlässt
/// — also im Laden vor einem Kunden.
///
/// Der Testlauf läuft auf Deutsch (steht in `project.yml`), deshalb
/// dürfen hier deutsche Texte erwartet werden.
final class PartnerDaySummaryTests: XCTestCase {

    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func slot(_ kind: DayEntry.Kind, fromMinute: Int, minutes: Int) -> DayEntry {
        let begin = start.addingTimeInterval(TimeInterval(fromMinute * 60))
        return DayEntry(
            kind: kind,
            startsAt: begin,
            endsAt: begin.addingTimeInterval(TimeInterval(minutes * 60))
        )
    }

    private func booking(fromMinute: Int, minutes: Int) -> DayEntry {
        let begin = start.addingTimeInterval(TimeInterval(fromMinute * 60))
        let value = Booking(
            id: UUID(), shopID: UUID(), shopName: "Laden", shopAddress: "",
            serviceID: UUID(), serviceName: "Haarschnitt",
            customerName: "Max", startsAt: begin, durationMinutes: minutes
        )
        return slot(.booking(value), fromMinute: fromMinute, minutes: minutes)
    }

    private func block(fromMinute: Int, minutes: Int) -> DayEntry {
        let begin = start.addingTimeInterval(TimeInterval(fromMinute * 60))
        let value = TimeBlock(
            shopID: UUID(),
            startsAt: begin,
            endsAt: begin.addingTimeInterval(TimeInterval(minutes * 60))
        )
        return slot(.blocked(value), fromMinute: fromMinute, minutes: minutes)
    }

    // MARK: - Zählen

    func testCountsOnlyAppointments() {
        let summary = PartnerDaySummary.from(entries: [
            booking(fromMinute: 0, minutes: 30),
            slot(.free, fromMinute: 30, minutes: 60),
            booking(fromMinute: 90, minutes: 30)
        ])

        XCTAssertEqual(summary.bookingCount, 2)
    }

    func testBlockedTimeCountsAsBooked() {
        // Die Mittagspause ist kein Termin, die Zeit ist aber trotzdem
        // weg. Stünde sie unter "frei", sähe der Tag leerer aus, als er
        // ist.
        let summary = PartnerDaySummary.from(entries: [
            booking(fromMinute: 0, minutes: 30),
            block(fromMinute: 30, minutes: 60)
        ])

        XCTAssertEqual(summary.bookingCount, 1)
        XCTAssertEqual(summary.bookedMinutes, 90)
        XCTAssertEqual(summary.freeMinutes, 0)
    }

    func testFreeMinutesAreAddedUp() {
        let summary = PartnerDaySummary.from(entries: [
            slot(.free, fromMinute: 0, minutes: 45),
            booking(fromMinute: 45, minutes: 30),
            slot(.free, fromMinute: 75, minutes: 15)
        ])

        XCTAssertEqual(summary.freeMinutes, 60)
        XCTAssertEqual(summary.bookedMinutes, 30)
    }

    func testEmptyDayIsAllZero() {
        let summary = PartnerDaySummary.from(entries: [])

        XCTAssertEqual(summary.bookingCount, 0)
        XCTAssertEqual(summary.bookedMinutes, 0)
        XCTAssertEqual(summary.freeMinutes, 0)
    }

    // MARK: - Anzeigetext

    func testMinutesOnly() {
        XCTAssertEqual(PartnerDaySummary.durationText(minutes: 45), "45 Min")
    }

    func testFullHoursHaveNoMinutes() {
        // "3 Std 0 Min" liest sich niemand gern.
        XCTAssertEqual(PartnerDaySummary.durationText(minutes: 180), "3 Std")
    }

    func testHoursAndMinutes() {
        XCTAssertEqual(PartnerDaySummary.durationText(minutes: 140), "2 Std 20 Min")
    }

    func testZeroIsStillReadable() {
        XCTAssertEqual(PartnerDaySummary.durationText(minutes: 0), "0 Min")
    }
}
