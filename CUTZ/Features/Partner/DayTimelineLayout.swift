import Foundation
import CoreGraphics

/// Wie hoch eine Kachel in der Tagesleiste wird.
///
/// ── Warum die Kacheln unterschiedlich hoch sind ───────────
///
/// Man könnte alle Einträge gleich groß untereinander stellen. Dann
/// sähen eine Viertelstunde und zwei Stunden aber identisch aus — und
/// genau darum geht es hier: Ein Friseur will auf einen Blick sehen,
/// ob der Nachmittag voll ist oder ob noch etwas hineinpasst.
///
/// ── Warum es KEINE Uhrzeitenspalte mehr gibt ──────────────
///
/// Die erste Fassung hat jede Kachel an ihre echte Uhrzeit gesetzt
/// (`offset`) und daneben eine Stundenleiste gezeichnet. Das klingt
/// richtig, ging aber schief: Eine Kachel darf nicht beliebig flach
/// werden, sonst passt kein Text hinein — also gab es eine
/// Mindesthöhe. Ein Termin über 20 Minuten war damit 58 Punkte hoch,
/// maßstäblich hätte er aber nur 21 Punkte gedurft. Die überzähligen
/// 37 Punkte ragten in den nächsten Eintrag hinein, und im Bildschirm
/// überlappten sich "Bart trimmen" und die freie Lücke danach.
///
/// Beides zugleich geht nicht: entweder millimetergenau am Lineal oder
/// lesbar. Deshalb liegen die Kacheln jetzt schlicht untereinander
/// (siehe `PartnerDayTimeline`) und tragen ihre Uhrzeit selbst. Die
/// Höhe bleibt ein Hinweis auf die Dauer, ist aber nicht mehr die
/// alleinige Quelle der Wahrheit. Überschneidungen sind damit nicht
/// mehr nur behoben, sondern gar nicht mehr möglich.
///
/// ── Warum das ein eigener Typ ist ─────────────────────────
///
/// Weil es Rechnung ist, keine Darstellung — und Rechnung lässt sich
/// ohne Bildschirm prüfen.
enum DayTimelineLayout {

    /// Höhe, die eine volle Stunde bekommt.
    static let hourHeight: CGFloat = 64

    /// Darunter wird kein Termin gezeichnet, egal wie kurz er ist.
    ///
    /// Zwei Zeilen Text (Name und Leistung) plus Innenabstand brauchen
    /// so viel Platz. Ab hier gewinnt Lesbarkeit gegen Maßstabstreue.
    static let minimumHeight: CGFloat = 58

    /// Darüber wächst keine Kachel mehr.
    ///
    /// Eine Färbung dauert zweieinhalb Stunden. Ohne Deckel füllte
    /// dieser eine Termin den halben Bildschirm, obwohl mehr als Name,
    /// Zeit und Leistung ohnehin nicht darin steht.
    static let maximumHeight: CGFloat = 148

    /// Abstand zwischen zwei Kacheln.
    static let spacing: CGFloat = 8

    /// Wie hoch die Kachel wird — oder `nil`, wenn sie selbst
    /// entscheidet.
    ///
    /// `nil` gilt für freie Lücken: Sie zeigen die einzelnen
    /// Startzeiten als antippbare Felder, und davon passen mal drei
    /// und mal zwölf hinein. Eine feste Höhe würde sie abschneiden.
    ///
    /// Der Rückgabetyp ist genau deshalb optional: `.frame(height:)`
    /// nimmt ein `CGFloat?` entgegen und lässt die Höhe bei `nil` in
    /// Ruhe. So braucht die View keine Fallunterscheidung.
    static func height(for entry: DayEntry) -> CGFloat? {
        if case .free = entry.kind {
            return nil
        }

        let exact = CGFloat(entry.durationMinutes) / 60 * hourHeight
        return min(maximumHeight, max(minimumHeight, exact))
    }
}
