import SwiftUI

/// Die Vorschau, die beim Antippen einer Kartennadel von unten
/// hereinkommt. Ein Tipp darauf öffnet das ganze Profil.
///
/// ── Warum eine Zwischenstufe ──────────────────────────────
///
/// Vorher öffnete ein Tipp auf einen Pin sofort das Profil im Vollbild.
/// Das ist ein harter Schnitt: Die Karte verschwindet, und wer nur
/// wissen wollte "was ist das für ein Laden", muss erst wieder zurück.
/// Beim Vergleichen mehrerer Läden tippt man sich so durch Vollbilder,
/// und nach jedem Zurück muss man den nächsten Pin neu suchen.
///
/// Die Vorschau beantwortet die Frage dort, wo sie entsteht — Name,
/// Note, Entfernung, Preis, nächster Termin — und die Karte bleibt
/// sichtbar. Wer mehr will, tippt weiter.
///
/// ── Warum darin `BarberCard` steckt ───────────────────────
///
/// Genau diese Angaben stehen schon in jeder Zeile der Liste unter der
/// Karte. Ein zweiter, eigener Aufbau daneben würde beim nächsten Umbau
/// auseinanderlaufen — dann sähe derselbe Laden in der Liste anders aus
/// als in der Vorschau. Neu ist hier nur die weiße Fläche darum, die
/// Zeile mit dem nächsten Termin und der Schließen-Knopf.
struct BarberPreviewCard: View {

    let shop: Barbershop

    /// Entfernung in Metern — `nil`, solange kein Standort freigegeben ist.
    var distanceInMeters: Double?

    /// Nächster freier Termin — `nil`, wenn keiner bekannt ist.
    var nextSlot: Date?

    /// Wird beim Antippen der Vorschau aufgerufen und öffnet das Profil.
    let onOpen: () -> Void

    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            closeButton
            card
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Bestandteile

    /// Die weiße Fläche mit Karte und Terminzeile.
    ///
    /// Ein einziger großer Knopf und nicht ein kleiner "Öffnen" darin:
    /// Die ganze Vorschau ist das Ziel, und ein Ziel, das den halben
    /// Bildschirm breit ist, trifft man auch mit dem Daumen.
    private var card: some View {
        Button(action: onOpen) {
            VStack(spacing: 8) {
                // Dieselbe Karte wie in der Liste — hellgrau auf der
                // weißen Fläche, so wie im Listen-Panel.
                BarberCard(
                    shop: shop,
                    distanceInMeters: distanceInMeters,
                    nextSlot: nextSlot
                )

                availabilityRow
            }
            .padding(10)
            // `floating` (Weiß) wie alles, was über der Landkarte liegt.
            .background(
                Theme.floating,
                in: RoundedRectangle(cornerRadius: 22)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .strokeBorder(Theme.divider, lineWidth: 1)
            }
            // Nur angedeutet — auf Weiß wirkt ein kräftiger Schatten
            // wie ein Schmutzrand.
            .shadow(color: .black.opacity(0.12), radius: 14, y: 4)
        }
        .buttonStyle(.plain)
    }

    /// Wann es beim nächsten Mal frei ist — plus der Pfeil, der sagt,
    /// dass hier noch etwas dahinter liegt.
    ///
    /// Diese Zeile ist bewusst das Einzige, was die Vorschau mehr zeigt
    /// als die Liste. Sie stand früher auf jeder Barber-Karte und ist
    /// dort entfernt worden, weil in einer Liste bei fast jedem Laden
    /// dasselbe stand. Bei einem einzelnen Laden ist es dagegen genau
    /// die Angabe, die über Antippen oder Weitersuchen entscheidet.
    private var availabilityRow: some View {
        HStack(spacing: 6) {
            if let nextSlot {
                // Zusammengesetzter Text als `Text("literal")` mit
                // Platzhalter: Der Schlüssel "%@ verfügbar" steht in
                // allen vier Sprachdateien. Ein `Text(einString)` würde
                // dagegen nicht übersetzt.
                Label(
                    "\(AvailabilityText.short(for: nextSlot)) verfügbar",
                    systemImage: "clock"
                )
                .foregroundStyle(Theme.textPrimary)
                .fontWeight(.medium)
            } else {
                Label("Zurzeit kein freier Termin", systemImage: "clock")
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer(minLength: 8)

            // `.forward` statt `.right`, damit der Pfeil im Arabischen
            // mitdreht.
            Image(systemName: "chevron.forward")
                .foregroundStyle(Theme.textSecondary)
        }
        .font(.caption)
        .padding(.horizontal, 4)
        .padding(.bottom, 2)
    }

    /// Der Schließen-Knopf — über der Fläche und nicht darin.
    ///
    /// In der Karte selbst wäre oben rechts der Platz des Herzens
    /// (`BarberCard` zeigt es dort). Zwei Knöpfe übereinander in derselben
    /// Ecke trifft man nicht zuverlässig. Über der Fläche ist er
    /// eindeutig — und sieht aus wie die anderen Knöpfe über der Karte:
    /// weißer Kreis, dunkles Zeichen.
    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 32, height: 32)
                .background(Theme.floating, in: Circle())
                .overlay {
                    Circle().strokeBorder(Theme.divider, lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.10), radius: 6, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Schließen")
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        // Ein grauer Untergrund als Ersatz für die Landkarte — so sieht
        // man, ob sich die weiße Fläche davon abhebt.
        Color(red: 0.93, green: 0.93, blue: 0.93)

        BarberPreviewCard(
            shop: MockData.shops[0],
            distanceInMeters: 820,
            nextSlot: .now.addingTimeInterval(3600 * 2),
            onOpen: {},
            onClose: {}
        )
        .padding(.bottom, 40)
    }
    .ignoresSafeArea()
    .environment(AppModel())
    .preferredColorScheme(.light)
}
