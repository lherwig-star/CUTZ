import SwiftUI

/// Der Tag als Liste: Termine, Pausen und die freien Lücken dazwischen
/// — in der Reihenfolge, in der sie kommen.
///
/// Die Reihenfolge und die Lücken rechnet `DaySchedule` aus, die Höhen
/// `DayTimelineLayout`. Hier steht nur, wie es aussieht.
///
/// ── Warum ein simpler Stapel und kein Raster ──────────────
///
/// Vorher saßen die Kacheln über einen Versatz an ihrer echten
/// Uhrzeit, links daneben stand eine Stundenspalte. Das hat sich
/// überschnitten, sobald ein Termin kürzer war als seine Mindesthöhe
/// (die Begründung steht ausführlich in `DayTimelineLayout`).
///
/// In einem `VStack` kann das nicht passieren: SwiftUI stellt die
/// Kacheln untereinander, jede bekommt genau ihren Platz. Die Uhrzeit
/// steht dafür jetzt in jeder Kachel selbst — sie stand ohnehin schon
/// darin, die Spalte daneben war eine Wiederholung.
struct PartnerDayTimeline: View {

    let entries: [DayEntry]

    var onAddWalkIn: ((DayEntry) -> Void)? = nil
    var onOpenBooking: ((Booking) -> Void)? = nil

    var body: some View {
        VStack(spacing: DayTimelineLayout.spacing) {
            ForEach(entries) { entry in
                PartnerEntryCard(
                    entry: entry,
                    onAddWalkIn: onAddWalkIn,
                    onOpenBooking: onOpenBooking
                )
                .frame(height: DayTimelineLayout.height(for: entry))
            }
        }
    }
}
