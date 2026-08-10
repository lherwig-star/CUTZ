import SwiftUI

/// Das feste, dunkle Erscheinungsbild der App.
///
/// Bewusst KEINE dynamischen Systemfarben (`Color(.systemBackground)` usw.):
/// Die App soll immer gleich aussehen, unabhängig davon, ob das iPhone auf
/// Hell oder Dunkel steht. Deshalb erzwingt `RootView` zusätzlich
/// `.preferredColorScheme(.dark)` — beides zusammen ergibt den festen,
/// eleganten Look aus den Entwürfen: fast schwarzer Grund, warme
/// Farbverläufe bei den Bildplatzhaltern, cremeweiße Auswahl-Chips statt Blau.
///
/// Grün (Verfügbarkeit) und Orange (Sterne) bleiben unverändert `.green`
/// und `.orange` — beide lesen sich auf dunklem Grund bereits gut und
/// tauchen so auch in den Entwürfen auf. Nur wo bisher `.accentColor`
/// (Blau) für "ausgewählt" stand, wird jetzt `Theme.accent` benutzt.
enum Theme {

    /// Bildschirmhintergrund. Praktisch Schwarz.
    static let background = Color(red: 0.02, green: 0.02, blue: 0.024)

    /// Karten, Zeilen, Sheets — nur eine Spur heller als der Hintergrund.
    ///
    /// Bewusst sehr dunkel und nicht das frühere Mittelgrau: Die Flächen
    /// lagen farblich zu nah an der Landkarte darunter und sahen dadurch
    /// aus wie ein Stück Karte statt wie etwas Bedienbares. Jetzt hebt
    /// sich Schwarz klar gegen das Grau der Karte ab.
    ///
    /// Der Unterschied zum Hintergrund ist absichtlich klein — die Kante
    /// macht ohnehin der feine helle Rand (`divider`), nicht die Fläche.
    static let surface = Color(red: 0.055, green: 0.055, blue: 0.062)

    /// Eine Stufe darüber: Chips und Kacheln, die auf einer `surface`
    /// liegen und trotzdem noch antippbar aussehen sollen.
    static let surfaceElevated = Color(red: 0.10, green: 0.10, blue: 0.11)

    /// Der Verlauf für große Flächen wie das Listen-Panel.
    ///
    /// Oben eine Spur heller als unten. Das ahmt nach, wie Licht auf eine
    /// glänzende schwarze Oberfläche fällt — die Fläche wirkt dadurch
    /// tief statt flach, ohne dass sie heller wird.
    static let glossyPanel = LinearGradient(
        colors: [
            Color(red: 0.085, green: 0.085, blue: 0.095),
            Color(red: 0.02, green: 0.02, blue: 0.024)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Feine Trennlinie auf dunklem Grund.
    static let divider = Color.white.opacity(0.08)

    static let textPrimary = Color.white.opacity(0.95)
    static let textSecondary = Color.white.opacity(0.6)

    /// Die Auswahl-/Aktionsfarbe: warmes Cremeweiß statt Blau. Liegt ein
    /// Chip, Pin oder Knopf in dieser Farbe, braucht der Text darauf
    /// `accentForeground` (dunkel) statt Weiß — sonst fehlt der Kontrast.
    static let accent = Color(red: 0.96, green: 0.94, blue: 0.90)
    static let accentForeground = Color(red: 0.08, green: 0.07, blue: 0.06)

    /// Der Körper einer Kartennadel. Fast schwarz, damit sich der Pin
    /// klar von der grauen Karte abhebt — so wie im Entwurf.
    ///
    /// Eigener Wert und nicht `surface`: Die Farbfilter der Karte
    /// (Graustufen, Kontrast) wirken auch auf die Pins. `surface` würde
    /// dabei ins Mittelgrau rutschen und mit dem Untergrund verschwimmen.
    static let pinBody = Color(red: 0.05, green: 0.05, blue: 0.06)

    /// Das Blau des Prüfsiegels an einem freigegebenen Laden.
    ///
    /// Die einzige Stelle neben dem Standortpunkt, an der Blau vorkommt —
    /// und das mit Absicht: Ein blaues Häkchen heißt seit Twitter und
    /// Instagram überall dasselbe. In Cremeweiß sähe es aus wie
    /// Verzierung statt wie eine Aussage.
    ///
    /// Ausdrücklich als Wert und nicht über `.tint`: Ohne gesetzten Tint
    /// nimmt SwiftUI das Systemblau, und das wäre dann Zufall statt
    /// Entscheidung.
    static let verified = Color(red: 0.0, green: 0.48, blue: 1.0)

    /// Die Sterne. Goldgelb statt Apples Orange — auf dem fast schwarzen
    /// Grund wirkt Orange rötlich und billig, Gold dagegen wertig. Es ist
    /// bewusst die EINZIGE Farbe auf einer Barber-Karte: Wo nur eine Sache
    /// farbig ist, schaut man genau dorthin.
    static let star = Color(red: 1.0, green: 0.78, blue: 0.16)
}

/// Der durchgehende Haupt-Knopf-Stil: cremefarbene Fläche, dunkler Text.
///
/// Ersetzt `.buttonStyle(.borderedProminent)`, das ohne Weiteres Blau
/// eingefärbt hätte.
struct PrimaryButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .fontWeight(.semibold)
            .foregroundStyle(Theme.accentForeground)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(Theme.accent, in: RoundedRectangle(cornerRadius: 14))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}
