import XCTest
@testable import CUTZ

/// Tests für die Suche.
///
/// Ausführen in Xcode mit ⌘U.
final class BarberSearchTests: XCTestCase {

    private let shops = MockData.shops

    func testEmptyQueryKeepsEverything() {
        // Wer nichts eingetippt hat, grenzt nichts ein: Der
        // Suchbildschirm zeigt dann dieselbe Liste wie die Karte.
        // Leerzeichen zählen dabei nicht als Eingabe.
        XCTAssertEqual(BarberSearch.match(query: "", in: shops).map(\.id),
                       shops.map(\.id))
        XCTAssertEqual(BarberSearch.match(query: "   ", in: shops).map(\.id),
                       shops.map(\.id))
    }

    func testFindsByName() {
        let result = BarberSearch.match(query: "Holy Snip", in: shops)

        XCTAssertEqual(result.map(\.name), ["Holy Snip Barbershop"])
    }

    func testIsCaseInsensitive() {
        let lower = BarberSearch.match(query: "holy snip", in: shops)
        let upper = BarberSearch.match(query: "HOLY SNIP", in: shops)

        XCTAssertEqual(lower.map(\.id), upper.map(\.id))
        XCTAssertFalse(lower.isEmpty)
    }

    func testIgnoresUmlauts() {
        // "omer" ohne Umlaut muss "Haarstudio Star Cut by Ömer" finden.
        let result = BarberSearch.match(query: "omer", in: shops)

        XCTAssertEqual(result.map(\.name), ["Haarstudio Star Cut by Ömer"])
    }

    func testFindsByStreet() {
        let result = BarberSearch.match(query: "Wolfhager", in: shops)

        XCTAssertEqual(result.map(\.name), ["Gentlemen's Barbershop"])
    }

    func testFindsByPostalCode() {
        let result = BarberSearch.match(query: "34125", in: shops)

        XCTAssertEqual(result.map(\.name), ["Haarstudio New Style"])
    }

    func testFindsByCityReturnsAll() {
        let result = BarberSearch.match(query: "Kassel", in: shops)

        XCTAssertEqual(
            result.count, shops.count,
            "Alle Testshops liegen in Kassel."
        )
    }

    func testAllWordsMustMatch() {
        // "kassel wolfhager" trifft nur den Laden, auf den beides zutrifft.
        let both = BarberSearch.match(query: "kassel wolfhager", in: shops)
        XCTAssertEqual(both.map(\.name), ["Gentlemen's Barbershop"])

        // Ein Wort, das nirgends vorkommt, lässt nichts übrig.
        let none = BarberSearch.match(query: "kassel hamburg", in: shops)
        XCTAssertTrue(none.isEmpty)
    }

    /// Die Suche läuft über die echten Kasseler Läden aus
    /// `KasselShops`. Ändert sich diese Liste, müssen die Namen hier
    /// mitgezogen werden — dafür prüft der Test dann aber auch etwas,
    /// das es wirklich gibt.
    func testKeepsInputOrder() {
        // Wichtig, seit die Suche eine bereits sortierte Liste bekommt:
        // Sortiert sie um, hieße "nach Preis sortiert" nur so lange
        // etwas, bis man den ersten Buchstaben tippt.
        let result = BarberSearch.match(query: "Kassel", in: shops)

        XCTAssertEqual(
            result.map(\.id), shops.map(\.id),
            "Die Reihenfolge der übergebenen Liste muss erhalten bleiben."
        )
    }

    func testUnknownQueryFindsNothing() {
        XCTAssertTrue(BarberSearch.match(query: "Zahnarzt", in: shops).isEmpty)
    }

    // MARK: - Suche in einzelnen Feldern
    //
    // Diese Fassung benutzt die Friseurseite, um Buchungen nach
    // Kundenname und Leistung zu durchsuchen. Sie muss sich genauso
    // verhalten wie die Ladensuche — sonst wundert sich später jemand,
    // warum dieselbe Eingabe an zwei Stellen verschieden wirkt.

    func testMatchesIgnoresCaseAndUmlauts() {
        XCTAssertTrue(BarberSearch.matches("muller", in: ["Tim Müller"]))
        XCTAssertTrue(BarberSearch.matches("MÜLLER", in: ["tim müller"]))
    }

    func testMatchesNeedsAllWords() {
        XCTAssertTrue(BarberSearch.matches("tim fade", in: ["Tim Müller", "Skin Fade"]))
        XCTAssertFalse(BarberSearch.matches("tim beard", in: ["Tim Müller", "Skin Fade"]))
    }

    func testEmptyQueryMatchesEverything() {
        // Anders als bei der Ladensuche: Ein leeres Suchfeld soll die
        // Liste nicht leeren, sondern alles stehen lassen.
        XCTAssertTrue(BarberSearch.matches("", in: ["Irgendwas"]))
    }

    func testMatchesSearchesAcrossAllFields() {
        XCTAssertTrue(BarberSearch.matches("schnitt", in: ["Tim", "Herrenhaarschnitt"]))
    }

    func testUnknownQueryDoesNotMatch() {
        XCTAssertFalse(BarberSearch.matches("hamburg", in: ["Tim", "Herrenhaarschnitt"]))
    }
}
