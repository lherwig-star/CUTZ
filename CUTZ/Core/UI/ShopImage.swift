import SwiftUI
// Für `UIImage(named:)` — SwiftUIs `Image(_:)` kann nicht prüfen,
// ob es die Datei überhaupt gibt, und zeigt sonst ein leeres Feld.
import UIKit

/// Zeigt ein Bild an — oder einen Platzhalter, solange es keins gibt.
///
/// Hintergrund: Im Projekt liegen noch keine echten Fotos. Die kommen
/// erst mit Supabase Storage (Phase 5, siehe PLAN.md). Bis dahin sähe
/// die App mit lauter grauen Kästen kaputt aus — dabei ist sie es nicht.
///
/// Deshalb zeichnen wir einen Farbverlauf mit Schere darin. Der Verlauf
/// wird aus dem `seed` berechnet: Derselbe Shop bekommt also IMMER
/// dieselbe Farbe, verschiedene Shops verschiedene. Das wirkt gewollt
/// statt zufällig, und die Liste bleibt beim Scrollen ruhig.
///
/// Sobald echte Bilder da sind, ändert sich hier nichts: Ist `url`
/// gesetzt, wird das Foto geladen und der Platzhalter dient nur noch
/// als Zwischenzustand während des Ladens.
struct ShopImage: View {

    /// Beliebiger Text, aus dem die Farbe abgeleitet wird — üblicherweise
    /// die Shop-ID plus laufende Nummer.
    let seed: String

    /// Das echte Bild, falls vorhanden.
    var url: URL? = nil

    /// Name einer mitgelieferten Bilddatei (ohne Endung), die Vorrang
    /// vor `url` hat. Fehlt die Datei, wird stillschweigend auf `url`
    /// bzw. den Platzhalter zurückgefallen — die App zeigt also nie
    /// eine kaputte Stelle, nur weil ein Bild noch nicht abgelegt wurde.
    var bundledImageName: String? = nil

    /// Größe des Symbols in der Mitte.
    var symbolSize: CGFloat = 28

    /// Ein SF-Symbol statt des CUTZ-Zeichens — für Personenbilder.
    /// Bleibt es `nil`, wird das Logo gezeichnet.
    var symbolName: String? = nil

    var body: some View {
        ZStack {
            placeholder

            if let bundled = bundledImage {
                // Mitgeliefertes Bild: sofort da, kein Nachladen.
                bundled
                    .resizable()
                    .scaledToFill()

            } else if let url {
                // `AsyncImage` lädt das Bild im Hintergrund. Solange es
                // nicht da ist, bleibt der Platzhalter darunter sichtbar.
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.clear
                }
            }
        }
        .clipped()
    }

    /// Sucht die mitgelieferte Datei im App-Bundle.
    ///
    /// Wird auf zwei Wegen gesucht, weil beide nötig sind:
    ///
    ///  1. `UIImage(named:)` findet Bilder aus einem Asset-Katalog.
    ///  2. Für lose Dateien — und genau das sind unsere in `Resources/` —
    ///     reicht das NICHT: `UIImage(named:)` kennt dort nur `.png` ohne
    ///     Endung. Eine `.jpg` muss man über `Bundle.main.url` mit
    ///     ausdrücklicher Endung heraussuchen. Deshalb die Schleife.
    ///
    /// Findet sich nichts, kommt `nil` zurück und die App fällt auf
    /// `url` bzw. den Platzhalter zurück — es kann also nichts abstürzen,
    /// wenn ein Bild noch fehlt.
    private var bundledImage: Image? {
        guard let bundledImageName else { return nil }
        return Self.loadBundled(named: bundledImageName)
    }

    /// Einmal geladene Bilder werden behalten.
    ///
    /// Ohne diesen Zwischenspeicher würde das Bild bei JEDEM Neuzeichnen
    /// erneut von der Platte gelesen und entpackt. In einer scrollenden
    /// Liste fällt das sofort als Ruckeln auf.
    private static var cache: [String: Image?] = [:]

    private static func loadBundled(named name: String) -> Image? {
        if let cached = cache[name] { return cached }

        var result: Image?

        if let assetImage = UIImage(named: name) {
            result = Image(uiImage: assetImage)
        } else {
            for ext in ["jpg", "jpeg", "png", "heic"] {
                if let url = Bundle.main.url(forResource: name, withExtension: ext),
                   let fileImage = UIImage(contentsOfFile: url.path) {
                    result = Image(uiImage: fileImage)
                    break
                }
            }
        }

        cache[name] = result
        return result
    }

    private var placeholder: some View {
        LinearGradient(
            colors: Self.colors(for: seed),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay { mark }
    }

    /// Das Zeichen in der Mitte.
    ///
    /// Dunkel und halb durchsichtig: Auf den hellgrauen Verläufen wäre
    /// ein weißes Zeichen unsichtbar, ein volldeckendes schwarzes würde
    /// dagegen wie eine Angabe wirken statt wie ein Platzhalter.
    @ViewBuilder
    private var mark: some View {
        if let symbolName {
            Image(systemName: symbolName)
                .font(.system(size: symbolSize, weight: .light))
                .foregroundStyle(.black.opacity(0.28))
        } else {
            // Das CUTZ-Zeichen ist breit und flach, deshalb ein liegendes
            // Rechteck statt eines Quadrats.
            CutzMark()
                .fill(.black.opacity(0.25))
                .frame(width: symbolSize * 1.5, height: symbolSize)
        }
    }

    // MARK: - Farbe aus Text ableiten

    /// Eine feste Palette aus fast farblosen Grautönen.
    ///
    /// Vorher waren die Verläufe deutlich bunt (oliv, türkis, lila). Sie
    /// waren damit das Farbigste auf dem Bildschirm und zogen den Blick
    /// von der einzigen Farbe weg, die etwas aussagt.
    ///
    /// Jetzt unterscheiden sich die Einträge nur noch durch Helligkeit
    /// und einen Hauch Wärme bzw. Kälte. Das reicht, damit zwei Shops
    /// nebeneinander nicht identisch wirken — und es bleibt ruhig genug,
    /// dass die Platzhalter wie unscharfe Fotos wirken statt wie
    /// Farbkacheln. Sobald echte Bilder da sind, sieht man davon nichts mehr.
    ///
    /// Mit dem hellen Anstrich sind die Töne HELL geworden. Im dunklen
    /// Entwurf lagen sie zwischen 0,13 und 0,31 — auf Weiß wären das
    /// schwarze Löcher in der Liste gewesen, und zwar genau bei den
    /// Läden, von denen wir noch kein Foto haben.
    private static let palette: [[Color]] = [
        [Color(red: 0.90, green: 0.90, blue: 0.89), Color(red: 0.80, green: 0.80, blue: 0.79)],
        [Color(red: 0.91, green: 0.90, blue: 0.87), Color(red: 0.82, green: 0.80, blue: 0.77)],
        [Color(red: 0.89, green: 0.90, blue: 0.91), Color(red: 0.78, green: 0.80, blue: 0.82)],
        [Color(red: 0.90, green: 0.89, blue: 0.90), Color(red: 0.81, green: 0.79, blue: 0.81)],
        [Color(red: 0.90, green: 0.90, blue: 0.87), Color(red: 0.81, green: 0.81, blue: 0.77)],
        [Color(red: 0.88, green: 0.89, blue: 0.91), Color(red: 0.79, green: 0.81, blue: 0.83)]
    ]

    /// Wählt anhand des Textes einen Eintrag aus der Palette.
    ///
    /// `hashValue` von Swift wäre hier falsch: Der ändert sich bei jedem
    /// App-Start (Absicht von Swift, aus Sicherheitsgründen). Dann hätte
    /// derselbe Shop mal diese, mal jene Farbe. Deshalb rechnen wir
    /// selbst — simpel, aber immer gleich.
    static func colors(for seed: String) -> [Color] {
        var sum = 0
        for byte in seed.utf8 {
            sum += Int(byte)
        }
        return palette[sum % palette.count]
    }
}

#Preview {
    VStack(spacing: 12) {
        ShopImage(seed: "shop-1", symbolSize: 44)
            .frame(height: 160)
            .clipShape(RoundedRectangle(cornerRadius: 14))

        HStack(spacing: 8) {
            ForEach(0..<4, id: \.self) { index in
                ShopImage(seed: "shop-2-\(index)", symbolSize: 20)
                    .frame(width: 76, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }
    .padding()
}
