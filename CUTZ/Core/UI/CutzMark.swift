import SwiftUI

/// Das CUTZ-Zeichen: ein geschwungener Bogen mit einem diagonalen Schnitt
/// kurz vor der Spitze.
///
/// Bewusst als `Shape` gezeichnet und nicht als Bilddatei hinterlegt.
/// Gründe:
///
///  - Ein Vektor bleibt bei jeder Größe scharf. Das Zeichen sitzt mal als
///    kleiner Kartenpin (16 pt), mal groß im Ladebildschirm — mit einem
///    PNG bräuchte es dafür mehrere Auflösungen.
///  - Die Farbe kommt von außen (`.foregroundStyle`), das Zeichen passt
///    sich also automatisch an hellen wie dunklen Grund an.
///  - Es liegt im Code und nicht in einem Asset-Katalog, den XcodeGen
///    zusätzlich einbinden müsste.
///
/// Die Zahlen unten sind Anteile der Fläche (0 = links/oben, 1 =
/// rechts/unten). Dadurch skaliert die Form mit, egal wie groß der
/// Rahmen ist.
struct CutzMark: Shape {

    func path(in rect: CGRect) -> Path {
        var path = Path()

        // Rechnet Anteile in echte Punkte um.
        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + rect.width * x,
                    y: rect.minY + rect.height * y)
        }

        // ── Großer Bogen (links) ────────────────────────────
        // Läuft von der schmalen Spitze links unten nach rechts oben und
        // wird zur Mitte hin dicker.
        path.move(to: point(0.04, 0.76))
        // Obere Kante
        path.addCurve(to: point(0.63, 0.36),
                      control1: point(0.22, 0.52),
                      control2: point(0.42, 0.37))
        // Die Schnittkante — schräg nach unten links
        path.addLine(to: point(0.575, 0.475))
        // Untere Kante zurück zur Spitze
        path.addCurve(to: point(0.04, 0.76),
                      control1: point(0.40, 0.49),
                      control2: point(0.22, 0.62))
        path.closeSubpath()

        // ── Abgetrennte Spitze (rechts) ─────────────────────
        // Dasselbe Motiv im Kleinen: dick an der Schnittkante,
        // spitz zulaufend nach rechts.
        path.move(to: point(0.675, 0.375))
        path.addCurve(to: point(0.97, 0.62),
                      control1: point(0.82, 0.40),
                      control2: point(0.92, 0.50))
        path.addCurve(to: point(0.625, 0.495),
                      control1: point(0.85, 0.56),
                      control2: point(0.74, 0.50))
        path.closeSubpath()

        return path
    }
}

#Preview {
    VStack(spacing: 30) {
        CutzMark()
            .fill(Theme.textPrimary)
            .frame(width: 200, height: 200)

        HStack(spacing: 20) {
            ForEach([16, 24, 40], id: \.self) { size in
                CutzMark()
                    .fill(Theme.textPrimary)
                    .frame(width: CGFloat(size), height: CGFloat(size))
            }
        }

        // So sieht es im Kartenpin aus.
        CutzMark()
            .fill(Theme.accentForeground)
            .frame(width: 18, height: 18)
            .frame(width: 34, height: 34)
            .background(Theme.accent, in: Circle())
    }
    .padding(40)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Theme.background)
}
