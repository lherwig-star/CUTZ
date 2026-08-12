import SwiftUI

/// Die vier Kacheln unter dem Kopfbereich.
///
/// Bewusst genau vier und in einer Reihe: Sie sollen mit dem Daumen
/// erreichbar sein, ohne zu scrollen.
///
/// ── Was sich gegenüber der ersten Fassung geändert hat ────
///
/// Vorher standen hier Statistiken, Bewertungen, Services und
/// Einstellungen — und drei davon taten nichts, weil es die
/// Bildschirme dahinter noch nicht gab.
///
/// Jetzt führt jede Kachel irgendwohin:
///
/// | Bewertungen   | was Kunden geschrieben haben |
/// | Services      | Leistungen und Preise        |
/// | Öffnungszeiten| der Regelfall pro Wochentag  |
/// | Kunden        | wer schon da war             |
///
/// Statistiken sind kein Knopf mehr, sondern ein eigener Tab —
/// Zahlen schaut man bewusst an und nicht im Vorbeigehen.
struct PartnerQuickTiles: View {

    /// Die Gesamtnote des Ladens. Steht direkt auf der Kachel, weil das
    /// der Wert ist, nach dem Friseure als Erstes schauen.
    let averageRating: Double

    var onReviews: () -> Void
    var onServices: () -> Void
    var onOpeningHours: () -> Void
    var onCustomers: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            tile(symbol: "star",
                 title: "Bewertungen",
                 detail: averageRating > 0 ? AppText.number(averageRating) : "—",
                 action: onReviews)

            tile(symbol: "scissors", title: "Services", action: onServices)
            tile(symbol: "clock", title: "Öffnungszeiten", action: onOpeningHours)
            tile(symbol: "person.2", title: "Kunden", action: onCustomers)
        }
    }

    private func tile(
        symbol: String,
        title: LocalizedStringKey,
        detail: String? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.title3)

                Text(title)
                    .font(.caption2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                if let detail {
                    Text(detail)
                        .font(.caption.weight(.semibold))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 88)
            // `Theme` statt Systemfarbe — die Kacheln sollen wie die
            // Chips überall in der App aussehen, nicht wie iOS.
            .background(Theme.surfaceElevated, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PartnerQuickTiles(
        averageRating: 4.9,
        onReviews: {}, onServices: {}, onOpeningHours: {}, onCustomers: {}
    )
    .padding()
    .preferredColorScheme(.light)
}
