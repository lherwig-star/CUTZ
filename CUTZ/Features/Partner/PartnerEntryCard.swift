import SwiftUI

/// Eine Kachel in der Tagesleiste — Termin, Pause oder freie Lücke.
///
/// Alle drei sehen absichtlich verschieden aus, nicht nur verschieden
/// beschriftet:
///
/// | Termin      | gefüllt, heller Balken links, Name fett   |
/// | Pause       | gedämpft, kein Balken                     |
/// | freie Lücke | gestrichelt, darin die Uhrzeiten zum Tippen |
///
/// So erfasst man den Tag, ohne zu lesen. Vorher trug jeder Termin
/// zusätzlich ein grünes "Bestätigt" — das steht jetzt nicht mehr da.
/// Ein Hinweis, der an jedem einzelnen Eintrag hängt, unterscheidet
/// nichts mehr und ist nur noch Rauschen. Sichtbar wird ein Zustand
/// erst, wenn er vom Normalfall abweicht.
struct PartnerEntryCard: View {

    let entry: DayEntry

    /// Was in einer freien Lücke möglich ist. Rechnet `FreeSlots` aus,
    /// die Kachel zeigt es nur. Bei Terminen und Pausen ohne Bedeutung.
    var freeSlots: FreeSlots.Availability = .tooShort

    /// Wird mit der angetippten Startzeit aufgerufen — dort trägt der
    /// Friseur die Laufkundschaft ein.
    var onPickSlot: ((Date) -> Void)? = nil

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
            .background(Theme.surfaceElevated,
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
            .fill(Theme.accentInk)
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
        .background(Theme.surface,
                    in: RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Freie Lücke

    /// Die Lücke mit ihren einzelnen Plätzen.
    ///
    /// Nicht ein Knopf für die ganze Lücke, sondern einer je Uhrzeit.
    /// Vorher stand hier "09:20 – 10:30 Frei" mit einem Plus daneben —
    /// damit musste sich der Friseur selbst überlegen, wann darin ein
    /// Termin anfangen kann. Jetzt tippt er die Uhrzeit an, die er
    /// vergeben will, und füllt sie aus.
    private var freeCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Text(entry.timeRangeText)
                    .font(.caption)
                    .monospacedDigit()

                Text("Frei")
                    .font(.caption)

                Spacer(minLength: 0)
                // Der frühere Plus-Knopf ist weg: Eingetragen wird über
                // die Uhrzeiten-Felder darunter, nicht mehr pauschal in
                // die ganze Lücke.
            }
            .foregroundStyle(.tertiary)

            switch freeSlots {
            case .slots(let starts):
                slotGrid(starts)
            case .tooShort:
                hint("Zu kurz für einen Termin")
            case .over:
                hint("Vorbei")
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    Color.secondary.opacity(0.25),
                    style: StrokeStyle(lineWidth: 1, dash: [5, 4])
                )
        )
    }

    /// Die Erklärung, warum hier nichts anzutippen ist.
    private func hint(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.tertiary)
    }

    /// Die Plätze als Raster.
    ///
    /// `adaptive` heißt: SwiftUI legt so viele Felder nebeneinander,
    /// wie bei der Mindestbreite hineinpassen, und bricht selbst um.
    /// Auf einem kleinen iPhone sind das drei, auf einem großen vier —
    /// ohne dass wir das ausrechnen müssen.
    private func slotGrid(_ starts: [Date]) -> some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 68), spacing: 6)],
            spacing: 6
        ) {
            ForEach(starts, id: \.self) { start in
                Button {
                    onPickSlot?(start)
                } label: {
                    Text(AvailabilityText.timeText(for: start))
                        .font(.footnote.weight(.medium))
                        .monospacedDigit()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        // `Theme` statt Systemfarbe — die Felder sollen
                        // wie alle Chips der App aussehen, nicht wie iOS.
                        .background(Theme.surfaceElevated,
                                    in: RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    AppText.format("partner.addAt", AvailabilityText.timeText(for: start))
                )
            }
        }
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
            PartnerEntryCard(
                entry: entry,
                freeSlots: FreeSlots.availability(in: entry, minimumMinutes: 20, now: nine)
            )
            .frame(height: DayTimelineLayout.height(for: entry))
        }
    }
    .padding()
    .preferredColorScheme(.light)
}
