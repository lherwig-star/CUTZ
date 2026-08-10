import SwiftUI

/// Der Startbildschirm der Friseurseite: Was ist heute los?
///
/// ── Warum genau das hier vorn steht ───────────────────────
///
/// Ein Friseur steht, hat die Hände voll und das Telefon in der Hose.
/// Der Bildschirm, den er zwanzigmal am Tag kurz aufmacht, beantwortet
/// genau eine Frage: Wer kommt als Nächstes?
///
/// Deshalb ist der Tagesplan das größte Element. Alles, was Eingabe
/// verlangt, liegt eine Ebene tiefer — während der Arbeit pflegt
/// niemand Daten.
///
/// ── Was hier früher zu viel war ───────────────────────────
///
/// Über dem Tagesplan standen vier Kacheln: Statistiken, Bewertungen,
/// Services, Einstellungen. Drei davon führten ins Leere, und keine
/// gehörte zu der Frage, wegen der man den Bildschirm aufmacht.
/// Statistiken sind jetzt ein eigener Tab, Services und Einstellungen
/// stehen im Profil. An der Stelle steht heute die Antwort auf "wie
/// voll ist mein Tag" — drei Zahlen statt vier Knöpfen.
///
/// Und den Kalender-Tab gibt es nicht mehr. Er zeigte denselben
/// Tagesplan noch einmal, nur mit dem Knopf zum Sperren. Der Knopf
/// steht jetzt hier, direkt unter dem Plan.
struct PartnerOverviewScreen: View {

    @Environment(AppModel.self) private var appModel
    @Environment(PartnerModel.self) private var partnerModel

    @State private var showsNotifications = false
    @State private var isBlockingTime = false
    @State private var walkInSlot: DayEntry?

    var body: some View {
        NavigationStack {
            Group {
                if let shop = partnerModel.shop {
                    content(shop: shop)
                } else if partnerModel.isLoading {
                    ProgressView()
                } else {
                    ContentUnavailableView(
                        "Kein Laden verknüpft",
                        systemImage: "storefront",
                        description: Text("Trag deinen Laden ein, dann siehst du hier deine Termine.")
                    )
                }
            }
            .background(Theme.background)
            .navigationTitle("Übersicht")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showsNotifications = true
                    } label: {
                        Image(systemName: "bell")
                    }
                    .accessibilityLabel("Benachrichtigungen")
                }
            }
        }
        .sheet(isPresented: $showsNotifications) { notificationsSheet }
        .sheet(isPresented: $isBlockingTime) {
            PartnerTimeBlockEditor(day: partnerModel.selectedDay)
        }
        .sheet(item: $walkInSlot) { slot in
            PartnerWalkInSheet(slot: slot)
        }
    }

    // MARK: - Inhalt

    private func content(shop: Barbershop) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PartnerShopHeader(
                    shop: shop,
                    isVerified: appModel.partner.status == .approved
                )

                dayCard
                blocksSection
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
    }

    private var dayCard: some View {
        // `@Bindable` erzeugt aus dem beobachteten Objekt Bindungen mit
        // `$` — der Wochenstreifen schreibt den gewählten Tag zurück.
        //
        // Muss GENAU HIER stehen, wo `$model` benutzt wird. Reicht man
        // das Objekt stattdessen als gewöhnlichen Parameter durch, ist
        // es drüben nur noch ein normaler Wert und `$` gibt es nicht
        // mehr — genau daran ist der erste Anlauf gescheitert.
        @Bindable var model = partnerModel

        return VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(dayTitle)
                    .font(.headline)

                Spacer()

                // Springt zurück auf heute. Wer drei Tage weitergeblättert
                // hat, will mit einem Griff zurück.
                if !Calendar.current.isDateInToday(model.selectedDay) {
                    Button {
                        model.selectedDay = .now
                    } label: {
                        HStack(spacing: 3) {
                            Text("Heute")
                            Image(systemName: "arrow.uturn.backward")
                        }
                        .font(.subheadline)
                    }
                }
            }

            PartnerWeekStrip(selectedDay: $model.selectedDay)

            summaryRow
            timeline(model: model)
        }
        .padding(16)
        .background(Theme.surface,
                    in: RoundedRectangle(cornerRadius: 20))
    }

    /// "Heute" oder "Montag, 11.08." — der gewählte Tag im Klartext.
    ///
    /// Der Wochenstreifen zeigt nur Kürzel und Zahl. Wer drei Tage
    /// weitergetippt hat, soll nicht raten müssen, wo er gelandet ist.
    private var dayTitle: String {
        let day = partnerModel.selectedDay

        if Calendar.current.isDateInToday(day) {
            return AppText.string("Heute")
        }

        return AppText.format(
            "partner.dayTitle",
            AvailabilityText.longWeekday(of: day),
            AvailabilityText.dayAndMonth(of: day)
        )
    }

    // MARK: - Die drei Zahlen

    /// Wie voll der gewählte Tag ist.
    ///
    /// Steht über dem Plan, weil man sie im Vorbeigehen erfassen kann —
    /// der Plan darunter verlangt schon Lesen.
    @ViewBuilder
    private var summaryRow: some View {
        let entries = partnerModel.entriesForSelectedDay

        if !entries.isEmpty {
            let summary = PartnerDaySummary.from(entries: entries)

            HStack(spacing: 0) {
                figure(value: String(summary.bookingCount), label: "Termine")
                figure(value: summary.bookedText, label: "Gebucht")
                figure(value: summary.freeText, label: "Frei")
            }
        }
    }

    private func figure(value: String, label: LocalizedStringKey) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.subheadline.weight(.semibold))
                .minimumScaleFactor(0.7)
                .lineLimit(1)

            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Der Tagesplan

    @ViewBuilder
    private func timeline(model: PartnerModel) -> some View {
        let entries = model.entriesForSelectedDay

        if entries.isEmpty {
            // Ruhetag. Ein leerer Plan wäre missverständlich — er sähe
            // aus, als wäre alles frei.
            ContentUnavailableView(
                "An diesem Tag geschlossen",
                systemImage: "moon.zzz",
                description: Text("Öffnungszeiten änderst du im Profil.")
            )
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
        } else {
            PartnerDayTimeline(
                entries: entries,
                onAddWalkIn: { walkInSlot = $0 },
                onOpenBooking: { _ in }
            )

            // Sichtbar unter dem Plan und nicht in einem Menü: Wer
            // "Freitag mache ich früher zu" denkt, sieht gerade den
            // Freitag an.
            Button {
                isBlockingTime = true
            } label: {
                Label("Zeit sperren", systemImage: "nosign")
                    .font(.subheadline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Theme.surfaceElevated,
                                in: RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Gesperrte Zeiten

    /// Die Sperren dieses Tages, damit man sie auch wieder loswird.
    ///
    /// Im Plan darüber sieht man sie zwar, kann sie dort aber nicht
    /// entfernen — eine Kachel zum Wischen wäre bei einer
    /// Viertelstunde zu klein.
    @ViewBuilder
    private var blocksSection: some View {
        let blocks = blocksForSelectedDay

        if !blocks.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Gesperrte Zeiten")
                    .font(.headline)

                ForEach(blocks) { block in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(block.title)
                                .font(.subheadline.weight(.medium))

                            Text(AvailabilityText.timeText(for: block.startsAt)
                                 + " – "
                                 + AvailabilityText.timeText(for: block.endsAt))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Button(role: .destructive) {
                            Task { await partnerModel.removeTimeBlock(block) }
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Sperre entfernen")
                    }
                    .padding(12)
                    .background(Theme.surfaceElevated,
                                in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }

    private var blocksForSelectedDay: [TimeBlock] {
        let calendar = Calendar.current
        return partnerModel.timeBlocks
            .filter { calendar.isDate($0.startsAt, inSameDayAs: partnerModel.selectedDay) }
            .sorted { $0.startsAt < $1.startsAt }
    }

    // MARK: - Benachrichtigungen

    private var notificationsSheet: some View {
        NavigationStack {
            // Ehrlich leer statt mit erfundenen Meldungen gefüllt.
            // Push-Nachrichten brauchen einen Server und das
            // kostenpflichtige Apple-Programm — beides gibt es noch nicht.
            ContentUnavailableView(
                "Keine Benachrichtigungen",
                systemImage: "bell.slash",
                description: Text("Sobald jemand bucht oder absagt, steht es hier.")
            )
            .navigationTitle("Benachrichtigungen")
            .navigationBarTitleDisplayMode(.inline)
            .background(Theme.background)
        }
        .presentationDetents([.medium])
    }
}
