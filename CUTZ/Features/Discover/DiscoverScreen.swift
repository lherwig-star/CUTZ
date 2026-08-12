import SwiftUI
import MapKit

/// Der wichtigste Screen der App: Karte, Suchleiste, hochziehbare Liste.
///
/// Hier startet die App. Alles, was ein Nutzer für die Entscheidung
/// braucht — wo, wie gut, wie teuer, wann frei — ist auf diesem einen
/// Bildschirm erreichbar, ohne vorher irgendetwas anzutippen.
struct DiscoverScreen: View {

    @Environment(AppModel.self) private var appModel

    @State private var selectedShopID: UUID?
    @State private var detent: SheetDetent = .collapsed
    @State private var cameraPosition: MapCameraPosition = .kassel

    @State private var filter: BarberFilter = .none

    @State private var isFilterShown = false
    @State private var isSearchShown = false
    @State private var isAccountShown = false

    /// Der Shop, dessen Profil geöffnet ist.
    @State private var shopForProfile: Barbershop?

    /// Der Shop, dessen Vorschau unten über der Karte liegt.
    ///
    /// Bewusst getrennt von `selectedShopID`: Die Auswahl färbt die
    /// Nadel und hebt die Zeile in der Liste hervor, die Vorschau ist
    /// die Fläche darüber. Beim Schließen soll beides weg sein —
    /// darum kümmert sich `closePreview`.
    @State private var previewShop: Barbershop?

    var body: some View {
        ZStack(alignment: .top) {
            DiscoverMap(
                shops: visibleShops,
                selectedShopID: $selectedShopID,
                cameraPosition: $cameraPosition,
                onTapPin: showPreview,
                userLocation: appModel.location.userLocation?.coordinate
            )
            .ignoresSafeArea()

            BarberListSheet(
                shops: visibleShops,
                selectedShopID: $selectedShopID,
                detent: $detent,
                onSelectShop: openProfile,
                onOpenFilter: { isFilterShown = true },
                onToggleAvailableNow: toggleAvailableNow,
                isAvailableNowActive: filter.onlyAvailableNow,
                activeFilterCount: filter.activeCount
            )

            // Nach der Liste im ZStack und damit darüber gezeichnet.
            // Überdecken kann sie sich nicht: Beim Antippen eines Pins
            // klappt die Liste zu (siehe `showPreview`).
            preview

            DiscoverTopBar(
                onSearchTap: { isSearchShown = true },
                onProfileTap: { isAccountShown = true }
            )
            .padding(.top, 8)
        }

        // Zwei Wege, ein Ziel — aber unterschiedlich lang:
        //
        // Ein Tipp auf eine ZEILE der Liste öffnet das Profil sofort.
        // Dort steht die Karte des Ladens schon vor Augen, eine Vorschau
        // davon wäre dasselbe Bild noch einmal.
        //
        // Ein Tipp auf eine NADEL zeigt erst die Vorschau. Auf der Karte
        // sieht man nur einen Punkt, und ein Punkt sagt nicht, ob der
        // Laden infrage kommt.

        .sheet(isPresented: $isFilterShown) {
            FilterSheet(filter: $filter, resultCount: countResults)
        }
        // Die Suche bekommt dieselbe Liste wie die Karte und dieselben
        // Filter — nicht eine eigene Kopie davon. Was man dort
        // einstellt, gilt hier weiter.
        .sheet(isPresented: $isSearchShown) {
            SearchScreen(
                shops: visibleShops,
                filter: $filter,
                resultCount: countResults,
                onSelectShop: { shop in
                    isSearchShown = false
                    openProfile(shop)
                }
            )
        }
        .sheet(isPresented: $isAccountShown) {
            AccountScreen()
        }
        .sheet(item: $shopForProfile) { shop in
            NavigationStack {
                ShopProfileScreen(shop: shop)
            }
        }

        // Zieht jemand die Liste auf, geht es ihm um die Liste — dann ist
        // die Vorschau im Weg und verschwindet. Die Auswahl bleibt
        // absichtlich stehen: Der angetippte Laden ist in der Liste
        // hervorgehoben, man findet ihn also wieder.
        .onChange(of: detent) { _, neu in
            if neu == .expanded {
                withAnimation(.snappy) { previewShop = nil }
            }
        }

        .task {
            appModel.location.requestPermission()
        }
    }

    // MARK: - Vorschau

    /// Die Vorschau über der zugeklappten Liste.
    ///
    /// `if let` statt `.opacity(0)`: Ohne Auswahl gibt es die Fläche gar
    /// nicht, sie kann also auch keine Tipper abfangen, die der Karte
    /// gelten.
    @ViewBuilder
    private var preview: some View {
        if let previewShop {
            BarberPreviewCard(
                shop: previewShop,
                distanceInMeters: appModel.distance(to: previewShop),
                nextSlot: appModel.nextSlots[previewShop.id],
                onOpen: { shopForProfile = previewShop },
                onClose: closePreview
            )
            // Die Reihenfolge der drei Zeilen ist wichtig:
            //
            //  1. Der Abstand gehört an die Karte selbst. Käme er nach
            //     dem Rahmen, würde er auf die volle Bildschirmhöhe
            //     draufgerechnet, und die Vorschau schöbe sich nach oben
            //     aus dem Bild.
            //  2. Der Rahmen füllt den Bildschirm und drückt die Karte
            //     nach unten. Die leere Fläche darüber fängt keine
            //     Tipper ab — sie hat keinen Inhalt, also gehen Tipper
            //     dort weiter an die Landkarte.
            //  3. `ignoresSafeArea` zieht die Unterkante bis zum echten
            //     Bildrand. Erst dadurch zählt der Abstand von dort aus,
            //     und genau darauf beziehen sich die Höhen der Liste.
            .padding(.bottom, previewBottomInset)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea(edges: .bottom)
            // Von unten herein, wie ein Blatt. Sichtbar wird das nur mit
            // `withAnimation` an der Stelle, die `previewShop` setzt.
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }

    /// Wie weit die Vorschau über dem unteren Bildrand sitzt.
    ///
    /// Die zugeklappte Liste belegt dort einen festen Streifen: die
    /// Bedienleiste mit "Sofort" und "Filter" plus den Platz für die
    /// Tab-Leiste. Die Vorschau legt sich genau darüber, damit beide
    /// Knöpfe erreichbar bleiben.
    ///
    /// `height(in: 0)` sieht seltsam aus, ist aber richtig: Zugeklappt
    /// ist die Höhe ein fester Wert und hängt nicht von der
    /// Bildschirmhöhe ab. So steht die Zahl weiterhin nur an einer
    /// Stelle — bei `SheetDetent`.
    private var previewBottomInset: CGFloat {
        SheetDetent.collapsed.height(in: 0) + 8
    }

    /// Ein Tipp auf eine Kartennadel.
    ///
    /// Die Liste klappt dabei zu. Sonst läge sie aufgeklappt über der
    /// Vorschau, und es sähe aus, als hätte das Antippen nichts getan.
    private func showPreview(for shop: Barbershop) {
        withAnimation(.snappy) {
            previewShop = shop
            detent = .collapsed
        }
    }

    private func closePreview() {
        withAnimation(.snappy) {
            previewShop = nil
            selectedShopID = nil
        }
    }

    /// Öffnet das Profil ohne Zwischenstufe — für die Liste und die Suche.
    ///
    /// Eine offene Vorschau wird dabei weggeräumt: Sie zeigte einen
    /// anderen Laden, und käme man vom Profil zurück, stünde unten noch
    /// der Vorgänger.
    private func openProfile(_ shop: Barbershop) {
        previewShop = nil
        shopForProfile = shop
    }

    // MARK: - Daten

    /// Entfernungen als Nachschlagetabelle.
    ///
    /// Wird einmal gebaut statt in der Filterfunktion pro Shop neu
    /// berechnet — und hält die Filterlogik frei von `LocationManager`,
    /// sodass sie ohne Standort testbar bleibt.
    private var distances: [UUID: Double] {
        var result: [UUID: Double] = [:]
        for shop in appModel.shops {
            if let meters = appModel.distance(to: shop) {
                result[shop.id] = meters
            }
        }
        return result
    }

    private var visibleShops: [Barbershop] {
        BarberFiltering.apply(
            to: appModel.shops,
            filter: filter,
            nextSlots: appModel.nextSlots,
            distances: distances
        )
    }

    /// Schaltet den Sofort-Filter um.
    ///
    /// Die Liste klappt dabei auf, sonst sieht man nur eine einzige
    /// Karte und weiß nicht, ob der Filter überhaupt etwas gebracht hat.
    private func toggleAvailableNow() {
        withAnimation(.snappy) {
            filter.onlyAvailableNow.toggle()
            if filter.onlyAvailableNow {
                detent = .expanded
            }
        }
    }

    /// Wie viele Shops eine bestimmte Filtereinstellung übrig ließe.
    /// Das Filter-Sheet zeigt die Zahl schon vor dem Bestätigen an.
    private func countResults(_ candidate: BarberFilter) -> Int {
        BarberFiltering.apply(
            to: appModel.shops,
            filter: candidate,
            nextSlots: appModel.nextSlots,
            distances: distances
        ).count
    }
}

#Preview {
    DiscoverScreen()
        .environment(AppModel())
}
