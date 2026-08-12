import SwiftUI
import MapKit

/// Die Karte im Entdecken-Screen.
///
/// Nur die Karte samt Pins — Suchleiste und Liste liegen darüber und
/// werden in `DiscoverScreen` zusammengesetzt. So bleibt jede Datei
/// überschaubar.
struct DiscoverMap: View {

    let shops: [Barbershop]

    /// Welcher Pin ist gerade ausgewählt? Kommt von außen, weil die
    /// Liste darunter dieselbe Auswahl anzeigt.
    @Binding var selectedShopID: UUID?

    @Binding var cameraPosition: MapCameraPosition

    /// Wird beim Antippen eines Pins aufgerufen. `DiscoverScreen` zeigt
    /// daraufhin die Vorschau des Ladens.
    ///
    /// Zuerst setzte ein Tipp nur die Auswahl. Solange unten noch eine
    /// Barber-Karte sichtbar war, reichte das — man sah den Shop sofort
    /// darunter. Seit die Liste ganz zuklappt, passierte beim Antippen
    /// aber sichtbar gar nichts mehr, und damit war die Karte nutzlos:
    /// Genau dafür ist sie ja da, dass man von einem Ort zum Barber kommt.
    ///
    /// Danach öffnete ein Tipp sofort das ganze Profil. Das war ein zu
    /// harter Schnitt — Begründung bei `BarberPreviewCard`.
    ///
    /// Die Karte selbst entscheidet das nicht: Sie meldet nur, dass
    /// jemand einen Pin angetippt hat. Was daraufhin passiert, steht in
    /// `DiscoverScreen`.
    let onTapPin: (Barbershop) -> Void

    /// Der eigene Standort, falls freigegeben.
    ///
    /// Wird gebraucht, um den blauen Punkt an der richtigen Stelle ÜBER
    /// die Karte zu legen — siehe `userDot`.
    var userLocation: CLLocationCoordinate2D?

    /// Zählt bei jeder Kamerabewegung hoch.
    ///
    /// Der Wert selbst ist bedeutungslos. Er ist nur der Anlass für
    /// SwiftUI, den blauen Punkt neu zu zeichnen: Der liegt über der
    /// Karte und muss seine Bildschirmposition neu ausrechnen, sobald
    /// man die Karte verschiebt oder zoomt.
    @State private var cameraTick = 0

    /// Der Ausschnitt, den man gerade sieht.
    ///
    /// Wird für die Zoom-Knöpfe gebraucht: Um hineinzuzoomen, muss man
    /// wissen, wie weit man gerade draußen ist. `MapCameraPosition`
    /// verrät das nicht — die Kamera kann auch einem Standort folgen
    /// oder auf einen Punkt gerichtet sein, dann gibt es gar keinen
    /// festen Ausschnitt. Deshalb merken wir ihn uns bei jeder
    /// Bewegung selbst.
    @State private var visibleRegion: MKCoordinateRegion?

    var body: some View {
        MapReader { proxy in
            mapContent
                .overlay { userDot(proxy: proxy) }
                .overlay(alignment: .trailing) { zoomButtons }
                .onMapCameraChange(frequency: .continuous) { context in
                    cameraTick &+= 1
                    visibleRegion = context.region
                }
        }
    }

    private var mapContent: some View {
        Map(position: $cameraPosition) {

            // Apples Standortpunkt wird bewusst LEER gelassen.
            //
            // Er muss trotzdem dastehen, damit MapKit den Standort
            // weiterhin verfolgt und der Zielen-Knopf funktioniert.
            // Sichtbar gezeichnet wird der Punkt außerhalb der Karte —
            // siehe `userDot`.
            UserAnnotation { _ in
                EmptyView()
            }

            ForEach(shopsInDrawingOrder) { shop in
                Annotation(shop.name, coordinate: shop.coordinate) {
                    MapPin(
                        shop: shop,
                        isSelected: selectedShopID == shop.id
                    )
                    .onTapGesture {
                        // Erst hervorheben, dann melden. Die Hervorhebung
                        // bleibt bestehen — kommt man vom Profil zurück,
                        // weiß man noch, welchen Pin man angetippt hatte.
                        withAnimation(.snappy) {
                            selectedShopID = shop.id
                        }
                        onTapPin(shop)
                    }
                }
            }
        }
        // ── Die stille Karte ────────────────────────────────
        //
        // MapKit lässt kein eigenes Farbschema zu (anders als etwa Google
        // Maps mit seinen Style-Dateien). Zwei Dinge sind uns möglich:
        //
        //  1. `pointsOfInterest: .excludingAll` blendet sämtliche fremden
        //     Symbole aus — die farbigen Marken für Supermärkte, Kinos,
        //     Bahnhöfe. Das ist der größere Effekt: Übrig bleibt eine
        //     reine Stadtkarte, auf der unsere Pins die einzigen Marken
        //     sind. Apples helle Karte ist darunter fast farblos, ein
        //     warmes Weiß mit grauen Straßen — nah am Entwurf.
        //  2. `elevation: .flat` schaltet das 3D-Gelände ab; es kostet
        //     Rechenzeit und ist bei einer Stadtkarte nicht zu sehen.
        //
        // ── Warum hier KEIN `.grayscale(1)` mehr steht ────────
        //
        // Im dunklen Auftritt lag hier ein Graustufenfilter, dazu Kontrast
        // und abgesenkte Helligkeit. Der Filter trifft aber alles
        // innerhalb der Karte — auch unsere Pins. Solange die schwarz und
        // cremeweiß waren, fiel das nicht auf.
        //
        // Nach dem Entwurf ist der ausgewählte Pin Lime. Entsättigt wird
        // daraus ein helles Grau, und damit wäre auf der hellen Karte
        // überhaupt nicht mehr zu sehen, welcher Laden gewählt ist. Genau
        // das Gegenteil des Entwurfs.
        //
        // Gegenrechnen geht nicht: Ein innen hochgedrehter Sättigungswert
        // läuft in die Begrenzung und kommt als blasses Graugrün heraus.
        // Ausprobiert und verworfen — dasselbe Problem hatte vorher schon
        // der blaue Standortpunkt.
        //
        // Der Preis: Parks bleiben blassgrün, die Fulda blassblau. Das ist
        // der einzige Unterschied zum Entwurf, der sich nicht auflösen
        // lässt, ohne die Pins aus der Karte herauszulösen.
        .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
        .mapControls {
            MapUserLocationButton()
        }
    }

    /// Die Läden in Zeichenreihenfolge: der ausgewählte zuletzt.
    ///
    /// In Kassel liegen mehrere Läden dicht beieinander — an der Unteren
    /// Königsstraße gleich zwei, an der Kurt-Schumacher-Straße drei. Ihre
    /// Nadeln überdecken sich dann. SwiftUI zeichnet in der Reihenfolge
    /// der Liste, das Letzte liegt oben. Steht der ausgewählte Laden
    /// hinten, ist er auch dann vollständig zu sehen, wenn ein Nachbar
    /// eigentlich davor läge.
    private var shopsInDrawingOrder: [Barbershop] {
        guard let selectedShopID else { return shops }
        return shops.filter { $0.id != selectedShopID }
            + shops.filter { $0.id == selectedShopID }
    }

    // MARK: - Zoom

    /// Die beiden Zoom-Knöpfe am rechten Rand.
    ///
    /// ── Warum es sie überhaupt braucht ────────────────────
    ///
    /// Zusammenziehen mit zwei Fingern geht auch — aber die Liste deckt
    /// die untere Hälfte des Bildschirms ab, und im verbleibenden
    /// Streifen ist für eine Zwei-Finger-Geste kaum Platz. Mit einer
    /// Hand am Telefon schon gar nicht.
    ///
    /// Sie sitzen mittig am rechten Rand: oben rechts liegt schon
    /// Apples Standort-Knopf, unten die Liste.
    private var zoomButtons: some View {
        VStack(spacing: 1) {
            zoomButton(symbol: "plus", label: "Hineinzoomen") {
                zoom(by: 0.5)
            }
            zoomButton(symbol: "minus", label: "Herauszoomen") {
                zoom(by: 2)
            }
        }
        .background(Theme.divider)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        // Auf hellem Grund reicht ein Hauch Schatten. Der frühere Wert
        // (0.4) stammt vom dunklen Auftritt — auf Weiß sähe das aus wie
        // ein Schmutzrand um den Knopf.
        .shadow(color: .black.opacity(0.12), radius: 6, y: 2)
        .padding(.trailing, 12)
    }

    private func zoomButton(
        symbol: String,
        label: LocalizedStringKey,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 42, height: 42)
                // `floating`, nicht `surfaceElevated`: Der Knopf liegt auf
                // der hellgrauen Karte und muss weiß sein, um sich davon
                // abzuheben — so wie im Entwurf.
                .background(Theme.floating)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    /// Zoomt um den Mittelpunkt des aktuellen Ausschnitts.
    ///
    /// - Parameter factor: kleiner als 1 heißt näher heran, größer als 1
    ///   weiter weg.
    ///
    /// Die Grenzen sind Absicht. Ohne sie zoomt man mit ein paar Tippern
    /// entweder in einen einzelnen Bürgersteig hinein oder so weit
    /// heraus, dass Kassel ein Punkt ist — und findet in beiden Fällen
    /// nicht mehr zurück.
    private func zoom(by factor: Double) {
        guard let region = visibleRegion else { return }

        let latitude = min(max(region.span.latitudeDelta * factor, 0.002), 0.5)
        let longitude = min(max(region.span.longitudeDelta * factor, 0.002), 0.5)

        withAnimation(.easeInOut(duration: 0.25)) {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: region.center,
                    span: MKCoordinateSpan(latitudeDelta: latitude, longitudeDelta: longitude)
                )
            )
        }
    }

    /// Der blaue Standortpunkt — über der Karte statt darin.
    ///
    /// Ursprünglich lag er hier, weil der Graustufenfilter auf der Karte
    /// ihn sonst grau gefärbt hätte. Den Filter gibt es nicht mehr (siehe
    /// `mapContent`), der eigene Punkt bleibt aber: So steht seine Farbe
    /// als eine Zeile in `Theme` statt als Apple-Vorgabe, die sich mit
    /// jeder iOS-Version ändern kann.
    ///
    /// Der Preis dafür: Die Bildschirmposition muss selbst ausgerechnet
    /// werden (`proxy.convert`), und das passiert nur, wenn SwiftUI die
    /// View neu zeichnet — daher `cameraTick`.
    @ViewBuilder
    private func userDot(proxy: MapProxy) -> some View {
        // Ohne diese Zeile wüsste SwiftUI nicht, dass die Überlagerung
        // von der Kamera abhängt, und würde sie beim Verschieben der
        // Karte nicht neu berechnen. Der Punkt bliebe dann kleben.
        let _ = cameraTick

        if let userLocation,
           let point = proxy.convert(userLocation, to: .local) {
            UserLocationDot()
                .position(point)
                // Sonst würde der Punkt Tipper schlucken, die eigentlich
                // der Karte gelten.
                .allowsHitTesting(false)
        }
    }
}

/// Der Pin: ein schlichtes rundes Zeichen mit Scheren-Symbol.
///
/// Bewusst OHNE Preis-Blase: Der Preis steht bereits in jeder Zeile der
/// Liste darunter. Auf der Karte selbst zählt nur die Lage — ein reines
/// Icon ist auf einen Blick lesbar und wirkt nicht überladen, wenn viele
/// Pins nah beieinanderliegen.
private struct MapPin: View {

    let shop: Barbershop
    let isSelected: Bool

    /// Breite des Pins. Die Höhe fällt etwas größer aus, weil unten
    /// die Spitze dazukommt.
    private let width: CGFloat = 32

    var body: some View {
        ZStack {
            // Schwarze Nadel, der ausgewählte Laden in Lime — genau wie
            // im Entwurf. Das Zeichen darin wechselt mit: auf Schwarz
            // weiß, auf Lime dunkel.
            PinShape()
                .fill(isSelected ? Theme.accent : Theme.strong)

            // Das Zeichen sitzt im runden Kopf, nicht in der Mitte der
            // Gesamtform — sonst rutschte es in die Spitze.
            CutzMark()
                .fill(isSelected ? Theme.accentForeground : Theme.strongForeground)
                .frame(width: width * 0.58, height: width * 0.40)
                .offset(y: -width * 0.14)
        }
        .frame(width: width, height: width * 1.32)
        .shadow(color: .black.opacity(0.18), radius: 3, y: 2)
        // Der weiche Lime-Schein um die ausgewählte Nadel. Auf der hellen
        // Karte trägt die Farbe allein nicht genug — im Entwurf leuchtet
        // der gewählte Pin, und genau das macht ihn auffindbar.
        .background {
            if isSelected {
                Circle()
                    .fill(Theme.accent.opacity(0.45))
                    .frame(width: width * 1.5, height: width * 1.5)
                    .blur(radius: 10)
            }
        }
        .scaleEffect(isSelected ? 1.15 : 1.0)
    }
}

/// Der eigene Standort — Apples blauer Punkt, selbst gezeichnet.
///
/// Das Blau ist das eine Blau der App (`Theme.userLocation`) und
/// ausdrücklich nicht die Akzentfarbe: Ein blauer Punkt heißt auf jeder
/// Landkarte „hier bin ich", in Lime hielte man ihn für einen Laden.
private struct UserLocationDot: View {

    private let blue = Theme.userLocation

    var body: some View {
        ZStack {
            // Der weiche Schein außen herum.
            Circle()
                .fill(blue.opacity(0.22))
                .frame(width: 44, height: 44)
                .blur(radius: 6)

            // Weißer Ring als Absetzung zur Karte — ohne ihn geht der
            // Punkt über dunklen Flächen der Karte unter.
            Circle()
                .fill(.white)
                .frame(width: 20, height: 20)
                .shadow(color: .black.opacity(0.25), radius: 3, y: 1)

            Circle()
                .fill(blue)
                .frame(width: 15, height: 15)
        }
    }
}

/// Die klassische Kartennadel: oben ein runder Kopf, unten eine Spitze,
/// die genau auf die Position zeigt.
///
/// Gezeichnet als zwei sich überlappende Teilflächen — Kreis und Dreieck.
/// Beim Füllen verschmelzen sie zu einer einzigen Form, weil SwiftUI
/// standardmäßig nach der Nonzero-Regel füllt: Überlappungen zählen als
/// innen, nicht als Loch. Das ist deutlich einfacher (und weniger
/// fehleranfällig) als die Tangenten zwischen Kreis und Spitze von Hand
/// auszurechnen.
///
/// Wichtig: Deshalb nur `.fill()` verwenden, kein `.stroke()` — beim
/// Nachzeichnen der Kontur käme die Kante zwischen beiden Teilflächen
/// als Strich mitten durch den Pin zum Vorschein.
private struct PinShape: Shape {

    func path(in rect: CGRect) -> Path {
        var path = Path()

        // Der Kopf: ein Kreis, so breit wie die ganze Form.
        let head = CGRect(
            x: rect.minX,
            y: rect.minY,
            width: rect.width,
            height: rect.width
        )
        path.addEllipse(in: head)

        // Die Spitze: ein Dreieck, dessen obere Kante im Kreis liegt.
        let halfBase = rect.width * 0.30
        path.move(to: CGPoint(x: rect.midX - halfBase, y: head.maxY - rect.width * 0.22))
        path.addLine(to: CGPoint(x: rect.midX + halfBase, y: head.maxY - rect.width * 0.22))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()

        return path
    }
}

/// Der Standard-Kartenausschnitt: Kassel.
///
/// Testet ihr in einer anderen Stadt, hier die Koordinaten anpassen —
/// und in `MockData.swift` die Shops dazu.
extension MapCameraPosition {
    static var kassel: MapCameraPosition {
        .region(
            MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 51.3150, longitude: 9.4800),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            )
        )
    }
}
