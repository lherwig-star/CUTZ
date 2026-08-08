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

    /// Bildschirmhintergrund. Fast schwarz, nicht Apples mittelgraues
    /// Standard-Dunkel — das ist der Hauptunterschied zum bloßen Dark Mode.
    static let background = Color(red: 0.043, green: 0.043, blue: 0.047)

    /// Karten, Zeilen, Sheets — eine Stufe heller als der Hintergrund.
    static let surface = Color(red: 0.11, green: 0.11, blue: 0.12)

    /// Nochmal eine Stufe heller: Chips oder Kacheln, die auf einer
    /// `surface`-Fläche liegen (z. B. Bewertungskarten im Profil).
    static let surfaceElevated = Color(red: 0.16, green: 0.16, blue: 0.17)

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
