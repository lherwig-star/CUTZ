import SwiftUI

/// Die Suche, die sich über den Entdecken-Screen legt.
///
/// ── Dieselbe Liste wie unten, nur durchsuchbar ────────────
///
/// Die Suche zeigt von Anfang an ALLE Barber — dieselben, in derselben
/// Reihenfolge, mit derselben Kopfzeile („5 Barber · Sofort · Filter")
/// wie die hochziehbare Liste auf der Karte. Wer tippt, grenzt die
/// Liste ein; wer nichts tippt, sieht sie vollständig.
///
/// Vorher stand hier bei leerem Feld nur der Hinweis „Suche nach einem
/// Barber…". Das ist eine Sackgasse: Man öffnet die Suche, sieht
/// nichts und muss erst raten, was es überhaupt gibt.
///
/// ── Warum die Filter geteilt werden und nicht kopiert ─────
///
/// Der `filter` ist eine Bindung auf denselben Wert, mit dem auch
/// Karte und untere Liste arbeiten. Schaltet man hier „Sofort" ein,
/// gilt das nach dem Schließen auch dort. Zwei getrennte Filtersätze
/// wären schlimmer als keine: Man stellt etwas ein, macht die Suche zu
/// und die Liste zeigt etwas anderes.
///
/// Gesucht wird in Name, Beschreibung, Straße, Stadt und Postleitzahl.
/// Die Vergleichslogik liegt in `BarberSearch`.
struct SearchScreen: View {

    /// Die bereits gefilterten und sortierten Barber. Das Filtern
    /// erledigt `DiscoverScreen` — dort steht es ohnehin schon für die
    /// Karte, und zweimal dieselbe Rechnung wäre zweimal Gelegenheit,
    /// sie unterschiedlich zu machen.
    let shops: [Barbershop]

    @Binding var filter: BarberFilter

    /// Wie viele Barber eine bestimmte Filtereinstellung übrig ließe.
    /// Das Filter-Blatt zeigt die Zahl schon vor dem Bestätigen an.
    let resultCount: (BarberFilter) -> Int

    /// Wird aufgerufen, wenn ein Ergebnis angetippt wurde.
    let onSelectShop: (Barbershop) -> Void

    @Environment(AppModel.self) private var appModel
    @Environment(\.dismiss) private var dismiss

    @State private var query = ""
    @State private var isFilterShown = false

    /// Sorgt dafür, dass die Tastatur beim Öffnen sofort da ist.
    /// Wer die Suche antippt, will tippen — nicht erst nochmal zielen.
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchField

                BarberListHeader(
                    count: results.count,
                    isAvailableNowActive: filter.onlyAvailableNow,
                    activeFilterCount: filter.activeCount,
                    onToggleAvailableNow: toggleAvailableNow,
                    onOpenFilter: { isFilterShown = true }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 10)

                if results.isEmpty {
                    noResults
                } else {
                    resultList
                }
            }
            .background(Theme.background)
            .navigationTitle("Suche")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fertig") { dismiss() }
                }
            }
        }
        // Ein Blatt über einem Blatt. Das ist Absicht: Die Sortierung
        // steht im Filter, und wer in der Suche sortieren will, soll
        // dafür nicht erst die Suche schließen müssen.
        .sheet(isPresented: $isFilterShown) {
            FilterSheet(filter: $filter, resultCount: resultCount)
        }
        .onAppear { isFieldFocused = true }
    }

    // MARK: - Bestandteile

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Theme.textSecondary)

            TextField("Barber oder Ort suchen", text: $query)
                .focused($isFieldFocused)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .foregroundStyle(Theme.textPrimary)
                .submitLabel(.search)

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.textSecondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Eingabe löschen")
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Theme.surface, in: Capsule())
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private var resultList: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(results) { shop in
                    Button {
                        onSelectShop(shop)
                    } label: {
                        BarberCard(
                            shop: shop,
                            distanceInMeters: appModel.distance(to: shop),
                            nextSlot: appModel.nextSlots[shop.id]
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
    }

    /// Leer kann jetzt zwei Gründe haben — die Suche oder die Filter.
    /// Beides zu verwechseln wäre ärgerlich: Im einen Fall tippt man
    /// weiter, im anderen schaltet man einen Filter aus.
    @ViewBuilder
    private var noResults: some View {
        if query.isEmpty {
            ContentUnavailableView(
                "Zu streng gefiltert",
                systemImage: "line.3.horizontal.decrease.circle",
                description: Text("Nimm einen Filter zurück, dann tauchen wieder Barber auf.")
            )
        } else {
            ContentUnavailableView.search(text: query)
        }
    }

    // MARK: - Ergebnisse

    /// Erst filtern und sortieren (das ist schon passiert), dann
    /// suchen. `BarberSearch.match` behält die Reihenfolge bei, die
    /// eingestellte Sortierung überlebt die Suche also.
    private var results: [Barbershop] {
        BarberSearch.match(query: query, in: shops)
    }

    private func toggleAvailableNow() {
        withAnimation(.snappy) {
            filter.onlyAvailableNow.toggle()
        }
    }
}

#Preview {
    SearchScreen(
        shops: MockData.shops,
        // Ausgeschrieben statt `.none` — sonst könnte man es für das
        // `nil` eines Optionals halten.
        filter: .constant(BarberFilter.none),
        resultCount: { _ in 0 },
        onSelectShop: { _ in }
    )
    .environment(AppModel())
}
