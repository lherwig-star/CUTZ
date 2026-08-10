import Foundation

/// Rechnet aus den Bewertungen der einzelnen Barber die Gesamtnote des
/// Ladens.
///
/// ── Warum die Note aus dem Team kommt ─────────────────────
///
/// Beim Friseur sucht man sich nicht den Laden aus, sondern die Person.
/// Genau deshalb hat jeder Barber in CUTZ eine eigene Note. Wenn der
/// Laden daneben eine Gesamtnote trägt, die aus einer anderen Quelle
/// stammt, widersprechen sich beide sichtbar: oben steht 4,9 und
/// darunter zwei Barber mit 4,7 und 4,6. Das fällt sofort auf und
/// lässt beide Zahlen unglaubwürdig wirken.
///
/// Also wird die Gesamtnote abgeleitet statt danebengestellt.
///
/// ── Warum gewichtet und nicht einfach der Mittelwert ──────
///
/// Ein Barber mit 4,9 aus 200 Bewertungen und einer mit 3,0 aus zwei
/// ergeben nicht 3,95. Der Schnitt über alle abgegebenen Bewertungen
/// liegt bei 4,88 — und das ist die Zahl, die ein Kunde erwartet, wenn
/// er "Gesamtbewertung" liest. Ungewichtet könnten zwei Stimmen eines
/// Neulings die Note des ganzen Ladens kippen.
///
/// ── Warum eigener Typ ─────────────────────────────────────
///
/// Weil es Rechnung ist. Eine falsch gewichtete Note sieht auf dem
/// Bildschirm genauso plausibel aus wie eine richtige — man merkt es
/// nie. Deshalb steht sie hier und wird geprüft (`TeamRatingTests`).
enum TeamRating {

    /// Die gewichtete Gesamtnote, auf eine Nachkommastelle gerundet.
    ///
    /// Ohne Team oder ohne eine einzige Bewertung kommt 0 heraus — die
    /// App zeigt dann "Noch keine Bewertungen" statt einer erfundenen
    /// Zahl.
    static func average(of employees: [BarberEmployee]) -> Double {
        let votes = reviewCount(of: employees)
        guard votes > 0 else { return 0 }

        let sum = employees.reduce(0.0) { total, employee in
            total + employee.rating * Double(employee.reviewCount)
        }

        // Auf eine Nachkommastelle runden: Die App zeigt ohnehin nur
        // eine an, und ein gespeicherter Wert von 4,8399 würde bei
        // jedem Vergleich mit der angezeigten 4,8 auseinanderlaufen.
        return (sum / Double(votes) * 10).rounded() / 10
    }

    /// Wie viele Bewertungen das Team zusammen hat.
    static func reviewCount(of employees: [BarberEmployee]) -> Int {
        employees.reduce(0) { $0 + $1.reviewCount }
    }
}
