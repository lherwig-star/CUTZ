import XCTest
@testable import CUTZ

/// Tests für den Zustand der Friseurseite.
///
/// Der wichtigste prüft eine Sackgasse: Die Ladenkennung überlebt in
/// den Geräteeinstellungen, der Laden selbst nicht unbedingt. Findet
/// sich zu einer gemerkten Kennung nichts mehr, säße ein freigegebener
/// Friseur vor einem leeren Bildschirm — ohne Anmeldeformular, weil er
/// ja schon freigegeben ist.
@MainActor
final class PartnerModelTests: XCTestCase {

    func testRegisteredShopCanBeLoadedAfterwards() async throws {
        let repository = MockShopRepository()
        let partner = PartnerStore(defaults: try makeEmptyDefaults())

        let shop = try await repository.registerShop(
            name: "Testladen", street: "Teststraße 1",
            postalCode: "34117", city: "Kassel", phone: "0561 1"
        )
        partner.register(shopID: shop.id)
        partner.approveForDemo()

        let model = PartnerModel(repository: repository, partner: partner)
        await model.load()

        XCTAssertEqual(model.shop?.id, shop.id)
        XCTAssertEqual(partner.status, .approved, "Der Laden ist da, die Freigabe muss bleiben.")
    }

    func testNewShopStartsWithServicesAndOpeningHours() async throws {
        // Ohne beides stünde der Friseur vor einem Kalender, in dem
        // sich nichts eintragen lässt.
        let repository = MockShopRepository()

        let shop = try await repository.registerShop(
            name: "Testladen", street: "Teststraße 1",
            postalCode: "34117", city: "Kassel", phone: "0561 1"
        )

        XCTAssertFalse(shop.services.isEmpty)
        XCTAssertFalse(shop.openingHours.isEmpty)
    }

    func testVanishedShopTakesTheRegistrationBackInsteadOfGettingStuck() async throws {
        let repository = MockShopRepository()
        let partner = PartnerStore(defaults: try makeEmptyDefaults())

        // Eine Kennung, zu der es keinen Laden gibt — genau die Lage
        // nach einem Neustart, wenn der Laden nicht mitgespeichert
        // wurde.
        partner.register(shopID: UUID())
        partner.approveForDemo()

        let model = PartnerModel(repository: repository, partner: partner)
        await model.load()

        XCTAssertNil(model.shop)
        XCTAssertEqual(
            partner.status, .notRegistered,
            "Ohne Zurücknehmen käme der Friseur nie wieder zum Anmeldeformular."
        )
    }

    func testLoadingWithoutARegistrationDoesNothing() async throws {
        let partner = PartnerStore(defaults: try makeEmptyDefaults())
        let model = PartnerModel(repository: MockShopRepository(), partner: partner)

        await model.load()

        XCTAssertNil(model.shop)
        XCTAssertTrue(model.bookings.isEmpty)
    }

    func testSeededDayHasAppointmentsAndABreak() async throws {
        // Ein leerer Kalender würde nichts beweisen — die Tagesleiste
        // lässt sich nur an einem vollen Tag beurteilen.
        let repository = MockShopRepository()
        let partner = PartnerStore(defaults: try makeEmptyDefaults())

        let shop = try await repository.registerShop(
            name: "Testladen", street: "Teststraße 1",
            postalCode: "34117", city: "Kassel", phone: "0561 1"
        )
        partner.register(shopID: shop.id)

        let model = PartnerModel(repository: repository, partner: partner)
        await model.load()

        XCTAssertFalse(model.bookings.isEmpty, "Ohne Termine ist die Attrappe nutzlos.")
        XCTAssertFalse(model.timeBlocks.isEmpty, "Die Mittagspause fehlt.")
    }

    private func makeEmptyDefaults() throws -> UserDefaults {
        let name = "cutz.tests.partner.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        addTeardownBlock { defaults.removePersistentDomain(forName: name) }
        return defaults
    }
}
