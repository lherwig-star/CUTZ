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

    var body: some View {
        ZStack(alignment: .top) {
            DiscoverMap(
                shops: visibleShops,
                selectedShopID: $selectedShopID,
                cameraPosition: $cameraPosition,
                onOpenShop: { shopForProfile = $0 },
                userLocation: appModel.location.userLocation?.coordinate
            )
            .ignoresSafeArea()

            BarberListSheet(
                shops: visibleShops,
                selectedShopID: $selectedShopID,
                detent: $detent,
                onSelectShop: { shopForProfile = $0 },
                onOpenFilter: { isFilterShown = true },
                onToggleAvailableNow: toggleAvailableNow,
                isAvailableNowActive: filter.onlyAvailableNow,
                activeFilterCount: filter.activeCount
            )

            DiscoverTopBar(
                onSearchTap: { isSearchShown = true },
                onProfileTap: { isAccountShown = true }
            )
            .padding(.top, 8)
        }

        // Ein Tipp auf einen Pin öffnet direkt das Profil — dasselbe
        // Ziel wie ein Tipp auf eine Zeile in der Liste. Beide Wege
        // führen zum selben Ergebnis, und man muss nicht wissen, welcher
        // der "richtige" ist.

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
                    shopForProfile = shop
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

        .task {
            appModel.location.requestPermission()
        }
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
