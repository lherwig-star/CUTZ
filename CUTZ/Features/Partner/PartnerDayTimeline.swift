import SwiftUI

/// Der Tag als Liste: Termine, Pausen und die freien Plätze
/// dazwischen — in der Reihenfolge, in der sie kommen.
///
/// Die Reihenfolge und die Lücken rechnet `DaySchedule` aus, die
/// einzelnen freien Startzeiten `FreeSlots`, die Höhen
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

    /// Wie lang die kürzeste Leistung des Ladens dauert.
    ///
    /// Bestimmt, welche freien Plätze überhaupt angeboten werden: In
    /// zehn Minuten geht nichts, wenn das Kürzeste zwanzig dauert.
    var shortestServiceMinutes: Int = FreeSlots.stepMinutes

    /// Wird mit dem gewählten Platz aufgerufen — von dort bis zum Ende
    /// der Lücke.
    var onAddWalkIn: ((DayEntry) -> Void)? = nil

    var onOpenBooking: ((Booking) -> Void)? = nil

    var body: some View {
        VStack(spacing: DayTimelineLayout.spacing) {
            ForEach(entries) { entry in
                PartnerEntryCard(
                    entry: entry,
                    freeSlots: FreeSlots.availability(
                        in: entry,
                        minimumMinutes: shortestServiceMinutes
                    ),
                    onPickSlot: { start in
                        // Vom angetippten Platz bis zum Ende der Lücke:
                        // So weiß das Eintrage-Blatt, wie viel Zeit
                        // wirklich zur Verfügung steht, und bietet nur
                        // Leistungen an, die auch hineinpassen.
                        onAddWalkIn?(
                            DayEntry(kind: .free, startsAt: start, endsAt: entry.endsAt)
                        )
                    },
                    onOpenBooking: onOpenBooking
                )
                .frame(height: DayTimelineLayout.height(for: entry))
            }
        }
    }
}
