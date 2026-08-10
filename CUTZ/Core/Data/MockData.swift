import Foundation

/// Erfundene Beispieldaten für die Entwicklung.
///
/// Alle Shops liegen in Kassel. Die Adressen und Koordinaten sind echt
/// gewählt (Königsstraße, Wilhelmshöher Allee usw.), die Shops selbst
/// aber ausgedacht — es sind keine realen Betriebe gemeint. Auch die
/// Mitarbeiternamen sind frei erfunden.
///
/// Andere Stadt zum Testen? Hier die Koordinaten austauschen und in
/// `DiscoverMap.swift` die Standard-Kartenposition anpassen.
enum MockData {

    // Feste IDs statt `UUID()`.
    //
    // Wichtig: Mit `UUID()` bekäme jeder Shop bei jedem App-Start eine
    // neue ID. Bewertungen und Favoriten könnten dann nicht mehr
    // zugeordnet werden und SwiftUI würde Listen unnötig neu zeichnen.
    static let shopID1 = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
    static let shopID2 = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
    static let shopID3 = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!
    static let shopID4 = UUID(uuidString: "44444444-4444-4444-4444-444444444444")!
    static let shopID5 = UUID(uuidString: "55555555-5555-5555-5555-555555555555")!

    /// Standard-Öffnungszeiten: Mo–Fr 9–19 Uhr, Sa 10–16 Uhr, So zu.
    /// (Erinnerung: 1 = Sonntag, 2 = Montag … 7 = Samstag)
    static let standardHours: [OpeningHour] = [
        OpeningHour(weekday: 2, from: 9, to: 19),
        OpeningHour(weekday: 3, from: 9, to: 19),
        OpeningHour(weekday: 4, from: 9, to: 19),
        OpeningHour(weekday: 5, from: 9, to: 19),
        OpeningHour(weekday: 6, from: 9, to: 19),
        OpeningHour(weekday: 7, from: 10, to: 16)
    ]

    /// Die echten Öffnungszeiten von One Hair: Mo–Sa durchgehend
    /// 9 bis 20 Uhr, sonntags geschlossen.
    static let oneHairHours: [OpeningHour] = [
        OpeningHour(weekday: 2, from: 9, to: 20),
        OpeningHour(weekday: 3, from: 9, to: 20),
        OpeningHour(weekday: 4, from: 9, to: 20),
        OpeningHour(weekday: 5, from: 9, to: 20),
        OpeningHour(weekday: 6, from: 9, to: 20),
        OpeningHour(weekday: 7, from: 9, to: 20)
    ]

    /// Späte Öffnungszeiten für den Laden mit dem jungen Publikum.
    static let lateHours: [OpeningHour] = [
        OpeningHour(weekday: 3, from: 11, to: 21),
        OpeningHour(weekday: 4, from: 11, to: 21),
        OpeningHour(weekday: 5, from: 11, to: 21),
        OpeningHour(weekday: 6, from: 11, to: 22),
        OpeningHour(weekday: 7, from: 10, to: 20)
    ]

    // Kleiner Helfer, damit die IDs unten lesbar bleiben.
    private static func id(_ text: String) -> UUID {
        UUID(uuidString: text)!
    }

    /// Der Pilotkunde. Steht bewusst hier und nicht bei den
    /// übrigen Kasseler Läden: Bei ihm sind auch Bewertung und
    /// Öffnungszeiten belegt, und er ist der Laden, mit dem die
    /// Friseurseite vorgeführt wird.
    static let oneHair = Barbershop(
        // ── Pilotkunde: echter Salon ────────────────────
        //
        // Der einzige Eintrag mit echten Daten. Name, Adresse,
        // Koordinaten (über Nominatim geocodiert), Telefonnummer,
        // Öffnungszeiten und Bewertung stammen vom Salon selbst
        // bzw. aus dessen Branchenverzeichnis-Einträgen.
        //
        // NICHT echt sind: Preise, Dauern und die Mitarbeiter. Der
        // Salon veröffentlicht keine Preisliste, deshalb stehen dort
        // marktübliche Werte als Platzhalter — die müssen vor einem
        // echten Piloten mit dem Inhaber abgeglichen werden.
        id: shopID3,
        name: "One Hair",
        description: "Herrenfriseur in der Kasseler Mitte. Moderne und klassische Schnitte, Bartstyling und Pflege — durchgehend bis 20 Uhr geöffnet.",
        street: "Friedrich-Ebert-Straße 48",
        postalCode: "34117",
        city: "Kassel",
        latitude: 51.31535,
        longitude: 9.48188,
        phone: "+49 561 31743126",
        // Titelbild: die mitgelieferte Datei hat Vorrang. Fehlt sie
        // noch, greift die Adresse darunter — die App zeigt also
        // nie ein leeres Feld.
        imageURL: URL(string: "https://images.unsplash.com/photo-1585747860715-2ba37e788b70?w=1200&q=80"),
        imageName: "onehair-title",
        priceLevel: 2,
        averageRating: 4.8,
        reviewCount: 248,
        services: [
            // ⚠️ Platzhalterpreise — siehe Hinweis oben.
            BarberService(id: id("a3000000-0000-0000-0000-000000000001"),
                          name: "Herrenhaarschnitt", durationMinutes: 30,
                          priceCents: 2200, category: .haircut),
            BarberService(id: id("a3000000-0000-0000-0000-000000000002"),
                          name: "Schnitt & Bart", durationMinutes: 50,
                          priceCents: 3400, category: .hairAndBeard),
            BarberService(id: id("a3000000-0000-0000-0000-000000000003"),
                          name: "Bart trimmen", durationMinutes: 20,
                          priceCents: 1400, category: .beard),
            BarberService(id: id("a3000000-0000-0000-0000-000000000004"),
                          name: "Fade", durationMinutes: 40,
                          priceCents: 2800, category: .skinFade)
        ],
        openingHours: oneHairHours,
        employees: [
            // Namen sind Platzhalter — der Salon nennt öffentlich
            // keine Mitarbeiter.
            BarberEmployee(id: id("b3000000-0000-0000-0000-000000000001"),
                           name: "Mitarbeiter 1", rating: 4.8, reviewCount: 132,
                           specialties: [.haircut, .skinFade]),
            BarberEmployee(id: id("b3000000-0000-0000-0000-000000000002"),
                           name: "Mitarbeiter 2", rating: 4.7, reviewCount: 96,
                           specialties: [.beard, .hairAndBeard])
        ],
        portfolioImageURLs: [
            URL(string: "https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=600&q=80")!,
            URL(string: "https://images.unsplash.com/photo-1622286342621-4bd786c2447c?w=600&q=80")!,
            URL(string: "https://images.unsplash.com/photo-1585747860715-2ba37e788b70?w=600&q=80")!
        ]
    )

    /// Alle Läden, die die App kennt.
    ///
    /// Der Pilotkunde zuerst, danach die übrigen Kasseler Betriebe
    /// aus `KasselShops`. Die früher hier stehenden erfundenen Läden
    /// ("Königs Barbershop", "Fade Lounge Nord", "Wilhelmshöhe
    /// Grooming", "Südstadt Razor") sind entfallen — auf der Karte
    /// stehen jetzt nur noch reale Adressen.
    static let shops: [Barbershop] = [oneHair] + KasselShops.all

    static let reviews: [Review] = [
        Review(id: id("c0000000-0000-0000-0000-000000000001"), shopID: shopID1,
               authorName: "Jonas M.", rating: 5,
               comment: "Bester Schnitt seit Jahren. Sehr entspannte Atmosphäre, wird nichts überstürzt.",
               createdAt: .now.addingTimeInterval(-3 * 86_400)),
        Review(id: id("c0000000-0000-0000-0000-000000000002"), shopID: shopID1,
               authorName: "Ali K.", rating: 5,
               comment: "Nassrasur war top. Komme definitiv wieder.",
               createdAt: .now.addingTimeInterval(-12 * 86_400)),
        Review(id: id("c0000000-0000-0000-0000-000000000003"), shopID: shopID1,
               authorName: "Tim R.", rating: 4,
               comment: "Guter Schnitt, aber trotz Termin 15 Minuten Wartezeit.",
               createdAt: .now.addingTimeInterval(-25 * 86_400)),
        Review(id: id("c0000000-0000-0000-0000-000000000004"), shopID: shopID1,
               authorName: "Bene", rating: 3,
               comment: "Handwerklich in Ordnung, mir persönlich zu hektisch.",
               createdAt: .now.addingTimeInterval(-40 * 86_400)),

        Review(id: id("c0000000-0000-0000-0000-000000000005"), shopID: shopID2,
               authorName: "Deniz Y.", rating: 5,
               comment: "Die besten Fades in Kassel, kein Vergleich.",
               createdAt: .now.addingTimeInterval(-2 * 86_400)),
        Review(id: id("c0000000-0000-0000-0000-000000000006"), shopID: shopID2,
               authorName: "Marc B.", rating: 5,
               comment: "Preis ist gehoben, aber das Ergebnis stimmt jedes Mal.",
               createdAt: .now.addingTimeInterval(-9 * 86_400)),
        Review(id: id("c0000000-0000-0000-0000-000000000007"), shopID: shopID2,
               authorName: "Nico", rating: 5,
               comment: "Deniz weiß genau, was er tut. Termin online in 30 Sekunden gebucht.",
               createdAt: .now.addingTimeInterval(-15 * 86_400)),

        // Bewertungstexte sind erfunden — echte Rezensionen dürfen wir
        // nicht übernehmen. Die Sterne passen aber zum tatsächlichen
        // Schnitt von 4,8.
        Review(id: id("c0000000-0000-0000-0000-000000000008"), shopID: shopID3,
               authorName: "Jannik W.", rating: 5,
               comment: "Sauberer Fade, sehr genau gearbeitet. Auch spät abends noch entspannt.",
               createdAt: .now.addingTimeInterval(-5 * 86_400)),
        Review(id: id("c0000000-0000-0000-0000-000000000009"), shopID: shopID3,
               authorName: "Nina P.", rating: 5,
               comment: "Zentral gelegen, unkompliziert, und man kommt oft auch spontan dran.",
               createdAt: .now.addingTimeInterval(-18 * 86_400)),
        Review(id: id("c0000000-0000-0000-0000-00000000000a"), shopID: shopID3,
               authorName: "Hendrik", rating: 4,
               comment: "Schnitt sitzt. Freitagabends kann es voll werden, dann lieber vorher einen Termin.",
               createdAt: .now.addingTimeInterval(-30 * 86_400)),

        Review(id: id("c0000000-0000-0000-0000-00000000000b"), shopID: shopID4,
               authorName: "Sebastian L.", rating: 5,
               comment: "Fühlt sich eher nach Spa an als nach Friseur. Top.",
               createdAt: .now.addingTimeInterval(-7 * 86_400)),
        Review(id: id("c0000000-0000-0000-0000-00000000000c"), shopID: shopID4,
               authorName: "Philipp", rating: 4,
               comment: "Sehr gute Arbeit, aber der Preis muss einem das wert sein.",
               createdAt: .now.addingTimeInterval(-21 * 86_400)),

        Review(id: id("c0000000-0000-0000-0000-00000000000d"), shopID: shopID5,
               authorName: "Kevin H.", rating: 4,
               comment: "Ordentlicher Schnitt, sehr sympathisches Team.",
               createdAt: .now.addingTimeInterval(-4 * 86_400)),
        Review(id: id("c0000000-0000-0000-0000-00000000000e"), shopID: shopID5,
               authorName: "Sven", rating: 4,
               comment: "Ohne Termin reingegangen, nach 10 Minuten dran gewesen.",
               createdAt: .now.addingTimeInterval(-11 * 86_400))
    ]
}
