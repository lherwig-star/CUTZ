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

    /// Wird beim Antippen eines Pins aufgerufen und öffnet das Profil.
    ///
    /// Vorher setzte ein Tipp nur die Auswahl. Solange unten noch eine
    /// Barber-Karte sichtbar war, reichte das — man sah den Shop sofort
    /// darunter. Seit die Liste ganz zuklappt, passierte beim Antippen
    /// aber sichtbar gar nichts mehr, und damit war die Karte nutzlos:
    /// Genau dafür ist sie ja da, dass man von einem Ort zum Barber kommt.
    let onOpenShop: (Barbershop) -> Void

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
                .overlay { selectedPin(proxy: proxy) }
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
            // Sichtbar gezeichnet wird der Punkt aber außerhalb der
            // Karte — sonst würde ihn der Graustufenfilter erwischen.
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
                        // Erst hervorheben, dann öffnen. Die Hervorhebung
                        // bleibt bestehen — kommt man vom Profil zurück,
                        // weiß man noch, welchen Pin man angetippt hatte.
                        withAnimation(.snappy) {
                            selectedShopID = shop.id
                        }
                        onOpenShop(shop)
                    }
                }
            }
        }
        // ── Der Schwarz-Weiß-Look ───────────────────────────
        //
        // MapKit lässt kein eigenes Farbschema zu (anders als etwa Google
        // Maps mit seinen Style-Dateien). Apples Dunkelmodus allein ist
        // aber noch bunt: grüne Parks, blaues Wasser, gelbe Straßen und
        // vor allem die farbigen Symbole für Supermärkte, Kinos, Bahnhöfe.
        //
        // Zwei Schritte führen trotzdem zum Ziel:
        //
        //  1. `pointsOfInterest: .excludingAll` blendet sämtliche fremden
        //     Symbole aus. Das ist der größere Effekt — übrig bleibt eine
        //     reine Stadtkarte, auf der unsere eigenen Pins die einzigen
        //     Marken sind.
        //  2. `.grayscale(1)` zieht der restlichen Karte die Farbe. Wichtig:
        //     Der Effekt liegt NUR auf der Karte, nicht auf den Pins —
        //     deshalb steht er hier und nicht weiter außen.
        //
        // `elevation: .flat` schaltet zusätzlich das 3D-Gelände ab; es
        // kostet Rechenzeit und ist bei einer Stadtkarte ohnehin nicht zu
        // sehen.
        .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
        // Vollständig entsättigt — die Karte wird echt schwarz-weiß.
        //
        // Der Filter trifft alles INNERHALB der Karte, also auch die
        // Pins. Für die grauen Pins ist das erwünscht. Was Farbe behalten
        // soll, liegt deshalb als Überlagerung DARÜBER statt in der
        // Karte: der blaue Standortpunkt und der ausgewählte, grüne Pin.
        //
        // Nebenbei ausprobiert und verworfen: Sättigung wirkt zwar
        // multiplikativ, ein innen hochgedrehter Wert lässt sich also
        // theoretisch gegen den äußeren rechnen. In der Praxis geht das
        // nicht — Blau ist bereits voll gesättigt und hat nach oben
        // keinen Spielraum, der Boost verpufft und der Punkt bleibt blass.
        .grayscale(1)
        // Etwas Kontrast, damit die Karte nach dem Entsättigen nicht flau
        // wirkt — aber bewusst zurückhaltend.
        //
        // Die Werte sind mit dem hellen Anstrich milder geworden. Auf
        // dunklem Grund musste die Karte gegen Schwarz bestehen und
        // vertrug kräftige Werte; jetzt liegt sie unter einem weißen
        // Panel, und derselbe Kontrast ließ die Straßen hart und
        // schmutzig wirken. Die Struktur der Stadt bleibt sichtbar,
        // die Fläche bleibt hell — genau darum geht es beim Entwurf.
        .contrast(1.06)
        .brightness(0.02)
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
        .shadow(color: Theme.shadow, radius: 6, y: 2)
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
                // Weiß und nicht die graue Chip-Fläche: Die Knöpfe liegen
                // auf der hellgrauen Karte. Grau auf Grau sieht man nicht.
                .background(Theme.background)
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

    /// Der ausgewählte Pin — noch einmal über der Karte, in Farbe.
    ///
    /// ── Warum doppelt ────────────────────────────────────
    ///
    /// Der Pin steckt bereits als Annotation IN der Karte, und dort
    /// erwischt ihn der Graustufenfilter: Aus dem Limettengrün würde ein
    /// helles Grau, und man sähe nicht mehr, welchen Laden man angetippt
    /// hat. Aufdrehen hilft nicht — `.grayscale(1)` rechnet nur noch mit
    /// Helligkeit, egal wie satt die Farbe vorher war.
    ///
    /// Deshalb derselbe Trick wie beim Standortpunkt: eine zweite,
    /// farbige Ausgabe DARÜBER. Sie sitzt exakt auf der ersten (eine
    /// Annotation wird standardmäßig auf ihrer Koordinate zentriert, und
    /// `.position` tut dasselbe) und verdeckt sie vollständig.
    ///
    /// `allowsHitTesting(false)` ist wichtig: Sonst schluckt die Kopie
    /// den Tipp, der dem echten Pin darunter gilt.
    @ViewBuilder
    private func selectedPin(proxy: MapProxy) -> some View {
        // Wie beim Standortpunkt: ohne diese Zeile wüsste SwiftUI nicht,
        // dass die Überlagerung von der Kamera abhängt, und der Pin
        // bliebe beim Verschieben der Karte kleben.
        let _ = cameraTick

        if let selectedShopID,
           let shop = shops.first(where: { $0.id == selectedShopID }),
           let point = proxy.convert(shop.coordinate, to: .local) {
            MapPin(shop: shop, isSelected: true)
                .position(point)
                .allowsHitTesting(false)
        }
    }

    /// Der blaue Standortpunkt — über der Karte statt darin.
    ///
    /// Das ist der ganze Trick: Die Farbfilter liegen auf der Karte.
    /// Was als `.overlay` darüberkommt, wird davon nicht mehr erfasst
    /// und behält seine Farbe. Deshalb ist der Punkt blau, während die
    /// Karte darunter schwarz-weiß bleibt.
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
            PinShape()
                .fill(isSelected ? Theme.accent : Theme.pinBody)

            // Das Zeichen sitzt im runden Kopf, nicht in der Mitte der
            // Gesamtform — sonst rutschte es in die Spitze.
            //
            // Zwei verschiedene Farben, weil der Pin zwei verschiedene
            // Untergründe hat: dunkel im Normalfall (`pinMark`, weiß),
            // limettengrün wenn ausgewählt (`accentForeground`, fast
            // schwarz). Die Schriftfarbe der App passt auf keinen von
            // beiden — die gilt für weiße Flächen.
            CutzMark()
                .fill(isSelected ? Theme.accentForeground : Theme.pinMark)
                .frame(width: width * 0.58, height: width * 0.40)
                .offset(y: -width * 0.14)
        }
        .frame(width: width, height: width * 1.32)
        .shadow(color: Theme.shadowStrong, radius: 3, y: 2)
        .scaleEffect(isSelected ? 1.15 : 1.0)
    }
}

/// Der eigene Standort — Apples blauer Punkt, selbst gezeichnet.
///
/// Warum nachgebaut statt `UserAnnotation()` ohne Inhalt zu nehmen?
/// Weil Apples Punkt vom Farbfilter der Karte erfasst wird und grau
/// herauskommt. Ein eigener Punkt lässt sich dagegen mit
/// `DiscoverMap.colorBoost` gegenrechnen und behält sein Blau.
private struct UserLocationDot: View {

    /// Dasselbe Blau wie das Prüfsiegel — und dasselbe, das iOS für
    /// den Standort verwendet.
    private let blue = Theme.verified

    var body: some View {
        ZStack {
            // Der weiche Schein außen herum.
            Circle()
                .fill(blue.opacity(0.22))
                .frame(width: 44, height: 44)
                .blur(radius: 6)

            // Weißer Ring als Absetzung zur Karte — ohne ihn geht der
            // Punkt auf dunklen Flächen unter.
            Circle()
                .fill(.white)
                .frame(width: 20, height: 20)
                .shadow(color: Theme.shadowStrong, radius: 3, y: 1)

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
