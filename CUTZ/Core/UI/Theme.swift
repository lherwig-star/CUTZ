import SwiftUI

/// Das feste, helle Erscheinungsbild der App — genau nach Designentwurf.
///
/// Bewusst KEINE dynamischen Systemfarben (`Color(.systemBackground)` usw.):
/// Die App soll immer gleich aussehen, unabhängig davon, ob das iPhone auf
/// Hell oder Dunkel steht. Deshalb erzwingt `CutzApp` zusätzlich
/// `.preferredColorScheme(.light)` — beides zusammen ergibt den Auftritt
/// aus den Entwürfen: weißer Grund, sehr helle Grauflächen, schwarze
/// Schrift und Lime als einzige Farbe.
///
/// ── Die Regel hinter den Farben ───────────────────────────
///
/// Es gibt nur drei Rollen. Wer eine neue Fläche baut, ordnet sie einer
/// davon zu, statt eine neue Farbe zu erfinden:
///
/// | Rolle | Farbe | wofür |
/// |---|---|---|
/// | Grund   | Weiß bis helles Grau | Seite, Karten, Chips |
/// | Tinte   | Fast Schwarz         | Schrift, Symbole, Kartennadeln |
/// | Lime    | `accent`             | Ausgewähltes, Balken, Sterne |
///
/// **Lime ist eine Fläche, keine Schrift.** Liegt Lime hinten, kommt die
/// Tinte (`accentForeground`) darauf. Umgekehrt geht nicht: Lime auf Weiß
/// hat kaum Kontrast, ein Wort in Lime wäre nicht zu lesen. Genau so
/// steht es auch im Entwurf — dort ist jedes Lime eine gefüllte Kapsel,
/// eine Kachel oder ein Balken, nie ein Buchstabe.
///
/// Die beiden Ausnahmen sind Absicht und stehen ebenfalls so im Entwurf:
/// die Sterne (`star`) und der Haken am geprüften Laden (`verified`).
///
/// ── Warum die Werte hier und nicht im Asset-Katalog stehen ─
///
/// `Assets.xcassets/AccentColor` gibt es trotzdem, und es enthält
/// dasselbe Lime. Das braucht iOS für alles, was wir nicht selbst
/// zeichnen: Tab-Leiste, Schalter, Textmarke. Diese Datei ist für
/// unsere eigenen Flächen. Wird das Lime geändert, muss es an beiden
/// Stellen geändert werden — mehr Doppelung ist im Projekt nicht.
enum Theme {

    /// Bildschirmhintergrund. Reines Weiß.
    static let background = Color.white

    /// Karten, Zeilen, Sheets — eine Spur dunkler als der Hintergrund.
    ///
    /// Im hellen Auftritt macht nicht die Farbe die Kante, sondern der
    /// kleine Helligkeitsunterschied. Er ist absichtlich klein: Im
    /// Entwurf sind die Karten nur zu erahnen, nicht abgesetzt. Wird der
    /// Abstand größer, sieht die Seite kachelig aus.
    static let surface = Color(red: 0.957, green: 0.957, blue: 0.965)

    /// Eine Stufe darüber: Chips, Kacheln und Listenzeilen, die auf einer
    /// `surface` liegen und trotzdem noch antippbar aussehen sollen.
    static let surfaceElevated = Color(red: 0.918, green: 0.918, blue: 0.933)

    /// Alles, was ÜBER der Landkarte schwebt: Suchfeld, die runden
    /// Knöpfe, die Zoom-Tasten.
    ///
    /// Eigener Wert und nicht `surface`: Die Karte ist selbst hellgrau.
    /// Eine hellgraue Kapsel darauf verschwindet, eine weiße hebt sich
    /// ab — im Entwurf sind diese Flächen deshalb strahlend weiß, während
    /// die Karten auf der Seite grau sind.
    static let floating = Color.white

    /// Der Verlauf für große Flächen wie das Listen-Panel.
    ///
    /// Oben Weiß, unten eine Spur grau. Dadurch bekommt die Fläche unten
    /// Gewicht und wirkt nicht wie ein aufgeklebtes Blatt Papier.
    static let glossyPanel = LinearGradient(
        colors: [
            Color.white,
            Color(red: 0.976, green: 0.976, blue: 0.984)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Feine Trennlinie auf hellem Grund.
    ///
    /// Schwarz mit wenig Deckkraft und nicht ein festes Grau: So bleibt
    /// die Linie auf Weiß wie auf Hellgrau gleich zurückhaltend.
    static let divider = Color.black.opacity(0.10)

    /// Die Tinte. Nicht ganz Schwarz — reines Schwarz auf reinem Weiß
    /// flimmert bei langen Texten.
    static let textPrimary = Color(red: 0.06, green: 0.06, blue: 0.07)

    /// Nebensächliches: Adresse, Anzahl, Erklärungen.
    static let textSecondary = Color(red: 0.42, green: 0.42, blue: 0.45)

    /// Die Auswahl-/Aktionsfarbe des Entwurfs: Lime.
    ///
    /// Liegt ein Chip, Pin, Balken oder Knopf in dieser Farbe, braucht
    /// der Text darauf `accentForeground` (Tinte) statt Weiß — auf Lime
    /// ist Weiß nicht zu lesen.
    static let accent = Color(red: 0.808, green: 0.949, blue: 0.235)
    static let accentForeground = Color(red: 0.07, green: 0.08, blue: 0.03)

    /// Lime, aber nur angedeutet.
    ///
    /// Für große Flächen, die ausgewählt sind und trotzdem lesbaren Text
    /// tragen müssen — eine ganze Zeile in vollem Lime wäre zu laut, ein
    /// Rahmen allein auf hellem Grund zu leise. Im Entwurf ist es der
    /// Ton, in dem der Knopf des gewählten Tabs liegt.
    ///
    /// Deckkraft statt eigener Farbwert: So bleibt es dasselbe Lime,
    /// auch wenn `accent` einmal geändert wird.
    static let accentSoft = accent.opacity(0.3)

    /// Die dunklen Flächen des Entwurfs: die Knöpfe „Sofort" und
    /// „Filter" über der Liste sowie die Kartennadeln.
    ///
    /// Im hellen Auftritt ist Schwarz die stärkste Betonung, die es gibt
    /// — stärker als Lime. Deshalb tragen genau die Elemente sie, die
    /// aus ihrer Umgebung herausstechen müssen: ein Pin aus der Karte,
    /// ein Knopf aus dem weißen Panel.
    ///
    /// Eigener Wert und nicht `textPrimary`: Als Fläche darf es eine Spur
    /// dunkler sein als Schrift. Bei Schrift flimmert reines Schwarz,
    /// eine Kapsel oder eine Kartennadel wirkt dagegen umso klarer.
    static let strong = Color(red: 0.055, green: 0.055, blue: 0.065)

    /// Was auf `strong` liegt: Schrift, Symbole, das CUTZ-Zeichen im Pin.
    static let strongForeground = Color.white

    /// Der eigene Standort auf der Karte.
    ///
    /// Das eine Blau der App — und ausdrücklich NICHT die Akzentfarbe:
    /// Ein blauer Punkt heißt auf jeder Landkarte „hier bin ich". In
    /// Lime hielte man ihn für einen weiteren Laden. Im Designentwurf
    /// kommt der Punkt nicht vor, hier gilt also die Gewohnheit aus iOS.
    ///
    /// Ausdrücklich als Wert und nicht über `.tint`: Ohne gesetzten Tint
    /// nimmt SwiftUI das Systemblau, und das wäre dann Zufall statt
    /// Entscheidung.
    static let userLocation = Color(red: 0.0, green: 0.48, blue: 1.0)

    /// Das Prüfsiegel an einem freigegebenen Laden.
    ///
    /// Im Entwurf ist der Haken hinter dem Ladennamen Lime, nicht das
    /// gewohnte Blau von Twitter oder Instagram. Das ist eine bewusste
    /// Entscheidung des Entwurfs: Der Haken gehört damit zur Marke und
    /// nicht zu einer fremden Konvention.
    ///
    /// Eigener Name, obwohl der Wert derzeit `accent` ist: Sollte das
    /// Siegel später wieder blau werden, ist das eine Zeile hier statt
    /// einer Suche durch zwei Bildschirme.
    static let verified = accent

    /// Die Sterne. Im Entwurf ebenfalls Lime — und damit die einzige
    /// Farbe auf einer Barber-Karte. Wo nur eine Sache farbig ist,
    /// schaut man genau dorthin.
    static let star = accent
}

/// Der durchgehende Haupt-Knopf-Stil: Lime-Fläche, dunkle Schrift.
///
/// Ersetzt `.buttonStyle(.borderedProminent)`, das den Knopf in einem
/// blassen Lime-Ton mit weißer Schrift zeichnen würde — unlesbar.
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
