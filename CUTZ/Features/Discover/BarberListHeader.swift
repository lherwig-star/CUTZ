import SwiftUI

/// Die Zeile über jeder Barber-Liste: „5 Barber · Sofort · Filter".
///
/// ── Warum das ein eigener Baustein ist ────────────────────
///
/// Sie steht an zwei Stellen: über der hochziehbaren Liste auf der
/// Karte (`BarberListSheet`) und über den Suchergebnissen
/// (`SearchScreen`). Zweimal dieselbe Zeile zu bauen hieße, dass sie
/// beim nächsten Umbau an einer Stelle anders aussieht als an der
/// anderen — und dass „Sofort" hier etwas anderes tut als dort.
///
/// Der Baustein zeigt nur an und schaltet nichts selbst. Was beim
/// Antippen passiert, entscheidet der Bildschirm darüber.
struct BarberListHeader: View {

    /// Wie viele Barber gerade übrig sind.
    let count: Int

    /// Ist der Sofort-Filter an?
    var isAvailableNowActive = false

    /// Wie viele Filter gerade etwas einschränken — für das Abzeichen
    /// am Filter-Knopf.
    var activeFilterCount = 0

    let onToggleAvailableNow: () -> Void
    let onOpenFilter: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Text("\(count) Barber")
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(1)

            Spacer(minLength: 0)

            availableNowButton
            filterButton
        }
    }

    /// „Sofort" — der Knopf für den spontanen Fall.
    ///
    /// Steht bewusst NEBEN dem Filter und nicht darin: Wer jetzt gerade
    /// einen Haarschnitt braucht, soll mit einem Antippen die Liste auf
    /// das eingrenzen, was in den nächsten zwei Stunden geht. Genau
    /// dafür ist die App da.
    private var availableNowButton: some View {
        Button(action: onToggleAvailableNow) {
            HStack(spacing: 5) {
                Image(systemName: "bolt.fill")
                Text("Sofort")
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(availableNowBackground, in: Capsule())
            .foregroundStyle(availableNowForeground)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Nur sofort verfügbare Termine")
        .accessibilityAddTraits(isAvailableNowActive ? .isSelected : [])
    }

    private var availableNowBackground: Color {
        // `surfaceElevated`, nicht `surface`: Die Knöpfe liegen AUF dem
        // hellen Panel und müssen sich davon abheben, sonst sieht man
        // nicht mehr, dass man sie antippen kann.
        //
        // Eingeschaltet ist der Chip limettengrün — dieselbe Farbe, die
        // überall in der App "das hier ist ausgewählt" bedeutet. Vorher
        // war es das Systemgrün; das hieß dasselbe, sah aber aus wie von
        // woanders.
        isAvailableNowActive ? Theme.accent : Theme.surfaceElevated
    }

    private var availableNowForeground: Color {
        isAvailableNowActive ? Theme.accentForeground : Theme.textPrimary
    }

    private var filterButton: some View {
        Button(action: onOpenFilter) {
            HStack(spacing: 5) {
                Image(systemName: "slider.horizontal.3")
                Text("Filter")

                if activeFilterCount > 0 {
                    Text("\(activeFilterCount)")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundStyle(Theme.accentForeground)
                        .frame(width: 18, height: 18)
                        .background(Theme.accent, in: Circle())
                }
            }
            .font(.subheadline)
            .fontWeight(.medium)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(Theme.surfaceElevated, in: Capsule())
            .foregroundStyle(Theme.textPrimary)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    VStack(spacing: 20) {
        BarberListHeader(
            count: 5,
            onToggleAvailableNow: {}, onOpenFilter: {}
        )

        BarberListHeader(
            count: 2,
            isAvailableNowActive: true,
            activeFilterCount: 3,
            onToggleAvailableNow: {}, onOpenFilter: {}
        )
    }
    .padding()
    .background(Theme.background)
    .preferredColorScheme(.light)
}
