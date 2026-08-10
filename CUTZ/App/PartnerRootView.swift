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
/// Die Kundenliste gibt es weiterhin, sie hängt jetzt aber im Profil.
/// Sie beantwortet keine Frage, die während der Arbeit aufkommt.
///
/// ── Warum durchgehend dunkel ──────────────────────────────
///
/// Die Kundenseite folgt dem Gerät, diese hier nicht. Zwei Gründe:
///
/// Der offensichtliche ist, dass ein Tagesplan mit vielen farbigen
/// Zuständen auf dunklem Grund ruhiger wirkt — die Termine sollen
/// auffallen, nicht der Hintergrund.
///
/// Der wichtigere: Das Gerät liegt beim Friseur auf dem Tresen und
/// wird im Vorbeigehen angesehen, oft in einem Laden mit gedämpftem
/// Licht. Ein weißer Bildschirm blendet dabei.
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
                .preferredColorScheme(.dark)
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
            PartnerOverviewScreen()
                .tabItem { Label("Übersicht", systemImage: "house") }
                .tag(Tab.overview)

            PartnerBookingsScreen()
                .tabItem { Label("Buchungen", systemImage: "checkmark.square") }
                .tag(Tab.bookings)

            PartnerStatsScreen()
                .tabItem { Label("Statistiken", systemImage: "chart.bar") }
                .tag(Tab.stats)

            PartnerProfileScreen()
                .tabItem { Label("Profil", systemImage: "person") }
                .tag(Tab.profile)
        }
        // Cremeweiß statt Systemblau für den ausgewählten Tab — dieselbe
        // Auswahlfarbe wie auf der Kundenseite.
        .tint(Theme.accent)
        // Gilt für alles darunter, auch für Blätter, die sich von unten
        // schieben — deshalb hier oben und nicht je Screen einzeln.
        .preferredColorScheme(.dark)
    }
}

#Preview {
    PartnerRootView()
        .environment(AppModel())
}
