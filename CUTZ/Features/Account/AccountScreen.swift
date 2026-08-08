import SwiftUI
// Für `UIApplication.openSettingsURLString` — SwiftUI allein kennt das nicht.
import UIKit

/// Das Nutzerprofil hinter dem Knopf oben rechts.
///
/// Bewusst KEIN Hauptbereich der App und deshalb auch nicht in der
/// Tab-Leiste. Hier liegen nur Dinge, die man selten braucht — die
/// Tab-Leiste ist für das da, was man ständig tut.
///
/// Stand Phase 1: Es gibt noch keine Nutzerkonten (die kommen in
/// Phase 3, siehe PLAN.md). Die Angaben unten sind deshalb Platzhalter
/// und als solche gekennzeichnet — lieber ehrlich "noch nicht
/// eingerichtet" als ein Formular, das ins Leere speichert.
struct AccountScreen: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var appModel

    var body: some View {
        NavigationStack {
            List {
                headerSection
                accountSection
                settingsSection
                supportSection
                legalSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .listRowBackground(Theme.surface)
            .navigationTitle("Profil")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fertig") { dismiss() }
                }
            }
        }
    }

    // MARK: - Abschnitte

    private var headerSection: some View {
        Section {
            HStack(spacing: 14) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 52))
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 3) {
                    Text("Noch nicht angemeldet")
                        .font(.headline)
                    Text("Mit einem Konto siehst du deine Termine auf allen Geräten.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 6)

            // Anmelden kommt mit Phase 3. Der Knopf steht trotzdem
            // schon da, damit klar ist, wo es später hingehört.
            Button {
                // Absichtlich noch ohne Funktion.
            } label: {
                Text("Anmelden")
            }
            .buttonStyle(.primary)
            .opacity(0.4)
            .disabled(true)
            .listRowBackground(Color.clear)
        }
    }

    private var accountSection: some View {
        Section("Account") {
            placeholderRow("Name", value: "—", symbol: "person")
            placeholderRow("E-Mail", value: "—", symbol: "envelope")
            placeholderRow("Telefon", value: "—", symbol: "phone")
        }
    }

    private var settingsSection: some View {
        Section("Einstellungen") {
            Label("Benachrichtigungen", systemImage: "bell")
            LabeledContent {
                Text(locationStatusText)
                    .foregroundStyle(.secondary)
            } label: {
                Label("Standort", systemImage: "location")
            }

            // Führt in die iOS-Einstellungen. Standortfreigabe kann eine
            // App nicht selbst ändern — nur der Nutzer im System.
            Link(destination: URL(string: UIApplication.openSettingsURLString)!) {
                Label("In den iOS-Einstellungen ändern", systemImage: "gear")
                    .font(.subheadline)
            }
        }
    }

    private var supportSection: some View {
        Section("Support") {
            Label("Hilfe", systemImage: "questionmark.circle")
            Label("Problem melden", systemImage: "exclamationmark.bubble")
        }
    }

    private var legalSection: some View {
        Section {
            Label("Datenschutz", systemImage: "hand.raised")
            Label("Impressum", systemImage: "doc.text")
        } footer: {
            Text("CUTZ · Version 0.1.0")
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.top, 8)
        }
    }

    // MARK: - Helfer

    private func placeholderRow(_ title: String, value: String, symbol: String) -> some View {
        LabeledContent {
            Text(value)
                .foregroundStyle(.secondary)
        } label: {
            Label(title, systemImage: symbol)
        }
    }

    private var locationStatusText: String {
        switch appModel.location.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse: return "Erlaubt"
        case .denied, .restricted:                    return "Nicht erlaubt"
        default:                                      return "Noch nicht gefragt"
        }
    }
}

#Preview {
    AccountScreen()
        .environment(AppModel())
}
