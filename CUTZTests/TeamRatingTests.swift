import XCTest
@testable import CUTZ

/// Tests für die Gesamtnote eines Ladens.
///
/// Die Zahl steht groß im Profil und entscheidet mit, ob jemand
/// überhaupt weiterliest. Eine falsch gerechnete Note sieht dabei
/// genauso plausibel aus wie eine richtige — auffallen würde sie nie.
final class TeamRatingTests: XCTestCase {

    private func barber(_ rating: Double, _ reviews: Int) -> BarberEmployee {
        BarberEmployee(
            id: UUID(),
            name: "Test",
            rating: rating,
            reviewCount: reviews,
            specialties: [.haircut]
        )
    }

    // MARK: - Rechnen

    func testASingleBarberIsTheWholeRating() {
        XCTAssertEqual(TeamRating.average(of: [barber(4.7, 30)]), 4.7, accuracy: 0.001)
    }

    func testEqualReviewCountsGiveThePlainMean() {
        // 4,8 und 4,4 bei je 50 Stimmen ergeben 4,6.
        XCTAssertEqual(
            TeamRating.average(of: [barber(4.8, 50), barber(4.4, 50)]),
            4.6,
            accuracy: 0.001
        )
    }

    func testManyVotesWeighMoreThanFew() {
        // Der eigentliche Punkt: 4,9 aus 200 Stimmen und 3,0 aus zwei
        // ergeben NICHT 3,95. Über alle abgegebenen Bewertungen
        // gerechnet sind es 4,88 — und das ist die Zahl, die jemand
        // erwartet, der "Gesamtbewertung" liest.
        let result = TeamRating.average(of: [barber(4.9, 200), barber(3.0, 2)])

        XCTAssertEqual(result, 4.9, accuracy: 0.001)
        XCTAssertGreaterThan(result, 4.0, "Zwei Stimmen dürfen den Laden nicht kippen.")
    }

    func testTheResultHasOneDecimalPlace() {
        // Die App zeigt nur eine Nachkommastelle. Läge gespeichert
        // 4,8399 vor, liefe jeder Vergleich mit der angezeigten 4,8
        // auseinander.
        let result = TeamRating.average(of: [barber(4.8, 92), barber(4.9, 64)])

        XCTAssertEqual(result, (result * 10).rounded() / 10)
    }

    // MARK: - Anzahl

    func testReviewCountsAreAddedUp() {
        XCTAssertEqual(
            TeamRating.reviewCount(of: [barber(4.8, 92), barber(4.9, 64)]),
            156
        )
    }

    // MARK: - Leere Fälle

    func testATeamWithoutReviewsHasNoRating() {
        // Ein frisch angemeldeter Laden. 0 heißt für die App "noch
        // keine Bewertungen" — besser als eine erfundene Zahl.
        XCTAssertEqual(TeamRating.average(of: [barber(0, 0), barber(0, 0)]), 0, accuracy: 0.001)
    }

    func testNoTeamMeansNoRating() {
        XCTAssertEqual(TeamRating.average(of: []), 0, accuracy: 0.001)
        XCTAssertEqual(TeamRating.reviewCount(of: []), 0)
    }

    // MARK: - Zusammenspiel mit den Testdaten

    func testEveryKasselShopMatchesItsTeam() {
        // Der Grund, warum es diese Rechnung überhaupt gibt: Gesamtnote
        // und Barber dürfen sich nicht widersprechen. Vorher stand oben
        // eine Note aus fremder Quelle und darunter gar kein Team.
        for shop in KasselShops.all {
            XCTAssertFalse(shop.employees.isEmpty, "\(shop.name) hat kein Team.")

            XCTAssertEqual(
                shop.averageRating,
                TeamRating.average(of: shop.employees),
                accuracy: 0.001,
                "\(shop.name): Gesamtnote passt nicht zum Team."
            )
            XCTAssertEqual(
                shop.reviewCount,
                TeamRating.reviewCount(of: shop.employees),
                "\(shop.name): Anzahl der Bewertungen passt nicht zum Team."
            )
        }
    }

    func testEveryBarberHasItsOwnIdentifier() {
        // Doppelte Kennungen bringen SwiftUI-Listen durcheinander und
        // würden später Bewertungen der falschen Person zuordnen.
        let ids = KasselShops.all.flatMap { $0.employees.map(\.id) }

        XCTAssertEqual(ids.count, Set(ids).count, "Es gibt doppelte Barber-Kennungen.")
    }
}
