import XCTest
@testable import CUTZ

/// Tests für die zwei Stufen der Barber-Liste.
///
/// Die Liste soll entweder ganz unten oder ganz oben sein — keine
/// Zwischenstufe. Beim Loslassen muss sie deshalb sicher auf einer der
/// beiden landen, egal wo man sie hinzieht.
///
/// Ausführen in Xcode mit ⌘U.
final class SheetDetentTests: XCTestCase {

    /// Ungefähre nutzbare Höhe eines iPhone-Bildschirms.
    private let screenHeight: CGFloat = 800

    func testThereAreExactlyTwoDetents() {
        XCTAssertEqual(
            SheetDetent.allCases.count, 2,
            "Eine mittlere Stufe fühlte sich unentschieden an und wurde entfernt."
        )
    }

    func testExpandedIsTallerThanCollapsed() {
        XCTAssertGreaterThan(
            SheetDetent.expanded.height(in: screenHeight),
            SheetDetent.collapsed.height(in: screenHeight)
        )
    }

    func testCollapsedShowsOnlyTheControlBar() {
        // Zugeklappt bleibt nur die Bedienleiste stehen: Pfeil, Anzahl,
        // "Sofort" und "Filter" — keine Barber-Karte mehr.
        //
        // Vorher blieb bewusst eine Karte sichtbar. Das wurde geändert,
        // weil die Liste sich dadurch nie ganz wegklappen ließ und unten
        // immer ein angeschnittenes Stück Inhalt stehen blieb.
        let content = SheetDetent.collapsed.contentHeight(in: screenHeight)

        XCTAssertGreaterThan(content, 60, "Zu niedrig für Pfeil und Knopfreihe.")
        XCTAssertLessThan(content, 100, "Zu hoch — dann lugt wieder eine Karte hervor.")
    }

    func testPanelAlwaysReachesTheBottomEdge() {
        // Die dunkle Fläche ist immer um den Tab-Leisten-Streifen höher
        // als der Inhalt. Sonst bliebe zwischen Bedienleiste und
        // Tab-Leiste ein Streifen Landkarte stehen.
        for detent in SheetDetent.allCases {
            XCTAssertEqual(
                detent.height(in: screenHeight) - detent.contentHeight(in: screenHeight),
                SheetDetent.tabBarInset,
                "\(detent): Fläche und Inhalt müssen sich genau um den Tab-Leisten-Streifen unterscheiden."
            )
        }
    }

    func testExpandedStaysClearOfTheSearchBar() {
        // Aufgeklappt darf das Sheet nicht unter die schwebende
        // Suchleiste rutschen — dort verschwand sonst die Knopfreihe.
        let top = screenHeight - SheetDetent.expanded.height(in: screenHeight)

        XCTAssertGreaterThanOrEqual(
            top, SheetDetent.topInset,
            "Das Sheet beginnt zu weit oben und läuft unter die Suchleiste."
        )
    }

    func testToggleSwitchesBetweenBoth() {
        XCTAssertEqual(SheetDetent.collapsed.toggled, .expanded)
        XCTAssertEqual(SheetDetent.expanded.toggled, .collapsed)
    }

    // MARK: - Einrasten beim Loslassen

    func testReleasingNearTheBottomSnapsClosed() {
        let result = BarberListSheet.nearestDetent(to: 220, in: screenHeight)

        XCTAssertEqual(result, .collapsed)
    }

    func testReleasingNearTheTopSnapsOpen() {
        let result = BarberListSheet.nearestDetent(to: 700, in: screenHeight)

        XCTAssertEqual(result, .expanded)
    }

    func testReleasingInTheMiddleSnapsToTheNearerOne() {
        let collapsed = SheetDetent.collapsed.height(in: screenHeight)   // 104
        let expanded = SheetDetent.expanded.height(in: screenHeight)     // 736
        let middle = (collapsed + expanded) / 2                          // 420

        // Knapp unter der Mitte -> zu, knapp darüber -> auf.
        XCTAssertEqual(BarberListSheet.nearestDetent(to: middle - 20, in: screenHeight), .collapsed)
        XCTAssertEqual(BarberListSheet.nearestDetent(to: middle + 20, in: screenHeight), .expanded)
    }

    func testExtremeValuesStayWithinTheTwoDetents() {
        // Weit über den Bildschirm hinaus gezogen oder unter null —
        // es darf trotzdem nur eine der beiden Stufen herauskommen.
        XCTAssertEqual(BarberListSheet.nearestDetent(to: -500, in: screenHeight), .collapsed)
        XCTAssertEqual(BarberListSheet.nearestDetent(to: 5000, in: screenHeight), .expanded)
    }
}
