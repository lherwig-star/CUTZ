import XCTest
@testable import CUTZ

/// Tests für wiederkehrende Sperrzeiten.
///
/// ── Warum das gründlich geprüft gehört ────────────────────
///
/// Eine Sperre, die an einem Tag nicht greift, ist ein Kunde, der auf
/// einem leeren Stuhl sitzt. Eine, die an einem Tag zu viel greift,
/// ist ein Termin, den der Laden nie bekommt. Beides sieht man auf dem
/// Bildschirm nicht — der Tagesplan wirkt in beiden Fällen plausibel.
final class TimeBlockRepetitionTests: XCTestCase {

    private let calendar = Calendar.current

    /// Ein Montag. Fest gewählt, damit der Wochentag nicht davon
    /// abhängt, wann die Tests laufen.
    private var monday: Date {
        var parts = DateComponents()
        parts.year = 2026
        parts.month = 8
        parts.day = 10          // 10.08.2026 ist ein Montag
        parts.hour = 0
        parts.minute = 0
        parts.second = 0
        return calendar.date(from: parts)!
    }

    private func day(_ offset: Int) -> Date {
        calendar.date(byAdding: .day, value: offset, to: monday)!
    }

    /// Eine Sperre von 12:00 bis 13:00 an dem Tag `offset` Tage nach
    /// dem Montag.
    private func block(
        _ repetition: TimeBlock.Repetition,
        onDayOffset offset: Int = 0,
        fromHour: Int = 12,
        toHour: Int = 13
    ) -> TimeBlock {
        let base = day(offset)
        return TimeBlock(
            shopID: UUID(),
            startsAt: base.addingTimeInterval(TimeInterval(fromHour * 3600)),
            endsAt: base.addingTimeInterval(TimeInterval(toHour * 3600)),
            reason: .pause,
            repetition: repetition
        )
    }

    /// Die Uhrzeit einer Sperre an einem Tag, als "12:00" — oder nil.
    private func time(_ block: TimeBlock, on day: Date) -> String? {
        guard let found = block.occurrence(on: day, calendar: calendar) else { return nil }
        return AvailabilityText.timeText(for: found.starts, calendar: calendar)
    }

    // MARK: - Einmalig

    func testOnceAppliesOnlyToItsOwnDay() {
        let once = block(.once)

        XCTAssertNotNil(once.occurrence(on: day(0), calendar: calendar))
        XCTAssertNil(once.occurrence(on: day(1), calendar: calendar))
        XCTAssertNil(once.occurrence(on: day(-1), calendar: calendar))
    }

    func testHolidayOverSeveralDaysAppliesToEachOfThem() {
        // Urlaub von Montag 0:00 bis Donnerstag 0:00. Vorher tauchte so
        // ein Urlaub nur am Montag auf und der Rest der Woche sah frei
        // aus — der schlimmste denkbare Fehler in diesem Bildschirm.
        let holiday = TimeBlock(
            shopID: UUID(),
            startsAt: day(0),
            endsAt: day(3),
            reason: .vacation
        )

        XCTAssertNotNil(holiday.occurrence(on: day(0), calendar: calendar))
        XCTAssertNotNil(holiday.occurrence(on: day(1), calendar: calendar))
        XCTAssertNotNil(holiday.occurrence(on: day(2), calendar: calendar))

        // Der Donnerstag gehört nicht mehr dazu: Der Urlaub endet um
        // 0:00, da ist der Tag noch keine Sekunde alt.
        XCTAssertNil(holiday.occurrence(on: day(3), calendar: calendar))
    }

    func testAMultiDayBlockIsCutToTheDayItIsAskedFor() {
        let holiday = TimeBlock(
            shopID: UUID(),
            startsAt: day(0).addingTimeInterval(15 * 3600),   // Montag 15:00
            endsAt: day(2).addingTimeInterval(11 * 3600),     // Mittwoch 11:00
            reason: .vacation
        )

        // Am Montag ab 15:00, am Dienstag den ganzen Tag, am Mittwoch
        // bis 11:00.
        XCTAssertEqual(time(holiday, on: day(0)), "15:00")
        XCTAssertEqual(time(holiday, on: day(1)), "00:00")

        let wednesday = holiday.occurrence(on: day(2), calendar: calendar)
        XCTAssertEqual(
            AvailabilityText.timeText(for: wednesday!.ends, calendar: calendar), "11:00"
        )
    }

    // MARK: - Täglich

    func testDailyAppliesToEveryFollowingDay() {
        let pause = block(.daily)

        for offset in 0...30 {
            XCTAssertEqual(
                time(pause, on: day(offset)), "12:00",
                "Die tägliche Pause fehlt an Tag \(offset)."
            )
        }
    }

    func testDailyDoesNotApplyBeforeItWasCreated() {
        // Eine Pause, die ab heute gilt, hat letzte Woche nicht
        // gegolten. Sonst stünden nachträglich Sperren in Tagen, die
        // längst vorbei sind.
        let pause = block(.daily, onDayOffset: 5)

        XCTAssertNil(pause.occurrence(on: day(4), calendar: calendar))
        XCTAssertNotNil(pause.occurrence(on: day(5), calendar: calendar))
    }

    func testDailyKeepsItsLength() {
        let pause = block(.daily, fromHour: 12, toHour: 13)
        let later = pause.occurrence(on: day(9), calendar: calendar)!

        XCTAssertEqual(later.ends.timeIntervalSince(later.starts), 3600)
    }

    // MARK: - Wöchentlich

    func testWeeklyAppliesOnlyToTheSameWeekday() {
        let closed = block(.weekly)   // ein Montag

        XCTAssertNotNil(closed.occurrence(on: day(0), calendar: calendar))   // Mo
        XCTAssertNil(closed.occurrence(on: day(1), calendar: calendar))      // Di
        XCTAssertNil(closed.occurrence(on: day(6), calendar: calendar))      // So
        XCTAssertNotNil(closed.occurrence(on: day(7), calendar: calendar))   // Mo darauf
        XCTAssertNotNil(closed.occurrence(on: day(28), calendar: calendar))  // vier Wochen später
    }

    func testWeeklyKeepsTheTimeOfDay() {
        let closed = block(.weekly, fromHour: 14, toHour: 19)

        XCTAssertEqual(time(closed, on: day(21)), "14:00")
    }

    // MARK: - Zusammenspiel mit dem Tagesplan

    func testTheDayPlanShowsARepeatingPause() {
        // Der eigentliche Zweck: Die Pause von Montag steht auch am
        // Mittwoch im Plan, ohne dass jemand sie erneut einträgt.
        var shop = MockData.shops[0]
        shop.openingHours = (1...7).map {
            OpeningHour(weekday: $0, opensAtMinute: 9 * 60, closesAtMinute: 18 * 60)
        }

        let entries = DaySchedule.entries(
            for: day(2),
            shop: shop,
            bookings: [],
            blocks: [block(.daily)],
            calendar: calendar
        )

        let blocked = entries.filter {
            if case .blocked = $0.kind { return true }
            return false
        }

        XCTAssertEqual(blocked.count, 1)
        XCTAssertEqual(blocked.first?.durationMinutes, 60)
    }
}
