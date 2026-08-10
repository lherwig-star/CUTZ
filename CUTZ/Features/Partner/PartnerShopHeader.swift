import SwiftUI

/// Der Kopf der Übersicht: Logo, Name, Adresse.
///
/// Der Haken hinter dem Namen ist nicht Zierde. Er sagt: Dieser Laden
/// wurde von uns geprüft. Für den Friseur ist das die Bestätigung,
/// dass seine Anmeldung durch ist — und später steht derselbe Haken
/// auf der Kundenseite.
///
/// Früher hing hier zusätzlich ein Knopf "Profil ansehen". Der ist
/// weg: Das Profil ist ein eigener Tab, und ein zweiter Weg dorthin
/// direkt daneben verwirrt mehr, als er hilft.
struct PartnerShopHeader: View {

    let shop: Barbershop
    let isVerified: Bool

    var body: some View {
        HStack(spacing: 14) {
            // Der Farbverlauf wird aus der Shop-ID abgeleitet, damit
            // derselbe Laden immer gleich aussieht. Ein echtes Logo
            // ersetzt ihn, sobald eins hochgeladen wurde.
            ShopImage(seed: shop.id.uuidString, url: shop.imageURL, symbolSize: 22)
                .frame(width: 52, height: 52)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 5) {
                    Text(shop.name)
                        .font(.title3.bold())
                        .lineLimit(1)

                    if isVerified {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.footnote)
                            .foregroundStyle(Theme.verified)
                            .accessibilityLabel("Geprüfter Laden")
                    }
                }

                Text(shop.fullAddress)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
    }
}
