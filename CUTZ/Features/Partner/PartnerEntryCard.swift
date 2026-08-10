import SwiftUI

/// Eine Kachel in der Tagesleiste — Termin, Pause oder freie Lücke.
///
/// Alle drei sehen absichtlich verschieden aus, nicht nur verschieden
/// beschriftet:
///
/// | Termin      | gefüllt, heller Balken links, Name fett |
/// | Pause       | gedämpft, kein Balken                   |
/// | freie Lücke | nur eine flache gestrichelte Zeile      |
///
/// So erfasst man den Tag, ohne zu lesen. Vorher trug jeder Termin
/// zusätzlich ein grünes "Bestätigt" — das steht jetzt nicht mehr da.
/// Ein Hinweis, der an jedem einzelnen Eintrag hängt, unterscheidet
/// nichts mehr und ist nur noch Rauschen. Sichtbar wird ein Zustand
/// erst, wenn er vom Normalfall abweicht.
struct PartnerEntryCard: View {

    let entry: DayEntry

    /// Wird beim Antippen einer freien Lücke aufgerufen — dort trägt
    /// der Friseur die Laufkundschaft ein.
    var onAddWalkIn: ((DayEntry) -> Void)? = nil

    /// Wird beim Antippen eines Termins aufgerufen.
    var onOpenBooking: ((Booking) -> Void)? = nil

    var body: some View {
        switch entry.kind {
        case .booking(let booking): bookingCard(booking)
        case .blocked(let block):   blockedCard(block)
        case .free:                 freeCard
        }
    }

    // MARK: - Termin

    private func bookingCard(_ booking: Booking) -> some View {
        Button {
            onOpenBooking?(booking)
        } label: {
            HStack(spacing: 12) {
                timeColumn

                VStack(alignment: .leading, spacing: 3) {
                    // Der Name steht oben und fett. Die Frage am
                    // Friseurstuhl lautet "wer kommt jetzt?" — die
                    // Leistung sieht man spätestens, wenn der Kunde
                    // sitzt.
                    Text(booking.customerName.isEmpty
                         ? AppText.string("Ohne Namen")
                         : booking.customerName)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)

                    Text(booking.serviceName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.forward")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .background(Color(.secondarySystemBackground),
                        in: RoundedRectangle(cornerRadius: 12))
            .overlay(alignment: .leading) { accentBar }
        }
        .buttonStyle(.plain)
    }

    /// Der farbige Streifen am Anfang der Kachel.
    ///
    /// `.leading` und nicht `.left`: Auf Arabisch sitzt er dadurch
    /// rechts, dort, wo dann auch der Text beginnt.
    private var accentBar: some View {
        Capsule()
            .fill(Color.accentColor)
            .frame(width: 3)
            .padding(.vertical, 8)
            .padding(.leading, 4)
    }

    // MARK: - Pause und Sperre

    private func blockedCard(_ block: TimeBlock) -> some View {
        HStack(spacing: 12) {
            timeColumn

            Text(block.title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .lineLimit(1)

            Spacer(minLength: 0)

            Image(systemName: "nosign")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color(.tertiarySystemBackground).opacity(0.6),
                    in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Freie Lücke

    private var freeCard: some View {
        Button {
            onAddWalkIn?(entry)
        } label: {
            HStack(spacing: 8) {
                Text(entry.timeRangeText)
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.tertiary)

                Text("Frei")
                    .font(.caption)
                    .foregroundStyle(.tertiary)

                Spacer(minLength: 0)

                // Der Knopf für Laufkundschaft. Direkt in der Lücke und
                // nicht in einem Menü versteckt: Jemand steht im Laden
                // und wartet — das muss mit einem Griff gehen.
                Image(systemName: "plus")
                    .font(.caption.weight(.semibold))
                    .frame(width: 24, height: 24)
                    .background(Color(.secondarySystemBackground), in: Circle())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        Color.secondary.opacity(0.25),
                        style: StrokeStyle(lineWidth: 1, dash: [5, 4])
                    )
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Termin von Hand eintragen")
    }

    // MARK: - Gemeinsame Bausteine

    /// Anfang und Ende untereinander, in fester Breite.
    ///
    /// Feste Breite, damit die Uhrzeiten aller Kacheln bündig
    /// untereinander stehen — sonst rutscht die Spalte bei "09:00"
    /// und "11:30" hin und her. `monospacedDigit` sorgt dafür, dass
    /// auch die Ziffern gleich breit sind.
    private var timeColumn: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(AvailabilityText.timeText(for: entry.startsAt))
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()

            Text(AvailabilityText.timeText(for: entry.endsAt))
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .monospacedDigit()
        }
        .frame(width: 46, alignment: .leading)
    }
}

#Preview {
    // 9:00 an einem beliebigen Tag — die Vorschau soll immer gleich
    // aussehen, egal wann man sie öffnet.
    let nine = Calendar.current.startOfDay(for: .now).addingTimeInterval(9 * 3600)
    let halfPast = nine.addingTimeInterval(30 * 60)
    let noon = nine.addingTimeInterval(3 * 3600)

    let booking = Booking(
        id: UUID(), shopID: UUID(), shopName: "One Hair", shopAddress: "",
        serviceID: UUID(), serviceName: "Herrenhaarschnitt",
        customerName: "Max Müller", startsAt: nine, durationMinutes: 30
    )

    let entries = [
        DayEntry(kind: .booking(booking), startsAt: nine, endsAt: halfPast),
        DayEntry(kind: .free, startsAt: halfPast, endsAt: noon),
        DayEntry(
            kind: .blocked(TimeBlock(shopID: UUID(), startsAt: noon,
                                     endsAt: noon.addingTimeInterval(3600))),
            startsAt: noon,
            endsAt: noon.addingTimeInterval(3600)
        )
    ]

    return VStack(spacing: DayTimelineLayout.spacing) {
        ForEach(entries) { entry in
            PartnerEntryCard(entry: entry)
                .frame(height: DayTimelineLayout.height(for: entry))
        }
    }
    .padding()
    .preferredColorScheme(.dark)
}
