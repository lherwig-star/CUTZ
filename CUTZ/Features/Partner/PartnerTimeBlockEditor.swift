import SwiftUI

/// Zeit sperren: Mittagspause, früherer Feierabend, Urlaub.
///
/// ── Warum es diesen Bildschirm überhaupt gibt ─────────────
///
/// Ohne ihn lügt der Kalender. Der Friseur macht Mittwoch früher zu,
/// die App verkauft trotzdem einen Termin um 17:00, und der Kunde
/// steht vor verschlossener Tür. Das passiert genau einmal — danach
/// ist er weg.
///
/// Die Öffnungszeiten im Profil taugen dafür nicht: Die beschreiben
/// den Regelfall. Für einen einzelnen Tag müsste man sie umschreiben
/// und danach wieder zurück.
struct PartnerTimeBlockEditor: View {

    /// Der Tag, auf dem der Kalender gerade steht.
    let day: Date

    @Environment(PartnerModel.self) private var partnerModel
    @Environment(\.dismiss) private var dismiss

    @State private var reason: TimeBlock.Reason = .pause
    @State private var repetition: TimeBlock.Repetition = .once
    @State private var startsAt = Date()
    @State private var endsAt = Date()

    /// Urlaub geht über ganze Tage, eine Pause über Stunden. Bei
    /// mehreren Tagen wären zwei Uhrzeiten unsinnig.
    @State private var lastsAllDay = false

    @State private var note = ""

    private var isValid: Bool { endsAt > startsAt }

    var body: some View {
        NavigationStack {
            Form {
                Section("Grund") {
                    Picker("Grund", selection: $reason) {
                        ForEach(TimeBlock.Reason.allCases) { item in
                            Text(item.label).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    // Lime für das Gewählte — wie jeder Segment-Schalter
                    // in der App.
                    .tint(Theme.accent)
                }

                Section {
                    // Eingeschaltet heißt Lime, wie bei allen Schaltern.
                    Toggle("Ganzer Tag", isOn: $lastsAllDay)
                        .tint(Theme.accent)

                    if lastsAllDay {
                        DatePicker("Von", selection: $startsAt, displayedComponents: .date)
                        DatePicker("Bis", selection: $endsAt, displayedComponents: .date)
                    } else {
                        DatePicker("Beginn", selection: $startsAt,
                                   displayedComponents: [.date, .hourAndMinute])
                        DatePicker("Ende", selection: $endsAt,
                                   displayedComponents: [.date, .hourAndMinute])
                    }
                } footer: {
                    if !isValid {
                        Text("Das Ende muss nach dem Beginn liegen.")
                            .foregroundStyle(.red)
                    } else {
                        Text("In dieser Zeit bietet CUTZ deinen Kunden keine Termine an.")
                    }
                }

                repetitionSection

                Section("Notiz") {
                    TextField("Optional, z. B. Fortbildung", text: $note)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .listRowBackground(Theme.surface)
            .navigationTitle("Zeit sperren")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Abbrechen") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Sperren") {
                        Task { await save() }
                    }
                    .disabled(!isValid)
                }
            }
        }
        .onAppear(perform: setDefaults)
    }

    /// Wiederholt sich die Sperre?
    ///
    /// ── Warum das der wichtigste Teil dieses Bildschirms ist ──
    ///
    /// Die Mittagspause ist jeden Tag dieselbe. Ohne Wiederholung
    /// müsste der Friseur sie 250-mal im Jahr von Hand eintragen —
    /// nach der zweiten Woche macht das niemand mehr, und der Kalender
    /// verkauft wieder Termine, die es nicht gibt.
    ///
    /// Bei "Ganzer Tag" gibt es die Auswahl nicht: Ein Urlaub, der
    /// sich jede Woche wiederholt, ist kein Urlaub. Mehrtägige Sperren
    /// trägt man als Zeitraum ein, nicht als Wiederholung.
    @ViewBuilder
    private var repetitionSection: some View {
        if !lastsAllDay {
            // Überschrift über `header:` und nicht als erster Parameter:
            // `Section("Titel") { … } footer: { … }` gibt es in SwiftUI
            // nicht — entweder Titel ODER die beiden Blöcke.
            Section {
                Picker("Wiederholung", selection: $repetition) {
                    ForEach(TimeBlock.Repetition.allCases) { item in
                        Text(item.label).tag(item)
                    }
                }
                .pickerStyle(.segmented)
                .tint(Theme.accent)
                .labelsHidden()
            } header: {
                Text("Wiederholung")
            } footer: {
                if repetition != .once {
                    Text("Gilt ab dem gewählten Tag, bis du die Sperre wieder löschst.")
                }
            }
        }
    }

    /// Vorbelegt mit einer Mittagspause an dem Tag, den man gerade
    /// ansieht. Das ist der häufigste Fall — und wer etwas anderes
    /// will, ändert zwei Felder statt vier.
    private func setDefaults() {
        let midnight = Calendar.current.startOfDay(for: day)
        startsAt = midnight.addingTimeInterval(12 * 3600)
        endsAt = midnight.addingTimeInterval(13 * 3600)
    }

    private func save() async {
        guard let shopID = partnerModel.shop?.id else { return }

        // Bei "ganzer Tag" von Mitternacht bis Mitternacht des
        // Folgetages — sonst bliebe der letzte Abend offen.
        let calendar = Calendar.current
        let from = lastsAllDay ? calendar.startOfDay(for: startsAt) : startsAt
        let to: Date = {
            guard lastsAllDay else { return endsAt }
            let endOfDay = calendar.startOfDay(for: endsAt)
            return calendar.date(byAdding: .day, value: 1, to: endOfDay) ?? endsAt
        }()

        await partnerModel.addTimeBlock(
            TimeBlock(
                shopID: shopID,
                startsAt: from,
                endsAt: to,
                reason: reason,
                // Ganztägige Sperren wiederholen sich nie — die
                // Auswahl steht dann gar nicht erst da.
                repetition: lastsAllDay ? .once : repetition,
                note: note.trimmingCharacters(in: .whitespaces)
            )
        )

        dismiss()
    }
}
