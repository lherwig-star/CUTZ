import Foundation

/// Die echten Kasseler Friseur- und Barbershops aus unserer Liste.
///
/// ── Was hier echt ist und was nicht ───────────────────────
///
/// **Echt und recherchiert:** Name, Straße, Postleitzahl, Stadt,
/// Telefonnummer und — wo öffentlich zu finden — die Öffnungszeiten.
///
/// **Geschätzt:** die Koordinaten. Sie stammen nicht aus einem
/// Geocoding-Dienst, sondern sind aus der Lage der Straße abgeleitet.
/// Die Nadeln stehen damit in der richtigen Straße, aber unter
/// Umständen ein paar Hundert Meter neben der Hausnummer. Vor einem
/// echten Start müssen sie einmal sauber nachgeschlagen werden.
///
/// **Platzhalter:** Beschreibung, Preise, Dauer, Mitarbeiter,
/// Bewertung und Anzahl der Bewertungen. Diese Werte sind marktüblich
/// gewählt, damit sich die App vorführen lässt — sie stammen NICHT von
/// den Betrieben.
///
/// **Die Titelbilder** liegen in `CUTZ/Resources/` und stammen aus
/// unserer eigenen Sammlung (`<laden>-title.jpg`). Sie werden über
/// `imageName` geladen, sind also sofort da und brauchen kein Netz.
/// Vor einer Veröffentlichung ist zu klären, ob wir sie zeigen dürfen —
/// bei fremden Aufnahmen braucht es die Erlaubnis des Ladens.
///
/// ── Warum das ausdrücklich hier steht ─────────────────────
///
/// Das sind reale Läden mit realen Telefonnummern. Eine erfundene
/// Bewertung sieht in der App genauso echt aus wie eine gemessene, und
/// niemand käme später auf die Idee, sie anzuzweifeln. Deshalb steht
/// die Trennung an der Quelle und nicht in einem Ticket, das keiner
/// mehr liest.
///
/// Vor jeder Veröffentlichung: Preise, Leistungen und Bewertungen mit
/// den Inhabern abgleichen oder aus einer echten Quelle laden. Ab
/// Phase 2 kommen sie ohnehin aus Supabase, dann verschwindet diese
/// Datei.
enum KasselShops {

    // MARK: - Die Läden

    /// Alle Läden aus der Liste, ohne den Pilotkunden `One Hair` —
    /// der steht mit seinen echten Daten in `MockData`.
    static let all: [Barbershop] = [

        Barbershop(
            id: MockData.shopID1,
            name: "Holy Snip Barbershop",
            description: "Herrenfriseur an der Wilhelmshöher Allee. Schnitt und Rasur auch ohne Termin.",
            street: "Wilhelmshöher Allee 95",
            postalCode: "34119",
            city: "Kassel",
            latitude: 51.31290,
            longitude: 9.47250,
            phone: "+49 561 50350104",
            imageURL: nil,
            imageName: "holysnip-title",
            priceLevel: 1,
            averageRating: 4.6,
            reviewCount: 118,
            services: cheapServices("a1"),
            openingHours: everyDayExceptSunday(from: 9, to: 19)
        ),

        Barbershop(
            id: MockData.shopID2,
            name: "Ali's Barber Shop",
            description: "Traditioneller Barbershop im Norden der Stadt. Klassische Schnitte und Nassrasur.",
            street: "Holländische Straße 39",
            postalCode: "34127",
            city: "Kassel",
            latitude: 51.32370,
            longitude: 9.48940,
            phone: nil,
            imageURL: nil,
            imageName: "alisbarbershop-title",
            priceLevel: 2,
            averageRating: 4.7,
            reviewCount: 142,
            services: standardServices("a2"),
            openingHours: everyDayExceptSunday(from: 9, to: 19)
        ),

        Barbershop(
            id: MockData.shopID4,
            name: "Classic Gentle Barber",
            description: "Barbershop an der Wilhelmshöher Allee. Modernes und klassisches Barbierhandwerk.",
            street: "Wilhelmshöher Allee 124",
            postalCode: "34119",
            city: "Kassel",
            latitude: 51.31270,
            longitude: 9.46920,
            phone: "+49 561 50350345",
            imageURL: nil,
            imageName: "classicgentle-title",
            priceLevel: 2,
            averageRating: 4.8,
            reviewCount: 65,
            services: standardServices("a4"),
            openingHours: weekdaysAndShorterSaturday(from: 9, to: 19, saturdayTo: 18)
        ),

        Barbershop(
            id: MockData.shopID5,
            name: "Memos Barbershop",
            description: "Herrenfriseur an der Holländischen Straße. Schnitt, Bart und Kinderhaarschnitt.",
            street: "Holländische Straße 73",
            postalCode: "34127",
            city: "Kassel",
            latitude: 51.32610,
            longitude: 9.48790,
            phone: "+49 176 63705485",
            imageURL: nil,
            imageName: "memos-title",
            priceLevel: 1,
            averageRating: 4.7,
            reviewCount: 98,
            services: cheapServices("a5"),
            openingHours: everyDayExceptSunday(from: 9, to: 18)
        ),

        Barbershop(
            id: id("66666666-6666-6666-6666-666666666666"),
            name: "Cut Line Friseur",
            description: "Friseur am Wesertor. Herren- und Damenschnitte, Bartpflege.",
            street: "Kurt-Schumacher-Straße 17",
            postalCode: "34117",
            city: "Kassel",
            latitude: 51.31930,
            longitude: 9.49380,
            phone: "+49 561 70561016",
            imageURL: nil,
            imageName: "cutline-title",
            priceLevel: 1,
            averageRating: 4.5,
            reviewCount: 74,
            services: cheapServices("a6"),
            openingHours: everyDayExceptSunday(from: 9, to: 19)
        ),

        Barbershop(
            id: id("77777777-7777-7777-7777-777777777777"),
            name: "Haarstudio Burhan",
            description: "Haarstudio an der Unteren Königsstraße, durchgehend bis 20 Uhr geöffnet.",
            street: "Untere Königsstraße 83",
            postalCode: "34117",
            city: "Kassel",
            latitude: 51.31780,
            longitude: 9.49680,
            phone: "+49 561 9530805",
            imageURL: nil,
            imageName: "burhan-title",
            priceLevel: 1,
            averageRating: 4.4,
            reviewCount: 61,
            services: cheapServices("a7"),
            openingHours: everyDayExceptSunday(from: 9, to: 20)
        ),

        Barbershop(
            id: id("88888888-8888-8888-8888-888888888888"),
            name: "Haarstudio Star Cut by Ömer",
            description: "Haarstudio nahe dem Hauptbahnhof. Herren, Damen und Kinder.",
            street: "Werner-Hilpert-Straße 17",
            postalCode: "34117",
            city: "Kassel",
            latitude: 51.31800,
            longitude: 9.48850,
            phone: "+49 561 9798123",
            imageURL: nil,
            imageName: "starcut-title",
            priceLevel: 2,
            averageRating: 4.6,
            reviewCount: 87,
            services: standardServices("a8"),
            openingHours: everyDayExceptSunday(from: 9, to: 20)
        ),

        Barbershop(
            id: id("99999999-9999-9999-9999-999999999999"),
            name: "Sino Friseurstudio",
            description: "Friseurstudio in der Innenstadt. Schnitt, Farbe und Typberatung.",
            street: "Kurt-Schumacher-Straße 31",
            postalCode: "34117",
            city: "Kassel",
            latitude: 51.32010,
            longitude: 9.49440,
            phone: nil,
            imageURL: nil,
            imageName: "sino-title",
            priceLevel: 2,
            averageRating: 4.5,
            reviewCount: 52,
            services: standardServices("a9"),
            openingHours: MockData.standardHours
        ),

        Barbershop(
            id: id("aaaaaaaa-0000-0000-0000-00000000000a"),
            name: "Hanan's Friseursalon",
            description: "Friseursalon an der Unteren Königsstraße.",
            street: "Untere Königsstraße 48",
            postalCode: "34117",
            city: "Kassel",
            latitude: 51.31680,
            longitude: 9.49520,
            phone: nil,
            imageURL: nil,
            imageName: "hanans-title",
            priceLevel: 1,
            averageRating: 4.3,
            reviewCount: 38,
            services: cheapServices("aa"),
            openingHours: MockData.standardHours
        ),

        Barbershop(
            id: id("bbbbbbbb-0000-0000-0000-00000000000b"),
            name: "Kerem Kirali – Hairstylist & Barber",
            description: "Hairstylist und Barber in der Innenstadt. Schnitt, Coloration und Typberatung.",
            street: "Friedrich-Ebert-Straße 53",
            postalCode: "34117",
            city: "Kassel",
            latitude: 51.31510,
            longitude: 9.48160,
            phone: "+49 561 7015040",
            imageURL: nil,
            imageName: "keremkirali-title",
            priceLevel: 3,
            averageRating: 4.9,
            reviewCount: 156,
            services: premiumServices("ab"),
            // Öffentlich standen nur Dienstag und Mittwoch — die
            // übrigen Tage sind angenommen.
            openingHours: [
                OpeningHour(weekday: 3, from: 10, to: 18),
                OpeningHour(weekday: 4, from: 10, to: 18),
                OpeningHour(weekday: 5, from: 10, to: 18),
                OpeningHour(weekday: 6, from: 10, to: 18),
                OpeningHour(weekday: 7, from: 9, to: 16)
            ]
        ),

        Barbershop(
            id: id("cccccccc-0000-0000-0000-00000000000c"),
            name: "Gentlemen's Barbershop",
            description: "Barbershop an der Wolfhager Straße. Bartgestaltung und Herrenschnitte.",
            street: "Wolfhager Straße 97",
            postalCode: "34127",
            city: "Kassel",
            latitude: 51.32470,
            longitude: 9.47380,
            phone: "+49 176 30609535",
            imageURL: nil,
            imageName: "gentlemens-title",
            priceLevel: 2,
            averageRating: 4.8,
            reviewCount: 71,
            services: standardServices("ac"),
            openingHours: weekdaysAndShorterSaturday(from: 9, to: 19, saturdayTo: 18)
        ),

        Barbershop(
            id: id("dddddddd-0000-0000-0000-00000000000d"),
            name: "Haarstudio New Style",
            description: "Haarstudio im Kasseler Osten. Herren, Damen und Kinder.",
            street: "Weserstraße 42",
            postalCode: "34125",
            city: "Kassel",
            latitude: 51.31820,
            longitude: 9.51080,
            phone: "+49 561 70299925",
            imageURL: nil,
            imageName: "newstyle-title",
            priceLevel: 1,
            averageRating: 4.2,
            reviewCount: 44,
            services: cheapServices("ad"),
            openingHours: MockData.standardHours
        ),

        Barbershop(
            id: id("eeeeeeee-0000-0000-0000-00000000000e"),
            name: "Friseur VIP 2",
            description: "Friseur mitten in der Treppenstraße, durchgehend bis 20 Uhr geöffnet.",
            street: "Treppenstraße 2",
            postalCode: "34117",
            city: "Kassel",
            latitude: 51.31502,
            longitude: 9.49496,
            phone: "+49 561 20193456",
            imageURL: nil,
            imageName: "friseurvip2-title",
            priceLevel: 1,
            averageRating: 4.4,
            reviewCount: 99,
            services: cheapServices("ae"),
            openingHours: everyDayExceptSunday(from: 9, to: 20)
        ),

        Barbershop(
            id: id("ffffffff-0000-0000-0000-00000000000f"),
            name: "Hair Star",
            description: "Barbershop am Wesertor. Herrenschnitt und Bartpflege.",
            street: "Kurt-Schumacher-Straße 15",
            postalCode: "34117",
            city: "Kassel",
            latitude: 51.31920,
            longitude: 9.49370,
            phone: "+49 561 13874",
            imageURL: nil,
            imageName: "hairstar-title",
            priceLevel: 1,
            averageRating: 4.5,
            reviewCount: 66,
            services: cheapServices("af"),
            openingHours: MockData.standardHours
        ),

        Barbershop(
            id: id("a0a0a0a0-0000-0000-0000-0000000000a0"),
            name: "Kasseler Frise",
            description: "Friseursalon an der Wolfsschlucht, samstags schon ab 8 Uhr.",
            street: "Wolfsschlucht 15",
            postalCode: "34117",
            city: "Kassel",
            latitude: 51.31430,
            longitude: 9.49240,
            phone: "+49 561 770407",
            imageURL: nil,
            imageName: "kasselerfrise-title",
            priceLevel: 2,
            averageRating: 4.6,
            reviewCount: 57,
            services: standardServices("b0"),
            // Mittwochs geschlossen — das steht so in den Verzeichnissen.
            openingHours: [
                OpeningHour(weekday: 2, from: 9, to: 18),
                OpeningHour(weekday: 3, from: 9, to: 18),
                OpeningHour(weekday: 5, from: 9, to: 18),
                OpeningHour(weekday: 6, from: 9, to: 18),
                OpeningHour(weekday: 7, from: 8, to: 16)
            ]
        )
    ]

    // MARK: - Öffnungszeiten

    /// Montag bis Samstag zu denselben Zeiten, Sonntag zu.
    private static func everyDayExceptSunday(from: Int, to: Int) -> [OpeningHour] {
        // Apples Zählung: 1 = Sonntag, 2 = Montag … 7 = Samstag.
        (2...7).map { OpeningHour(weekday: $0, from: from, to: to) }
    }

    /// Montag bis Freitag gleich, Samstag kürzer.
    private static func weekdaysAndShorterSaturday(
        from: Int,
        to: Int,
        saturdayTo: Int
    ) -> [OpeningHour] {
        (2...6).map { OpeningHour(weekday: $0, from: from, to: to) }
            + [OpeningHour(weekday: 7, from: from, to: saturdayTo)]
    }

    // MARK: - Leistungen

    // ⚠️ Alle Preise und Dauern hier sind PLATZHALTER. Kein Betrieb hat
    //    uns diese Werte genannt. Sie unterscheiden sich nur nach
    //    Preisniveau, damit die Filter und die Sortierung nach Preis
    //    etwas zu tun haben.
    //
    //    Drei Stufen statt einer Liste je Laden: Fünfzehn ausgedachte
    //    Preislisten wären fünfzehnmal dieselbe Erfindung — und jede
    //    einzelne müsste später von Hand ersetzt werden. So steht die
    //    Erfindung an genau einer Stelle.

    private static func cheapServices(_ prefix: String) -> [BarberService] {
        services(prefix, cut: 1600, beard: 1000, combo: 2400, fade: 1900)
    }

    private static func standardServices(_ prefix: String) -> [BarberService] {
        services(prefix, cut: 2400, beard: 1500, combo: 3500, fade: 2800)
    }

    private static func premiumServices(_ prefix: String) -> [BarberService] {
        services(prefix, cut: 4500, beard: 2800, combo: 6500, fade: 4900)
    }

    private static func services(
        _ prefix: String,
        cut: Int,
        beard: Int,
        combo: Int,
        fade: Int
    ) -> [BarberService] {
        [
            BarberService(id: serviceID(prefix, 1), name: "Herrenhaarschnitt",
                          durationMinutes: 30, priceCents: cut, category: .haircut),
            BarberService(id: serviceID(prefix, 2), name: "Bart trimmen",
                          durationMinutes: 20, priceCents: beard, category: .beard),
            BarberService(id: serviceID(prefix, 3), name: "Schnitt & Bart",
                          durationMinutes: 50, priceCents: combo, category: .hairAndBeard),
            BarberService(id: serviceID(prefix, 4), name: "Fade",
                          durationMinutes: 40, priceCents: fade, category: .skinFade)
        ]
    }

    // MARK: - Kennungen

    /// Feste Kennungen statt `UUID()`.
    ///
    /// Mit einer frisch erzeugten Kennung bekäme jeder Laden bei jedem
    /// App-Start eine andere. Favoriten und Buchungen ließen sich dann
    /// nicht mehr zuordnen — dieselbe Überlegung wie oben in
    /// `MockData`.
    private static func id(_ text: String) -> UUID {
        UUID(uuidString: text)!
    }

    /// Baut aus einem zweistelligen Kürzel und einer Nummer eine
    /// gültige, immer gleiche Kennung: "a6" + 3 wird zu
    /// "a6000000-0000-0000-0000-000000000003".
    private static func serviceID(_ prefix: String, _ number: Int) -> UUID {
        id(String(format: "%@000000-0000-0000-0000-%012d", prefix, number))
    }
}
