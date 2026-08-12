import SwiftUI

/// Die Tab-Leiste der Friseurseite.
///
/// Vier Bereiche. Die Reihenfolge folgt der Häufigkeit: "Übersicht"
/// steht vorn und ist beim Start ausgewählt, weil das der Bildschirm
/// ist, den man zwanzigmal am Tag kurz aufmacht (wer kommt als
/// Nächstes?). Ins Profil geht man vielleicht einmal im Monat.
///
/// ── Warum es früher fünf waren ────────────────────────────
///
/// Es gab zusätzlich "Kalender" und "Kunden". Der Kalender zeigte
/// denselben Tagesplan wie die Übersicht, nur bildschirmfüllend und
/// mit dem Knopf zum Sperren — man sah seine Termine also dreimal:
/// Übersicht, Kalender, Buchungen. Der Knopf steht jetzt in der
/// Übersicht unter dem Tagesplan, der Tab ist weg.
///
/// Die Kundenliste gibt es weiterhin, sie hängt jetzt aber im Profil
/// und auf einer Kachel in der Übersicht. Sie beantwortet keine Frage,
/// die während der Arbeit aufkommt.
///
/// Hell ist die ganze App, nicht nur dieser Teil — das steht einmal in
/// `CutzApp`. Früher stand es hier, weil die Kundenseite noch dem Gerät
/// folgte.
struct PartnerRootView: View {

    @Environment(AppModel.self) private var appModel

    /// Der Zustand der Friseurseite. Wird hier angelegt und nicht in
    /// `AppModel`, weil ihn nur dieser Teil der App braucht — ein Kunde
    /// soll die fremden Termine gar nicht erst laden.
    ///
    /// `@State` sorgt dafür, dass das Objekt nicht bei jedem
    /// Neuzeichnen neu entsteht.
    @State private var partnerModel: PartnerModel?

    @State private var selection: Tab = .overview

    enum Tab {
        case overview
        case bookings
        case stats
        case profile
    }

    var body: some View {
        // Solange das Modell noch nicht steht, zeigen wir eine
        // Ladeanzeige. Das dauert nur einen Zeichendurchgang — die
        // Alternative wäre, `AppModel` schon im `init` zu lesen, und
        // das geht in SwiftUI nicht sauber.
        if let partnerModel {
            tabs
                .environment(partnerModel)
                .task { await partnerModel.load() }
        } else {
            ProgressView()
                .onAppear {
                    partnerModel = PartnerModel(
                        repository: appModel.shopRepository,
                        partner: appModel.partner
                    )
                }
        }
    }

    private var tabs: some View {
        TabView(selection: $selection) {
            // Das `.tint` an jedem Tab holt für den Inhalt die Tinte
            // zurück — Lime endet an der Tab-Leiste. Ausführlich steht
            // das in `CustomerRootView`.
            PartnerOverviewScreen()
                .tint(Theme.textPrimary)
                .tabItem { Label("Übersicht", systemImage: "house") }
                .tag(Tab.overview)

            PartnerBookingsScreen()
                .tint(Theme.textPrimary)
                .tabItem { Label("Buchungen", systemImage: "checkmark.square") }
                .tag(Tab.bookings)

            PartnerStatsScreen()
                .tint(Theme.textPrimary)
                .tabItem { Label("Statistiken", systemImage: "chart.bar") }
                .tag(Tab.stats)

            PartnerProfileScreen()
                .tint(Theme.textPrimary)
                .tabItem { Label("Profil", systemImage: "person") }
                .tag(Tab.profile)
        }
        // Lime statt Systemblau für den ausgewählten Tab — dieselbe
        // Auswahlfarbe wie auf der Kundenseite.
        //
        // Das helle Erscheinungsbild selbst kommt nicht von hier:
        // `.preferredColorScheme(.light)` steht einmal in `CutzApp` und
        // gilt damit für die ganze App.
        .tint(Theme.accent)
    }
}

#Preview {
    PartnerRootView()
        .environment(AppModel())
}
