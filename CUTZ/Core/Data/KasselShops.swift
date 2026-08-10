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
/// **Platzhalter:** Beschreibung, Preise und Dauern. Diese Werte sind
/// marktüblich gewählt, damit sich die App vorführen lässt — sie
/// stammen NICHT von den Betrieben.
///
/// **Frei erfunden: die Teams und damit die Noten.** Erst standen hier
/// die Bewertungen, die in Branchenverzeichnissen und bei Google zu
/// finden waren. Die sind raus. Zwei Gründe:
///
/// Erstens gehören sie uns nicht — eine echte Note von einer fremden
/// Plattform in die eigene App zu schreiben, ist etwas anderes, als
/// eine Adresse nachzuschlagen.
///
/// Zweitens passten sie nicht zusammen: Oben stand eine Gesamtnote aus
/// fremder Quelle, darunter Barber ohne jede Note. Jetzt hat jeder
/// Barber eine erfundene Note, und die Gesamtnote des Ladens wird
/// daraus gerechnet (`TeamRating`). Beide Zahlen können sich damit
/// nicht mehr widersprechen — und man sieht, wie es später mit echten
/// Bewertungen aussehen wird.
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
            averageRating: TeamRating.average(of: holyTeam),
            reviewCount: TeamRating.reviewCount(of: holyTeam),
            services: cheapServices("a1"),
            openingHours: everyDayExceptSunday(from: 9, to: 19),
            employees: holyTeam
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
            averageRating: TeamRating.average(of: alisTeam),
            reviewCount: TeamRating.reviewCount(of: alisTeam),
            services: standardServices("a2"),
            openingHours: everyDayExceptSunday(from: 9, to: 19),
            employees: alisTeam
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
            averageRating: TeamRating.average(of: classicTeam),
            reviewCount: TeamRating.reviewCount(of: classicTeam),
            services: standardServices("a4"),
            openingHours: weekdaysAndShorterSaturday(from: 9, to: 19, saturdayTo: 18),
            employees: classicTeam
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
            averageRating: TeamRating.average(of: memosTeam),
            reviewCount: TeamRating.reviewCount(of: memosTeam),
            services: cheapServices("a5"),
            openingHours: everyDayExceptSunday(from: 9, to: 18),
            employees: memosTeam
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
            averageRating: TeamRating.average(of: cutTeam),
            reviewCount: TeamRating.reviewCount(of: cutTeam),
            services: cheapServices("a6"),
            openingHours: everyDayExceptSunday(from: 9, to: 19),
            employees: cutTeam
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
            averageRating: TeamRating.average(of: burhanTeam),
            reviewCount: TeamRating.reviewCount(of: burhanTeam),
            services: cheapServices("a7"),
            openingHours: everyDayExceptSunday(from: 9, to: 20),
            employees: burhanTeam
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
            averageRating: TeamRating.average(of: starcutTeam),
            reviewCount: TeamRating.reviewCount(of: starcutTeam),
            services: standardServices("a8"),
            openingHours: everyDayExceptSunday(from: 9, to: 20),
            employees: starcutTeam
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
            averageRating: TeamRating.average(of: sinoTeam),
            reviewCount: TeamRating.reviewCount(of: sinoTeam),
            services: standardServices("a9"),
            openingHours: MockData.standardHours,
            employees: sinoTeam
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
            averageRating: TeamRating.average(of: hanansTeam),
            reviewCount: TeamRating.reviewCount(of: hanansTeam),
            services: cheapServices("aa"),
            openingHours: MockData.standardHours,
            employees: hanansTeam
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
            averageRating: TeamRating.average(of: keremTeam),
            reviewCount: TeamRating.reviewCount(of: keremTeam),
            services: premiumServices("ab"),
            // Öffentlich standen nur Dienstag und Mittwoch — die
            // übrigen Tage sind angenommen.
            openingHours: [
                OpeningHour(weekday: 3, from: 10, to: 18),
                OpeningHour(weekday: 4, from: 10, to: 18),
                OpeningHour(weekday: 5, from: 10, to: 18),
                OpeningHour(weekday: 6, from: 10, to: 18),
                OpeningHour(weekday: 7, from: 9, to: 16)
            ],
            employees: keremTeam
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
            averageRating: TeamRating.average(of: gentlemensTeam),
            reviewCount: TeamRating.reviewCount(of: gentlemensTeam),
            services: standardServices("ac"),
            openingHours: weekdaysAndShorterSaturday(from: 9, to: 19, saturdayTo: 18),
            employees: gentlemensTeam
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
            averageRating: TeamRating.average(of: newstyleTeam),
            reviewCount: TeamRating.reviewCount(of: newstyleTeam),
            services: cheapServices("ad"),
            openingHours: MockData.standardHours,
            employees: newstyleTeam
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
            averageRating: TeamRating.average(of: friseurTeam),
            reviewCount: TeamRating.reviewCount(of: friseurTeam),
            services: cheapServices("ae"),
            openingHours: everyDayExceptSunday(from: 9, to: 20),
            employees: friseurTeam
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
            averageRating: TeamRating.average(of: hairTeam),
            reviewCount: TeamRating.reviewCount(of: hairTeam),
            services: cheapServices("af"),
            openingHours: MockData.standardHours,
            employees: hairTeam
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
            averageRating: TeamRating.average(of: kasselerTeam),
            reviewCount: TeamRating.reviewCount(of: kasselerTeam),
            services: standardServices("b0"),
            // Mittwochs geschlossen — das steht so in den Verzeichnissen.
            openingHours: [
                OpeningHour(weekday: 2, from: 9, to: 18),
                OpeningHour(weekday: 3, from: 9, to: 18),
                OpeningHour(weekday: 5, from: 9, to: 18),
                OpeningHour(weekday: 6, from: 9, to: 18),
                OpeningHour(weekday: 7, from: 8, to: 16)
            ],
            employees: kasselerTeam
        )
    ]

    // MARK: - Die Teams

    // ⚠️ Alle Namen, Noten und Bewertungszahlen hier sind ERFUNDEN.
    //    Wir wissen nicht, wer in diesen Läden arbeitet.
    //
    //    Sie stehen trotzdem drin, weil die Gesamtnote des Ladens aus
    //    ihnen abgeleitet wird (`TeamRating`): Beim Friseur sucht man
    //    sich die Person aus, nicht den Laden. Eine Note ohne Gesicht
    //    dahinter wäre für CUTZ die falsche Zahl.

    /// Erfunden — siehe Hinweis oben. Holy Snip Barbershop.
    private static let holyTeam: [BarberEmployee] = [
        barber("b1", 1, "Yusuf", rating: 4.7, reviews: 78,
                specialties: [.haircut, .skinFade]),
        barber("b1", 2, "Deniz", rating: 4.5, reviews: 41,
                specialties: [.beard, .hairAndBeard])
    ]

    /// Erfunden — siehe Hinweis oben. Ali's Barber Shop.
    private static let alisTeam: [BarberEmployee] = [
        barber("b2", 1, "Baran", rating: 4.8, reviews: 96,
                specialties: [.skinFade, .beard]),
        barber("b2", 2, "Emre", rating: 4.6, reviews: 54,
                specialties: [.haircut]),
        barber("b2", 3, "Timo", rating: 4.4, reviews: 22,
                specialties: [.haircut, .hairAndBeard])
    ]

    /// Erfunden — siehe Hinweis oben. Classic Gentle Barber.
    private static let classicTeam: [BarberEmployee] = [
        barber("b4", 1, "Murat", rating: 4.9, reviews: 52,
                specialties: [.haircut, .beard]),
        barber("b4", 2, "Kaan", rating: 4.6, reviews: 29,
                specialties: [.skinFade])
    ]

    /// Erfunden — siehe Hinweis oben. Memos Barbershop.
    private static let memosTeam: [BarberEmployee] = [
        barber("b5", 1, "Sinan", rating: 4.8, reviews: 71,
                specialties: [.skinFade, .haircut]),
        barber("b5", 2, "Jonas", rating: 4.5, reviews: 33,
                specialties: [.beard])
    ]

    /// Erfunden — siehe Hinweis oben. Cut Line Friseur.
    private static let cutTeam: [BarberEmployee] = [
        barber("b6", 1, "Hakan", rating: 4.6, reviews: 48,
                specialties: [.haircut]),
        barber("b6", 2, "Volkan", rating: 4.3, reviews: 26,
                specialties: [.beard, .hairAndBeard])
    ]

    /// Erfunden — siehe Hinweis oben. Haarstudio Burhan.
    private static let burhanTeam: [BarberEmployee] = [
        barber("b7", 1, "Serkan", rating: 4.5, reviews: 39,
                specialties: [.haircut, .skinFade]),
        barber("b7", 2, "Mehmet", rating: 4.2, reviews: 24,
                specialties: [.beard])
    ]

    /// Erfunden — siehe Hinweis oben. Haarstudio Star Cut by Ömer.
    private static let starcutTeam: [BarberEmployee] = [
        barber("b8", 1, "Tolga", rating: 4.7, reviews: 63,
                specialties: [.skinFade, .hairAndBeard]),
        barber("b8", 2, "Fatih", rating: 4.4, reviews: 31,
                specialties: [.haircut])
    ]

    /// Erfunden — siehe Hinweis oben. Sino Friseurstudio.
    private static let sinoTeam: [BarberEmployee] = [
        barber("b9", 1, "Lea", rating: 4.6, reviews: 34,
                specialties: [.haircut]),
        barber("b9", 2, "Nadja", rating: 4.3, reviews: 19,
                specialties: [.hairAndBeard])
    ]

    /// Erfunden — siehe Hinweis oben. Hanan's Friseursalon.
    private static let hanansTeam: [BarberEmployee] = [
        barber("ba", 1, "Rana", rating: 4.4, reviews: 27,
                specialties: [.haircut]),
        barber("ba", 2, "Amira", rating: 4.1, reviews: 14,
                specialties: [.hairAndBeard])
    ]

    /// Erfunden — siehe Hinweis oben. Kerem Kirali – Hairstylist & Barber.
    private static let keremTeam: [BarberEmployee] = [
        barber("bb", 1, "Selin", rating: 5.0, reviews: 84,
                specialties: [.haircut, .hairAndBeard]),
        barber("bb", 2, "Aylin", rating: 4.8, reviews: 47,
                specialties: [.haircut]),
        barber("bb", 3, "Devran", rating: 4.6, reviews: 25,
                specialties: [.skinFade, .beard])
    ]

    /// Erfunden — siehe Hinweis oben. Gentlemen's Barbershop.
    private static let gentlemensTeam: [BarberEmployee] = [
        barber("bc", 1, "Ardit", rating: 4.9, reviews: 46,
                specialties: [.beard, .skinFade]),
        barber("bc", 2, "Faton", rating: 4.7, reviews: 28,
                specialties: [.haircut])
    ]

    /// Erfunden — siehe Hinweis oben. Haarstudio New Style.
    private static let newstyleTeam: [BarberEmployee] = [
        barber("bd", 1, "Kemal", rating: 4.3, reviews: 31,
                specialties: [.haircut]),
        barber("bd", 2, "Onur", rating: 4.0, reviews: 17,
                specialties: [.beard])
    ]

    /// Erfunden — siehe Hinweis oben. Friseur VIP 2.
    private static let friseurTeam: [BarberEmployee] = [
        barber("be", 1, "Hasan", rating: 4.5, reviews: 62,
                specialties: [.haircut, .skinFade]),
        barber("be", 2, "Cem", rating: 4.2, reviews: 38,
                specialties: [.beard])
    ]

    /// Erfunden — siehe Hinweis oben. Hair Star.
    private static let hairTeam: [BarberEmployee] = [
        barber("bf", 1, "Ferhat", rating: 4.6, reviews: 44,
                specialties: [.skinFade]),
        barber("bf", 2, "Berat", rating: 4.3, reviews: 23,
                specialties: [.haircut, .beard])
    ]

    /// Erfunden — siehe Hinweis oben. Kasseler Frise.
    private static let kasselerTeam: [BarberEmployee] = [
        barber("c0", 1, "Sabine", rating: 4.7, reviews: 36,
                specialties: [.haircut]),
        barber("c0", 2, "Thomas", rating: 4.4, reviews: 21,
                specialties: [.hairAndBeard])
    ]

    /// Ein erfundener Barber. Die Kennung entsteht wie bei den
    /// Leistungen aus Kürzel und Nummer, damit sie über Neustarts
    /// hinweg dieselbe bleibt.
    private static func barber(
        _ prefix: String,
        _ number: Int,
        _ name: String,
        rating: Double,
        reviews: Int,
        specialties: [ServiceCategory]
    ) -> BarberEmployee {
        BarberEmployee(
            id: serviceID(prefix, number),
            name: name,
            rating: rating,
            reviewCount: reviews,
            specialties: specialties
        )
    }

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
