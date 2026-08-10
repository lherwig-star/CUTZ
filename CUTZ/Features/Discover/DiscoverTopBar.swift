import SwiftUI

/// Die schwebende Leiste oben im Entdecken-Screen:
/// Suchfeld links, Profil-Button rechts.
///
/// Sie liegt ÜBER der Karte statt in einer Navigationsleiste. Grund:
/// Die Karte soll den ganzen Bildschirm füllen. Eine feste Leiste
/// darüber würde oben einen Streifen wegnehmen und die App sofort
/// nach Verwaltungssoftware aussehen lassen.
struct DiscoverTopBar: View {

    /// Wird beim Antippen des Suchfelds aufgerufen. Das Feld selbst ist
    /// nur eine Attrappe — getippt wird in der Suchansicht, die sich
    /// darüberlegt. So bleibt die Karte darunter unangetastet.
    let onSearchTap: () -> Void
    let onProfileTap: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            searchField
            profileButton
        }
        .padding(.horizontal, 16)
    }

    private var searchField: some View {
        Button(action: onSearchTap) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Theme.textSecondary)

                Text("Suche nach Friseuren, Orten …")
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)

                Spacer(minLength: 0)
            }
            .font(.subheadline)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            // Weiß, nicht die graue Kartenfläche: Die Leiste schwebt über
            // der hellgrauen Landkarte und soll sich davon abheben. Grau
            // auf Grau verschwindet.
            .background(Theme.background, in: Capsule())
            .overlay {
                Capsule().strokeBorder(Theme.divider, lineWidth: 1)
            }
            .shadow(color: Theme.shadow, radius: 8, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Suchen")
    }

    private var profileButton: some View {
        Button(action: onProfileTap) {
            Image(systemName: "person")
                .font(.title3)
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 44, height: 44)
                .background(Theme.background, in: Circle())
                .overlay {
                    Circle().strokeBorder(Theme.divider, lineWidth: 1)
                }
                .shadow(color: Theme.shadow, radius: 8, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Profil")
    }
}

#Preview {
    ZStack(alignment: .top) {
        LinearGradient(colors: [.green.opacity(0.3), .blue.opacity(0.3)],
                       startPoint: .top, endPoint: .bottom)
        DiscoverTopBar(onSearchTap: {}, onProfileTap: {})
            .padding(.top, 60)
    }
    .ignoresSafeArea()
}
