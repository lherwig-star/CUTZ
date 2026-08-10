import XCTest
@testable import CUTZ

/// Tests für die Höhe der Kacheln in der Tagesleiste.
///
/// Sieht nach Kleinkram aus, ist aber der Grund, warum man den Tag auf
/// einen Blick erfassen kann: Ein langer Termin muss höher sein als ein
/// kurzer, und keine Kachel darf so flach werden, dass der Name
/// abgeschnitten wird.
final class DayTimelineLayoutTests: XCTestCase {

    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func entry(
        _ kind: DayEntry.Kind = .free,
        minutes: Int
    ) -> DayEntry {
        DayEntry(
            kind: kind,
            startsAt: start,
            endsAt: start.addingTimeInterval(TimeInterval(minutes * 60))
        )
    }

    /// Ein Termin über die angegebene Dauer. Inhalt egal — geprüft
    /// wird nur die Höhe.
    private func booking(minutes: Int) -> DayEntry {
        let value = Booking(
            id: UUID(),
            shopID: UUID(),
            shopName: "Laden",
            shopAddress: "",
            serviceID: UUID(),
            serviceName: "Haarschnitt",
            customerName: "Max",
            startsAt: start,
            durationMinutes: minutes
        )
        return entry(.booking(value), minutes: minutes)
    }

    // MARK: - Termine

    func testLongerAppointmentsAreTaller() {
        XCTAssertGreaterThan(
            DayTimelineLayout.height(for: booking(minutes: 120)),
            DayTimelineLayout.height(for: booking(minutes: 60))
        )
    }

    func testOneHourIsProportional() {
        // Zwischen Mindesthöhe und Deckel gilt der Maßstab.
        XCTAssertEqual(
            DayTimelineLayout.height(for: booking(minutes: 60)),
            DayTimelineLayout.hourHeight
        )
    }

    func testVeryShortAppointmentStaysReadable() {
        // Eine Viertelstunde wäre maßstäblich 16 Punkte hoch. Da passt
        // kein Name mehr hinein.
        XCTAssertEqual(
            DayTimelineLayout.height(for: booking(minutes: 15)),
            DayTimelineLayout.minimumHeight
        )
    }

    func testNoAppointmentIsSmallerThanTheMinimum() {
        for minutes in [1, 5, 10, 15, 20, 30, 45, 60] {
            XCTAssertGreaterThanOrEqual(
                DayTimelineLayout.height(for: booking(minutes: minutes)),
                DayTimelineLayout.minimumHeight,
                "\(minutes) Minuten ergeben eine zu flache Kachel."
            )
        }
    }

    func testVeryLongAppointmentIsCapped() {
        // Eine Färbung über zweieinhalb Stunden darf den Bildschirm
        // nicht allein füllen.
        XCTAssertEqual(
            DayTimelineLayout.height(for: booking(minutes: 150)),
            DayTimelineLayout.maximumHeight
        )
    }

    // MARK: - Freie Lücken

    func testFreeGapsAreAlwaysTheSameHeight() {
        // Egal ob zwanzig Minuten oder der halbe Nachmittag: Eine Lücke
        // ist ein Angebot, kein Termin. Wäre sie maßstäblich, nähme ein
        // leerer Vormittag mehr Platz ein als die Arbeit des ganzen Tages.
        XCTAssertEqual(
            DayTimelineLayout.height(for: entry(minutes: 20)),
            DayTimelineLayout.freeHeight
        )
        XCTAssertEqual(
            DayTimelineLayout.height(for: entry(minutes: 240)),
            DayTimelineLayout.freeHeight
        )
    }

    func testFreeGapsAreFlatterThanAppointments() {
        XCTAssertLessThan(
            DayTimelineLayout.height(for: entry(minutes: 60)),
            DayTimelineLayout.height(for: booking(minutes: 60))
        )
    }

    // MARK: - Keine Überschneidung mehr

    func testShortAppointmentDoesNotOutgrowTheNextOne() {
        // Der eigentliche Fehler der ersten Fassung: Ein Termin über 20
        // Minuten war 58 Punkte hoch, saß aber an einer Stelle, an der
        // nur 21 Punkte Platz waren — und ragte in den nächsten Eintrag
        // hinein.
        //
        // Weil die Kacheln jetzt untereinander liegen statt an einer
        // gerechneten Position, kann das nicht mehr passieren. Der Test
        // hält fest, worauf sich das stützt: Die Höhe hängt nur noch
        // vom Eintrag selbst ab, nicht von seiner Uhrzeit.
        let earlyStart = booking(minutes: 20)

        let lateBooking = Booking(
            id: UUID(), shopID: UUID(), shopName: "Laden", shopAddress: "",
            serviceID: UUID(), serviceName: "Bart trimmen",
            customerName: "Max",
            startsAt: start.addingTimeInterval(5 * 3600),
            durationMinutes: 20
        )
        let lateStart = DayEntry(
            kind: .booking(lateBooking),
            startsAt: lateBooking.startsAt,
            endsAt: lateBooking.endsAt
        )

        XCTAssertEqual(
            DayTimelineLayout.height(for: earlyStart),
            DayTimelineLayout.height(for: lateStart)
        )
    }
}
