import SwiftUI

/// Der Statistik-Tab: Wie läuft der Laden?
///
/// ── Warum ein eigener Tab und keine Kachel ────────────────
///
/// In der Übersicht war "Statistiken" einer von vier Knöpfen und
/// führte ins Leere. Als Kachel war er im Weg, als Menüpunkt hätte ihn
/// niemand gefunden. Zahlen schaut man nicht nebenbei an, sondern
/// bewusst — dafür ist ein Tab die richtige Größe.
///
/// Die Übersicht bleibt dadurch, was sie sein soll: der Tag von jetzt
/// bis Feierabend, ohne alles andere.
struct PartnerStatsScreen: View {

    @Environment(PartnerModel.self) private var partnerModel

    @State private var period: StatsPeriod = .week

    var body: some View {
        NavigationStack {
            Group {
                if partnerModel.shop == nil {
                    ContentUnavailableView(
                        "Kein Laden verknüpft",
                        systemImage: "storefront",
                        description: Text("Trag deinen Laden ein, dann siehst du hier deine Termine.")
                    )
                } else {
                    content
                }
            }
            .background(Theme.background)
            .navigationTitle("Statistiken")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Picker("Zeitraum", selection: $period) {
                    ForEach(StatsPeriod.allCases) { item in
                        Text(item.label).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                // Lime für den gewählten Zeitraum — im Entwurf ist das
                // die auffälligste Fläche des Bildschirms.
                //
                // Ausdrücklich hier und nicht von weiter oben geerbt: Die
                // Vorgabe für Antippbares ist die Tinte (siehe `CutzApp`),
                // weil Lime als Schrift auf Weiß nicht zu lesen ist. Als
                // Fläche mit dunkler Schrift darauf ist es genau richtig.
                .tint(Theme.accent)

                if stats.isEmpty {
                    emptyHint
                } else {
                    numbers
                    servicesSection
                }

                ratingSection
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
    }

    // MARK: - Die Zahlen

    /// Zwei mal zwei Kacheln.
    ///
    /// Kein Diagramm: Bei drei Terminen am Tag sagt eine Kurve nichts,
    /// was die Zahl daneben nicht schon sagt. Ein Diagramm lohnt sich
    /// erst, wenn genug Daten für einen Verlauf da sind — und die
    /// entstehen frühestens in Phase 2 mit echten Buchungen.
    private var numbers: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                tile(value: String(stats.bookingCount), label: "Termine")
                tile(value: stats.revenueFormatted, label: "Umsatz")
            }

            HStack(spacing: 10) {
                tile(value: String(stats.customerCount), label: "Kunden")
                tile(value: stats.bookedText, label: "Gebuchte Zeit")
            }

            if stats.cancelledCount > 0 {
                Label {
                    Text(AppText.format("stats.cancelled", stats.cancelledCount))
                } icon: {
                    Image(systemName: "xmark.circle")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Text("Der Umsatz ist geschätzt: gebuchte Leistungen mal aktueller Preis.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func tile(value: String, label: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(.title2.weight(.semibold))
                .minimumScaleFactor(0.6)
                .lineLimit(1)

            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Theme.surfaceElevated,
                    in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Leistungen

    @ViewBuilder
    private var servicesSection: some View {
        let ranked = stats.services

        if !ranked.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("Gefragteste Leistungen")
                    .font(.headline)

                // Der Balken zeigt den Abstand zur häufigsten Leistung.
                // Ohne ihn müsste man "8×" und "3×" im Kopf ins
                // Verhältnis setzen.
                let most = ranked.first?.count ?? 1

                ForEach(ranked.prefix(5)) { item in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(item.name)
                                .font(.subheadline)
                                .lineLimit(1)

                            Spacer(minLength: 8)

                            Text(AppText.format("stats.serviceCount", item.count))
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                        }

                        ProgressView(value: Double(item.count), total: Double(max(1, most)))
                            .progressViewStyle(.linear)
                            // Lime-Balken auf hellgrauer Schiene, wie im
                            // Entwurf. Ein Balken ist eine Fläche — hier
                            // ist Lime richtig.
                            .tint(Theme.accent)
                    }
                }
            }
            .padding(16)
            .background(Theme.surface,
                        in: RoundedRectangle(cornerRadius: 20))
        }
    }

    // MARK: - Bewertung

    /// Die Bewertung steht hier und nicht mehr als Kachel in der
    /// Übersicht. Sie ist eine Zahl über den Laden, keine Aufgabe für
    /// heute.
    @ViewBuilder
    private var ratingSection: some View {
        if let shop = partnerModel.shop {
            VStack(alignment: .leading, spacing: 8) {
                Text("Bewertung")
                    .font(.headline)

                if shop.reviewCount == 0 {
                    Text("Noch keine Bewertungen. Sie kommen von deinen Kunden über CUTZ.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    HStack(spacing: 10) {
                        Text(AppText.number(shop.averageRating))
                            .font(.largeTitle.weight(.semibold))

                        // Die Zahl steht schon groß daneben, deshalb
                        // hier nur die Sterne und die Anzahl.
                        RatingStars(
                            rating: shop.averageRating,
                            reviewCount: shop.reviewCount,
                            showsNumber: false
                        )
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Theme.surface,
                        in: RoundedRectangle(cornerRadius: 20))
        }
    }

    private var emptyHint: some View {
        ContentUnavailableView(
            "Noch keine Zahlen",
            systemImage: "chart.bar",
            description: Text("Sobald Termine gebucht werden, steht hier, wie es läuft.")
        )
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }

    // MARK: - Rechnen

    private var stats: PartnerStats {
        PartnerStats.from(
            bookings: partnerModel.bookings,
            services: partnerModel.shop?.services ?? [],
            from: period.start(),
            to: .now
        )
    }
}
