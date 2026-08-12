import SwiftUI

/// Die Barber-Karte — der wichtigste Baustein der App.
///
/// Wird in Entdecken, Favoriten und der Suche benutzt. Deshalb liegt sie
/// in `Core/UI` und nicht in einem Feature-Ordner.
///
/// Bewusst wenige Angaben: Bild, Name, Bewertung, Entfernung, Preis ab,
/// nächster Termin. Mehr würde die Entscheidung verlangsamen statt sie
/// zu erleichtern — man soll in Sekunden sehen, ob der Laden infrage
/// kommt, und nicht erst lesen müssen.
///
/// Die Verfügbarkeit steht bewusst schon HIER und nicht erst im Profil.
/// Sonst klickt man sich durch fünf Läden und merkt am Ende, dass heute
/// überall nichts mehr frei ist.
struct BarberCard: View {

    let shop: Barbershop

    /// Entfernung in Metern — `nil`, solange kein Standort freigegeben ist.
    var distanceInMeters: Double?

    /// Nächster freier Termin — `nil`, wenn keiner bekannt ist.
    var nextSlot: Date?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ShopImage(seed: shop.id.uuidString, url: shop.imageURL,
                      bundledImageName: shop.imageName, symbolSize: 24)
                .frame(width: 92, height: 92)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 4) {
                header
                addressLine
                ratingLine
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        // `surfaceElevated`: Die Karten liegen auf dem weißen Panel
        // der Liste und sollen als eigene, antippbare Flächen erkennbar
        // bleiben. Deshalb hellgrau und nicht selbst weiß.
        .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Bestandteile

    private var header: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(shop.name)
                .font(.headline)
                .lineLimit(1)

            Spacer(minLength: 0)

            FavoriteButton(shopID: shop.id)
        }
    }

    /// Straße und Stadt — ohne Postleitzahl.
    ///
    /// Die Postleitzahl sagt niemandem etwas, der die Stadt ohnehin kennt,
    /// und sie macht die Zeile nur länger. Im Profil steht sie vollständig.
    private var addressLine: some View {
        Text("\(shop.street), \(shop.city)")
            .font(.caption)
            .foregroundStyle(Theme.textSecondary)
            .lineLimit(1)
    }

    /// Bewertung, Preis — und rechts außen die Entfernung.
    ///
    /// Die Entfernung steht bewusst am rechten Rand: Beim Untereinander-
    /// Vergleichen mehrerer Karten bilden die Werte so eine Spalte, die
    /// man mit einem Blick von oben nach unten lesen kann.
    private var ratingLine: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .font(.caption2)
                .foregroundStyle(Theme.star)

            Text(AppText.number(shop.averageRating))
                .font(.subheadline)
                .fontWeight(.semibold)

            Text(metaText)
                .font(.caption)
                .foregroundStyle(Theme.textSecondary)

            Spacer(minLength: 4)

            if let distanceText {
                Text(distanceText)
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }

    /// "(231) · ab 14 €"
    ///
    /// Vorher zusammengesetzt statt im View-Körper aus mehreren `if let`
    /// gebaut: kürzer zu lesen und spart dem Compiler Arbeit, weil
    /// verschachtelte Optionals in einem `HStack` die Übersetzungszeit
    /// spürbar hochtreiben.
    private var metaText: String {
        var parts = ["(\(shop.reviewCount))"]
        if let priceText = shop.priceFromText {
            parts.append(priceText)
        }
        return parts.joined(separator: " · ")
    }

    // Die Zeile "Heute 10:00 verfügbar" stand hier früher als vierte
    // Zeile und ist bewusst entfernt worden.
    //
    // Sie machte jede Karte eine Zeile höher, und in einer Liste stand
    // bei fast jedem Laden dasselbe. Damit war sie kein Unterscheidungs-
    // merkmal mehr, sondern nur noch Fülltext — man vergleicht Läden
    // nach Name, Bewertung, Preis und Entfernung, und genau diese vier
    // Angaben bleiben stehen.
    //
    // Verloren geht dadurch nichts: Wer wirklich sofort einen Termin
    // sucht, hat dafür den Knopf "Sofort" über der Liste. Und im Profil
    // steht der nächste freie Termin weiterhin ganz oben.
    //
    // `nextSlot` bleibt trotzdem Teil der Karte — der Sofort-Filter
    // arbeitet damit, und die Angabe wieder einzublenden ist so eine
    // Frage von zwei Zeilen.

    /// Unter 1 km in Metern, darüber in Kilometern.
    private var distanceText: String? {
        guard let distanceInMeters else { return nil }
        return DistanceText.short(meters: distanceInMeters)
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 10) {
            BarberCard(
                shop: MockData.shops[0],
                distanceInMeters: 800,
                nextSlot: .now.addingTimeInterval(3600 * 5)
            )
            BarberCard(
                shop: MockData.shops[1],
                distanceInMeters: 2350,
                nextSlot: .now.addingTimeInterval(86_400 + 3600)
            )
            BarberCard(shop: MockData.shops[2])
        }
        .padding()
    }
    .background(Theme.background)
    .environment(AppModel())
    .preferredColorScheme(.light)
}
