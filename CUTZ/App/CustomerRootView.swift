import SwiftUI

/// Die Tab-Leiste der Kundenseite.
///
/// Nur drei Bereiche, und zwar genau die drei, die der Nutzungsablauf
/// braucht: entdecken, gemerkte Läden wiederfinden, Termine ansehen.
/// Entdecken steht in der Mitte und ist beim Start ausgewählt, weil
/// dort praktisch alles passiert.
///
/// Das Profil gehört bewusst NICHT hierher, sondern hinter den Knopf
/// oben rechts im Entdecken-Screen. In der Tab-Leiste steht, was man
/// ständig tut — Einstellungen gehören nicht dazu.
///
/// Hieß früher `RootView`. Den Namen trägt jetzt die Weiche, die
/// zwischen Kunden- und Friseurseite entscheidet.
struct CustomerRootView: View {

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
            // ── Warum an jedem Tab noch einmal `.tint` steht ───
            //
            // `.tint` unten färbt den ausgewählten Tab Lime — so wie im
            // Entwurf. Es gilt aber für ALLES darunter, also auch für
            // „Speichern" in einer Navigationsleiste oder „Behalten" in
            // einer Meldung. Und Lime auf Weiß kann man nicht lesen.
            //
            // Deshalb bekommt der Inhalt jedes Tabs die Tinte zurück.
            // Zwei Zeilen mehr, dafür ist die Grenze sichtbar: Lime
            // endet an der Tab-Leiste.
            FavoritesScreen()
                .tint(Theme.textPrimary)
                .tabItem {
                    Label("Favoriten", systemImage: "heart")
                }
                .tag(Tab.favorites)

            DiscoverScreen()
                .tint(Theme.textPrimary)
                .tabItem {
                    Label("Entdecken", systemImage: "mappin.and.ellipse")
                }
                .tag(Tab.discover)

            BookingsScreen()
                .tint(Theme.textPrimary)
                .tabItem {
                    Label("Termine", systemImage: "calendar")
                }
                .tag(Tab.appointments)
        }
        // Lime statt Blau für den ausgewählten Tab — passend zu
        // `Theme.accent`, der Auswahlfarbe der ganzen App.
        //
        // Wie das aussieht, entscheidet iOS und nicht wir: Auf iOS 26
        // legt die Tab-Leiste eine Lime-Kapsel hinter den gewählten Tab
        // und setzt Symbol und Text automatisch dunkel darauf — genau
        // das Bild aus dem Entwurf. Auf iOS 18 gibt es die Kapsel nicht,
        // dort wird nur das Symbol Lime eingefärbt und ist auf der
        // hellen Leiste blass. Wem das auffällt: `Theme.textPrimary`
        // hier einsetzen, dann ist der gewählte Tab schwarz.
        .tint(Theme.accent)
        // `.task` startet, sobald die View erscheint, und darf `await`
        // benutzen. Das ist der richtige Ort zum Nachladen von Daten.
        .task {
            await appModel.loadShops()
        }
    }
}

#Preview {
    CustomerRootView()
        .environment(AppModel())
}
