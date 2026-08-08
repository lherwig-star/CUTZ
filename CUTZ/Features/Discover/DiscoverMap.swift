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

    var body: some View {
        Map(position: $cameraPosition) {

            // Blauer Punkt für den eigenen Standort.
            UserAnnotation()

            ForEach(shops) { shop in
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
        // Vollständig entsättigt.
        //
        // ── Warum hier keine Farbe möglich ist ──────────────
        //
        // SwiftUI kann den Filter nicht auf die Kartenkacheln allein
        // anwenden — er trifft ALLES, was in der Karte liegt, also auch
        // unsere Pins und den Standortpunkt. Deshalb ist der Punkt weiß
        // statt blau, und ein blauer Schimmer um die Pins ist ebenfalls
        // nicht machbar.
        //
        // Ein Versuch mit nur teilweiser Entsättigung (18 %) ging schief:
        // Die Parks wurden wieder deutlich grün, das Blau blieb trotzdem
        // fast unsichtbar. Der Kompromiss kostete den Schwarz-Weiß-Look,
        // ohne die Farbe zu bringen — also lieber ganz entsättigt.
        //
        // Echte Farbe auf den Pins ginge nur mit fremden Kartenkacheln
        // (etwa CARTO "dark matter"), die von sich aus schwarz-weiß sind
        // und deshalb ohne Filter auskommen. Das braucht aber eine
        // Einbindung über MKMapView samt Quellenangabe und ist damit ein
        // eigenes Vorhaben.
        .grayscale(1)
        // Etwas Kontrast, damit die Karte nach dem Entsättigen nicht flau
        // wirkt — aber bewusst zurückhaltend.
        //
        // Ein erster Versuch mit deutlich mehr Kontrast und abgesenkter
        // Helligkeit ließ die Karte fast vollständig schwarz werden.
        // Das sah zwar edel aus, aber Straßen, Flüsse und Stadtviertel
        // waren kaum noch auseinanderzuhalten — und eine Karte, auf der
        // man sich nicht mehr orientieren kann, hat ihren Zweck verfehlt.
        // Die Werte hier lassen die Struktur der Stadt sichtbar.
        .contrast(1.25)
        .brightness(-0.03)
        .mapControls {
            MapUserLocationButton()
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
            CutzMark()
                .fill(isSelected ? Theme.accentForeground : Theme.textPrimary)
                .frame(width: width * 0.58, height: width * 0.40)
                .offset(y: -width * 0.14)
        }
        .frame(width: width, height: width * 1.32)
        .shadow(color: .black.opacity(0.55), radius: 3, y: 2)
        .scaleEffect(isSelected ? 1.15 : 1.0)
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
