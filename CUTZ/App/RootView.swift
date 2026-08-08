import SwiftUI

/// Die Tab-Leiste unten — das Grundgerüst der App.
///
/// Nur drei Bereiche, und zwar genau die drei, die der Nutzungsablauf
/// braucht: entdecken, gemerkte Läden wiederfinden, Termine ansehen.
/// Entdecken steht in der Mitte und ist beim Start ausgewählt, weil
/// dort praktisch alles passiert.
///
/// Das Profil gehört bewusst NICHT hierher, sondern hinter den Knopf
/// oben rechts im Entdecken-Screen. In der Tab-Leiste steht, was man
/// ständig tut — Einstellungen gehören nicht dazu.
struct RootView: View {

    @Environment(AppModel.self) private var appModel

    /// Welcher Tab ist gewählt. Entdecken ist die Vorgabe.
    @State private var selection: Tab = .discover

    enum Tab {
        case favorites
        case discover
        case appointments
    }

    var body: some View {
        TabView(selection: $selection) {
            FavoritesScreen()
                .tabItem {
                    Label("Favoriten", systemImage: "heart")
                }
                .tag(Tab.favorites)

            DiscoverScreen()
                .tabItem {
                    Label("Entdecken", systemImage: "mappin.and.ellipse")
                }
                .tag(Tab.discover)

            BookingsScreen()
                .tabItem {
                    Label("Termine", systemImage: "calendar")
                }
                .tag(Tab.appointments)
        }
        // Cremeweiß statt Blau für den ausgewählten Tab — passend zu
        // `Theme.accent`, der Auswahlfarbe der ganzen App.
        .tint(Theme.accent)
        // Die App hat genau EIN Erscheinungsbild, unabhängig von der
        // iPhone-Einstellung. Ohne das würde `Theme.background` (fast
        // schwarz) im hellen Systemmodus neben plötzlich wieder hellen
        // Systemflächen (Listen, Sheets) stehen und nicht mehr zusammenpassen.
        .preferredColorScheme(.dark)
        // `.task` startet, sobald die View erscheint, und darf `await`
        // benutzen. Das ist der richtige Ort zum Nachladen von Daten.
        .task {
            await appModel.loadShops()
        }
    }
}

#Preview {
    RootView()
        .environment(AppModel())
}
