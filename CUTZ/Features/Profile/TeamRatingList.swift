import SwiftUI

/// Die Barber eines Ladens mit ihrer jeweiligen Note — direkt unter
/// der Gesamtbewertung.
///
/// ── Warum die Namen hier noch einmal stehen ───────────────
///
/// Weiter oben im Profil gibt es schon einen Team-Bereich. Der zeigt,
/// WER da arbeitet und worauf er sich versteht — man sucht sich dort
/// jemanden aus.
///
/// Hier geht es um etwas anderes: WIE GUT ist der Einzelne. Die
/// Gesamtnote eines Ladens verrät das nicht. Vier Barber mit 4,8 und
/// einer mit 3,9 ergeben zusammen eine gute Note, und trotzdem trifft
/// man bei jedem fünften Besuch die falsche Wahl. Genau die
/// Information sucht jemand, der schon weiß, dass er in diesen Laden
/// will.
///
/// ── Warum die Zeilen (noch) nichts tun ────────────────────
///
/// Im Entwurf hatte jede Zeile einen Pfeil nach rechts. Der müsste zu
/// den Bewertungen dieser einen Person führen — und die gibt es noch
/// nicht: `Review` weiß bisher nicht, bei wem der Kunde war. Ein Pfeil,
/// der nichts tut, ist schlimmer als keiner. Sobald `Review` eine
/// Person kennt, wird aus der Zeile ein Filter für die Liste darunter.
struct TeamRatingList: View {

    let employees: [BarberEmployee]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(employees) { employee in
                row(employee)
            }
        }
    }

    private func row(_ employee: BarberEmployee) -> some View {
        HStack(spacing: 12) {
            // Kein Foto — wir haben keins. Der Platzhalter ist derselbe
            // wie im Team-Bereich weiter oben, damit man dieselbe Person
            // wiedererkennt.
            ShopImage(
                seed: employee.id.uuidString,
                url: employee.imageURL,
                symbolSize: 18,
                symbolName: "person.fill"
            )
            .frame(width: 44, height: 44)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(employee.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(AppText.number(employee.rating))
                        .font(.subheadline)
                        .fontWeight(.semibold)

                    RatingStars(rating: employee.rating, showsNumber: false)

                    // Derselbe Schlüssel wie in der Gesamtbewertung
                    // darüber — "%lld Bewertungen" gibt es schon.
                    Text("\(employee.reviewCount) Bewertungen")
                        .font(.caption)
                        .foregroundStyle(Theme.textSecondary)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14))
    }
}

#Preview {
    TeamRatingList(employees: [
        BarberEmployee(id: UUID(), name: "Selin", rating: 5.0, reviewCount: 84,
                       specialties: [.haircut]),
        BarberEmployee(id: UUID(), name: "Aylin", rating: 4.8, reviewCount: 47,
                       specialties: [.haircut])
    ])
    .padding()
    .background(Theme.background)
    .preferredColorScheme(.light)
}
