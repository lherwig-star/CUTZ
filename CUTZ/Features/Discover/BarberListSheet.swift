import SwiftUI

/// Wie weit die Liste hochgezogen ist.
///
/// Bewusst nur ZWEI Stufen: unten oder ganz oben. Eine mittlere Stufe
/// gab es anfangs, sie fühlte sich aber unentschieden an — man landete
/// beim Ziehen ständig dort, obwohl man entweder die Karte sehen oder
/// die Liste lesen wollte. Zwei klare Zustände sind schneller zu
/// bedienen als drei ungefähre.
enum SheetDetent: CaseIterable {

    case collapsed
    case expanded

    /// Höhe in Punkten, abhängig von der verfügbaren Höhe.
    ///
    /// Unten bleibt genau eine Karte sichtbar. Das ist Absicht: Tippt
    /// man auf der Karte einen Pin an, sieht man den Shop sofort —
    /// ohne dass die Liste die Karte verdeckt.
    ///
    /// Höhe des Streifens am unteren Rand, auf dem die Tab-Leiste liegt.
    ///
    /// iOS zeigt die Tab-Leiste als schwebende Kapsel ÜBER dem Inhalt.
    /// Sie gehört damit nicht zum Layout, gegen das man ausrichten
    /// könnte — man muss ihren Platz von Hand freihalten.
    /// Frühere Werte waren 96 und 100 — dabei stand zwischen der
    /// Bedienleiste und der Tab-Leiste eine auffällig leere Fläche, die
    /// nichts tat, aber Karte verdeckte. 72 lässt genug Luft, dass sich
    /// beides nicht berührt, verschenkt aber keinen Platz mehr.
    static let tabBarInset: CGFloat = 72

    /// Abstand, den das Sheet oben zur Suchleiste hält.
    ///
    /// Die Suchleiste schwebt über der Karte. Ohne diesen Abstand schob
    /// sich das aufgeklappte Sheet darunter und die Knopfreihe
    /// verschwand hinter dem Suchfeld.
    static let topInset: CGFloat = 132

    /// Die sichtbare Höhe des INHALTS — ohne den Streifen, auf dem die
    /// Tab-Leiste liegt.
    ///
    /// Zugeklappt bleibt genau die Bedienleiste stehen: Pfeil (10 + 14),
    /// Abstand (8), Knopfreihe (34), Abschluss (15). Macht 81 — keine
    /// einzige Barber-Karte mehr.
    ///
    /// Das war vorher anders: Es blieb bewusst eine Karte sichtbar, damit
    /// ein angetippter Kartenpin sofort etwas anzeigt. In der Anwendung
    /// überwog aber der Nachteil — man bekam die Liste nie ganz weg.
    /// Die Bedienelemente bleiben trotzdem stehen: "Sofort" ist der Knopf
    /// für den spontanen Fall und darf nicht hinter einer Geste liegen.
    func contentHeight(in total: CGFloat) -> CGFloat {
        switch self {
        case .collapsed: return 81
        case .expanded:  return max(total - Self.topInset - Self.tabBarInset, 0)
        }
    }

    /// Die Höhe der dunklen Fläche.
    ///
    /// Immer der Inhalt PLUS der Tab-Leisten-Streifen: Die Fläche reicht
    /// dadurch bis zum unteren Bildrand und die Liste verschwindet hinter
    /// der Tab-Leiste, statt darüber abzubrechen. Ohne das blieb zwischen
    /// Bedienleiste und Tab-Leiste ein Streifen Landkarte stehen — das
    /// sah aus, als hinge die Leiste in der Luft.
    func height(in total: CGFloat) -> CGFloat {
        contentHeight(in: total) + Self.tabBarInset
    }

    /// Die jeweils andere Stufe — fürs Antippen des Griffs.
    var toggled: SheetDetent {
        self == .collapsed ? .expanded : .collapsed
    }
}

/// Die von unten hochziehbare Barber-Liste über der Karte.
///
/// Warum selbst gebaut und nicht Apples `.sheet` mit `presentationDetents`?
/// Ein dauerhaft geöffnetes Sheet legt sich in iOS über die GESAMTE App —
/// beim Wechsel in einen anderen Tab bliebe es sichtbar. Als Overlay
/// innerhalb des Screens gehört es dagegen sauber zu Entdecken.
///
/// Bewusste Vereinfachung: Gezogen wird nur am Griff oben, nicht an der
/// Liste selbst. Beides zu koppeln (Apple-Maps-Verhalten) ist berüchtigt
/// fehleranfällig — man scrollt dann versehentlich das Sheet zu, wenn man
/// eigentlich die Liste bewegen wollte. Am Griff ziehen ist eindeutig.
struct BarberListSheet: View {

    let shops: [Barbershop]

    /// Der aktuell auf der Karte ausgewählte Shop.
    @Binding var selectedShopID: UUID?

    @Binding var detent: SheetDetent

    let onSelectShop: (Barbershop) -> Void
    let onOpenFilter: () -> Void

    /// Schaltet "jetzt sofort verfügbar" um.
    let onToggleAvailableNow: () -> Void

    /// Ist der Sofort-Filter gerade an?
    var isAvailableNowActive = false

    /// Wie viele Filter aktiv sind — für das Zahlenabzeichen am Knopf.
    var activeFilterCount: Int = 0

    @Environment(AppModel.self) private var appModel

    /// Verschiebung während des Ziehens. 0, sobald losgelassen wurde.
    @State private var dragOffset: CGFloat = 0

    /// Kurzschreibweise — die Werte stehen bei `SheetDetent`, weil die
    /// Höhenberechnung dort liegt.
    static let tabBarInset = SheetDetent.tabBarInset

    var body: some View {
        GeometryReader { geometry in
            let totalHeight = geometry.size.height
            let targetHeight = detent.height(in: totalHeight)

            // Minus, weil Ziehen nach oben eine negative Verschiebung
            // ergibt, die Liste dabei aber größer werden soll.
            let currentHeight = clamp(
                targetHeight - dragOffset,
                min: SheetDetent.collapsed.height(in: totalHeight),
                max: SheetDetent.expanded.height(in: totalHeight)
            )

            VStack(spacing: 0) {
                Spacer(minLength: 0)

                VStack(spacing: 0) {
                    grabber(totalHeight: totalHeight)
                    list
                }
                // Zwei Höhen: Die innere begrenzt, wie viel Liste zu
                // sehen ist — sie endet über der Tab-Leiste, deshalb
                // bricht dort sauber ab. Die äußere ist die dunkle
                // Fläche; sie läuft bis zum Bildrand durch, damit
                // darunter kein Streifen Landkarte hervorschaut.
                .frame(height: max(currentHeight - Self.tabBarInset, 0))
                // Hier abschneiden, nicht erst außen.
                //
                // `.frame(…)` begrenzt nur den Platz, den die View
                // beansprucht — der Inhalt darf trotzdem darüber
                // hinausragen. Lag das `.clipped()` erst hinter dem
                // äußeren Rahmen, wurde auch erst dort geschnitten, und
                // die erste Barber-Karte schaute unter der Bedienleiste
                // hervor. Das fiel lange nicht auf, weil die Tab-Leiste
                // sie zufällig genau verdeckte.
                .clipped()
                .frame(height: currentHeight, alignment: .top)
                // Glänzendes Schwarz statt mattiertem Glas.
                //
                // Das Glas nahm die graue Landkarte darunter auf und
                // wirkte dadurch selbst grau — die Liste sah aus wie ein
                // Stück Karte statt wie eine Fläche, auf der man etwas
                // antippt. Der Verlauf ist oben eine Spur heller als
                // unten und gibt der Fläche Tiefe, ohne sie aufzuhellen.
                .background(
                    Theme.glossyPanel,
                    in: UnevenRoundedRectangle(
                        topLeadingRadius: 22,
                        topTrailingRadius: 22
                    )
                )
                // Feine helle Kante an der Oberseite — die Abrisskante
                // zwischen Karte und Panel, sonst verlaufen beide
                // ineinander.
                .overlay {
                    UnevenRoundedRectangle(topLeadingRadius: 22, topTrailingRadius: 22)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.45), radius: 14, y: -3)
            }
        }
        .ignoresSafeArea(edges: .bottom)
    }

    // MARK: - Griff und Kopfzeile

    private func grabber(totalHeight: CGFloat) -> some View {
        VStack(spacing: 8) {
            // Ein Pfeil statt des üblichen Striches. Der Strich sagt nur
            // "hier kann man ziehen", der Pfeil sagt zusätzlich, wohin —
            // und er dreht sich um, sobald die Liste offen ist.
            Image(systemName: "chevron.up")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.textSecondary)
                .rotationEffect(.degrees(detent == .expanded ? 180 : 0))
                .animation(.snappy, value: detent)
                .padding(.top, 10)

            HStack(spacing: 8) {
                Text("\(shops.count) Barber")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(1)

                Spacer(minLength: 0)

                availableNowButton
                filterButton
            }
            .padding(.horizontal, 16)
            // Muss zur Höhe in `SheetDetent.collapsed` passen: zusammen
            // mit Pfeil und Knopfreihe ergibt das genau die Leiste. Ist
            // der Abstand kleiner, schaut die Oberkante der ersten Karte
            // darunter hervor.
            .padding(.bottom, 13)
        }
        // Der gesamte Kopfbereich ist die Ziehfläche — nicht nur der
        // schmale Strich, den träfe man kaum.
        .contentShape(Rectangle())
        .gesture(dragGesture(totalHeight: totalHeight))
        .onTapGesture {
            // Antippen klappt auf oder zu. Praktisch, wenn man nicht
            // ziehen mag.
            withAnimation(.snappy) {
                detent = detent.toggled
            }
        }
    }

    /// "Sofort" — der Knopf für den spontanen Fall.
    ///
    /// Steht bewusst NEBEN dem Filter und nicht darin: Wer jetzt gerade
    /// einen Haarschnitt braucht, soll mit einem Antippen die Liste auf
    /// das eingrenzen, was in den nächsten zwei Stunden geht. Genau
    /// dafür ist die App da.
    private var availableNowButton: some View {
        Button(action: onToggleAvailableNow) {
            HStack(spacing: 5) {
                Image(systemName: "bolt.fill")
                Text("Sofort")
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(availableNowBackground, in: Capsule())
            .foregroundStyle(availableNowForeground)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Nur sofort verfügbare Termine")
        .accessibilityAddTraits(isAvailableNowActive ? .isSelected : [])
    }

    private var availableNowBackground: Color {
        // `surfaceElevated`, nicht `surface`: Die Knöpfe liegen AUF dem
        // schwarzen Panel und müssen sich davon abheben, sonst sieht man
        // nicht mehr, dass man sie antippen kann.
        isAvailableNowActive ? .green : Theme.surfaceElevated
    }

    private var availableNowForeground: Color {
        isAvailableNowActive ? .white : Theme.textPrimary
    }

    private var filterButton: some View {
        Button(action: onOpenFilter) {
            HStack(spacing: 5) {
                Image(systemName: "slider.horizontal.3")
                Text("Filter")
                if activeFilterCount > 0 {
                    Text("\(activeFilterCount)")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundStyle(Theme.accentForeground)
                        .frame(width: 18, height: 18)
                        .background(Theme.accent, in: Circle())
                }
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Theme.surfaceElevated, in: Capsule())
            .foregroundStyle(Theme.textPrimary)
        }
        .buttonStyle(.plain)
    }

    private func dragGesture(totalHeight: CGFloat) -> some Gesture {
        DragGesture()
            .onChanged { value in
                dragOffset = value.translation.height
            }
            .onEnded { value in
                let released = detent.height(in: totalHeight) - value.translation.height
                withAnimation(.snappy) {
                    detent = Self.nearestDetent(to: released, in: totalHeight)
                    dragOffset = 0
                }
            }
    }

    /// Sucht die Raststufe, die der losgelassenen Höhe am nächsten liegt.
    static func nearestDetent(to height: CGFloat, in total: CGFloat) -> SheetDetent {
        var best = SheetDetent.collapsed
        var smallestGap = CGFloat.greatestFiniteMagnitude

        for candidate in SheetDetent.allCases {
            let gap = abs(candidate.height(in: total) - height)
            if gap < smallestGap {
                smallestGap = gap
                best = candidate
            }
        }
        return best
    }

    // MARK: - Die Liste

    private var list: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                if shops.isEmpty {
                    emptyState
                } else {
                    ForEach(shops) { shop in
                        BarberListRow(
                            shop: shop,
                            isHighlighted: selectedShopID == shop.id,
                            onTap: { onSelectShop(shop) }
                        )
                        .id(shop.id)
                    }
                }
            }
            .padding(.horizontal, 16)
            // Kleiner Puffer nach oben: Er stellt sicher, dass im
            // zugeklappten Zustand wirklich NICHTS von der ersten Karte
            // zu sehen ist, auch wenn die Kopfzeile je nach
            // Schriftgröße ein, zwei Punkte höher ausfällt als
            // gerechnet. Aufgeklappt ist es einfach der Abstand zur
            // Kopfzeile.
            .padding(.top, 10)
            .padding(.bottom, 12)
        }
        .scrollIndicators(.hidden)
    }

    /// Der Hinweis, wenn kein Barber übrig bleibt.
    ///
    /// Die Farben stehen hier ausdrücklich als `Theme`-Werte und nicht
    /// als `.secondary`. Grund: Seit das Panel auf mattiertem Glas liegt,
    /// rechnet SwiftUI abgestufte Farben wie `.secondary` gegen den
    /// Untergrund (Vibrancy). Auf dieser dunklen, kontrastarmen Fläche
    /// blieb davon nichts übrig — der Hinweis war schlicht unsichtbar,
    /// und bei aktivem "Sofort"-Filter stand man vor einer leeren Liste
    /// ohne jede Erklärung. Feste Farben umgehen die Verrechnung.
    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: emptyStateSymbol)
                .font(.title)
                .foregroundStyle(Theme.textSecondary)
            Text(emptyStateText)
                .font(.subheadline)
                .foregroundStyle(Theme.textPrimary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 40)
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
    }

    private var emptyStateSymbol: String {
        isAvailableNowActive ? "bolt.slash" : "magnifyingglass"
    }

    /// Beim Sofort-Filter ist die leere Liste der häufige Fall — abends
    /// oder sonntags ist eben nichts mehr frei. Dann muss dastehen,
    /// woran es liegt, sonst wirkt die App kaputt.
    private var emptyStateText: String {
        isAvailableNowActive
            ? AppText.string("Gerade ist nirgendwo kurzfristig etwas frei. Schalte „Sofort“ aus, um spätere Termine zu sehen.")
            : AppText.string("Kein Barber passt zu deinen Filtern.")
    }

    private func clamp(_ value: CGFloat, min lower: CGFloat, max upper: CGFloat) -> CGFloat {
        Swift.min(Swift.max(value, lower), upper)
    }
}

/// Eine Zeile in der Liste.
///
/// Als eigener Baustein und nicht direkt im `ForEach` — verschachtelte
/// Views mit Bedingungen darin treiben Swifts Typprüfung stark hoch,
/// und die Bauzeit war schon einmal von vier auf über zwanzig Minuten
/// gestiegen. Kleine Bausteine halten sie niedrig und sind nebenbei
/// leichter zu lesen.
private struct BarberListRow: View {

    let shop: Barbershop
    /// Ist dieser Shop gerade auf der Karte ausgewählt?
    let isHighlighted: Bool
    let onTap: () -> Void

    @Environment(AppModel.self) private var appModel

    var body: some View {
        Button(action: onTap) {
            BarberCard(
                shop: shop,
                distanceInMeters: appModel.distance(to: shop),
                nextSlot: appModel.nextSlots[shop.id]
            )
            .overlay {
                // Der auf der Karte gewählte Shop wird auch in der Liste
                // hervorgehoben, damit klar ist, dass beides zusammengehört.
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(borderColor, lineWidth: 2)
            }
        }
        .buttonStyle(.plain)
    }

    /// Durchsichtig statt gar kein Rahmen — so ist es ein einziger
    /// Ausdruck ohne Bedingung im View-Aufbau.
    private var borderColor: Color {
        isHighlighted ? Theme.accent : Color.clear
    }
}
