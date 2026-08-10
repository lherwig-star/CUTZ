import SwiftUI

/// Das feste, helle Erscheinungsbild der App.
///
/// ── Warum hier alle Farben stehen ─────────────────────────
///
/// Bewusst KEINE dynamischen Systemfarben (`Color(.systemBackground)`
/// usw.): Die App soll immer gleich aussehen, unabhängig davon, ob das
/// iPhone auf Hell oder Dunkel steht. Deshalb setzt `CutzApp`
/// zusätzlich `.preferredColorScheme(.light)`. Beides zusammen ergibt
/// ein Bild, das auf jedem Gerät identisch ist — und auf Screenshots
/// genauso aussieht wie in der Hand.
///
/// ── Warum jetzt hell mit Limette ──────────────────────────
///
/// Vorher war CUTZ durchgehend fast schwarz mit cremeweißen Chips. Der
/// Entwurf, den wir jetzt ausprobieren, dreht das um: weiße Fläche,
/// hellgraue Karten, schwarze Schrift — und als einzige echte Farbe ein
/// grelles Limettengrün. Der Gedanke dahinter ist derselbe wie vorher:
/// Auf einer ruhigen Fläche ist genau EINE Sache farbig, und deshalb
/// schaut man genau dorthin.
///
/// Umgestellt wird ausschließlich hier. Kein Feature-Ordner kennt eigene
/// Farbwerte — wer den Entwurf verwerfen will, ändert diese Datei und
/// die eine Zeile in `CutzApp`, nicht dreißig Views.
///
/// ── Grelle Farbe füllt, dunkle Farbe schreibt ─────────────
///
/// Limette ist so hell, dass sie auf Weiß fast verschwindet. Als FLÄCHE
/// (Chip, Knopf, Pin) ist sie stark, als SCHRIFT oder dünnes Symbol ist
/// sie unlesbar. Deshalb gibt es zwei Töne derselben Farbe:
///
/// | Wofür | Farbe |
/// |---|---|
/// | gefüllte Flächen, darauf dunkler Text | `accent` + `accentForeground` |
/// | Schrift, Symbole, Ränder auf hellem Grund | `accentInk` |
///
/// Wer das verwechselt, merkt es auf dem eigenen Bildschirm oft nicht —
/// im Sonnenlicht oder auf einem älteren Gerät ist der Text dann weg.
enum Theme {

    /// Bildschirmhintergrund. Reines Weiß.
    static let background = Color(red: 1.0, green: 1.0, blue: 1.0)

    /// Karten, Zeilen, Sheets — ein Hauch Grau gegen das Weiß.
    ///
    /// Der Unterschied ist absichtlich klein. Eine Karte soll sich vom
    /// Hintergrund abheben, aber nicht wie ein Kasten wirken; die Kante
    /// macht bei Bedarf `divider`, nicht die Fläche.
    static let surface = Color(red: 0.957, green: 0.957, blue: 0.945)

    /// Eine Stufe darüber: Chips und Kacheln, die auf einer `surface`
    /// oder auf dem hellen Listen-Panel liegen und trotzdem noch
    /// antippbar aussehen sollen.
    ///
    /// Im dunklen Entwurf war "erhöht" heller als der Grund. Auf Weiß
    /// geht das nicht — heller als Weiß gibt es nicht. Hier ist "erhöht"
    /// deshalb eine Spur DUNKLER. Die Reihenfolge der Namen bleibt
    /// gleich, damit die Views unverändert bleiben.
    static let surfaceElevated = Color(red: 0.918, green: 0.918, blue: 0.902)

    /// Der Verlauf für große Flächen wie das Listen-Panel über der Karte.
    ///
    /// Oben Weiß, unten eine Spur grauer. Das ahmt nach, wie Licht von
    /// oben auf eine Fläche fällt — das Panel wirkt dadurch wie ein Blatt
    /// über der Karte statt wie ein aufgemalter Kasten.
    static let glossyPanel = LinearGradient(
        colors: [
            Color(red: 1.0, green: 1.0, blue: 1.0),
            Color(red: 0.949, green: 0.949, blue: 0.937)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Feine Trennlinie auf hellem Grund.
    static let divider = Color.black.opacity(0.09)

    /// Fast Schwarz, nicht ganz. Reines `#000000` auf reinem Weiß flimmert
    /// beim Lesen längerer Zeilen; ein Hauch Restfarbe nimmt die Härte raus.
    static let textPrimary = Color(red: 0.07, green: 0.07, blue: 0.06)
    static let textSecondary = Color.black.opacity(0.55)

    /// Die Auswahl-/Aktionsfarbe: grelles Limettengrün.
    ///
    /// Nur als FLÄCHE benutzen — gefüllter Chip, Knopf, ausgewählter Pin.
    /// Der Text darauf braucht `accentForeground` (fast schwarz); Weiß
    /// wäre auf diesem Grün nicht zu lesen.
    static let accent = Color(red: 0.804, green: 1.0, blue: 0.227)

    /// Was auf `accent` liegt. Fast schwarz mit einem Stich ins Grüne,
    /// damit es zum Untergrund gehört statt darauf zu kleben.
    static let accentForeground = Color(red: 0.08, green: 0.10, blue: 0.04)

    /// Dasselbe Grün, nur so weit abgedunkelt, dass es auf Weiß lesbar
    /// bleibt: für Schrift, Symbole, Ränder und den Tab-Balken.
    ///
    /// Warum nicht einfach `accent` dafür? Weil `accent` auf Weiß rund
    /// 1,2:1 Kontrast hat — praktisch unsichtbar. Dieser Ton liegt bei
    /// etwa 4,5:1 und erfüllt damit die Lesbarkeitsregel für Text.
    static let accentInk = Color(red: 0.33, green: 0.51, blue: 0.03)

    /// Ein fast schwarzer, gefüllter Chip — und die Schrift darauf.
    ///
    /// Im Entwurf sind „Sofort" und „Filter" über der Liste schwarze
    /// Pillen. Das ist kein Zierrat: Auf einer weißen Fläche ist Schwarz
    /// der stärkste Kontrast, den es gibt, und die beiden Knöpfe sind das
    /// Einzige, was man dort überhaupt bedienen kann. Grün bleibt
    /// daneben für "ausgewählt" frei.
    static let darkChip = Color(red: 0.09, green: 0.09, blue: 0.08)
    static let darkChipForeground = Color.white

    /// Der Körper einer Kartennadel. Fast schwarz, damit sich der Pin
    /// klar von der hellgrauen Karte abhebt.
    ///
    /// Eigener Wert und nicht `textPrimary`: Die Farbfilter der Karte
    /// (Graustufen, Kontrast) wirken auch auf die Pins, deshalb wird
    /// dieser Ton am Ergebnis auf der Karte gemessen, nicht am Text.
    static let pinBody = Color(red: 0.09, green: 0.09, blue: 0.08)

    /// Das Zeichen IM Pin. Weiß, weil es auf `pinBody` liegt und nicht
    /// auf der hellen Fläche der App.
    ///
    /// Eigener Wert und nicht `background`: Dass beide gerade weiß sind,
    /// ist Zufall. Wird der Hintergrund der App morgen elfenbein, soll
    /// das Zeichen im schwarzen Pin trotzdem weiß bleiben.
    static let pinMark = Color.white

    /// Das Blau des Prüfsiegels an einem freigegebenen Laden.
    ///
    /// Bleibt Blau, obwohl sonst alles Grün ist — und das mit Absicht:
    /// Ein blaues Häkchen heißt seit Twitter und Instagram überall
    /// dasselbe. In der Hausfarbe sähe es aus wie Verzierung statt wie
    /// eine Aussage.
    ///
    /// Ausdrücklich als Wert und nicht über `.tint`: Ohne gesetzten Tint
    /// nimmt SwiftUI das Systemblau, und das wäre dann Zufall statt
    /// Entscheidung.
    static let verified = Color(red: 0.0, green: 0.45, blue: 0.95)

    /// Die Sterne. Im Entwurf sind sie grün statt golden — die Note
    /// gehört damit sichtbar zur Hausfarbe.
    ///
    /// Etwas heller als `accentInk`, weil ein Stern eine Fläche ist und
    /// keine Schrift: Er darf leuchten, muss aber auf Weiß noch als Grün
    /// erkennbar sein. Das grelle `accent` wäre hier zu blass.
    static let star = Color(red: 0.45, green: 0.70, blue: 0.05)

    /// Schatten unter schwebenden Flächen — Suchleiste, Listen-Panel,
    /// Kartennadeln.
    ///
    /// Auf dunklem Grund brauchte es kräftige Schatten, damit man sie
    /// überhaupt sah. Auf Weiß ist das Gegenteil richtig: Ein zu harter
    /// Schatten sieht sofort schmutzig aus. Beide Werte stehen deshalb
    /// hier und nicht als `.black.opacity(…)` in den Views verstreut.
    static let shadow = Color.black.opacity(0.10)
    static let shadowStrong = Color.black.opacity(0.16)
}

/// Der durchgehende Haupt-Knopf-Stil: limettengrüne Fläche, dunkler Text.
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
