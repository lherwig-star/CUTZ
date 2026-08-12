import SwiftUI

/// Der Startpunkt der App.
///
/// `@main` sagt iOS: Hier geht es los. Es darf genau ein `@main` im
/// gesamten Projekt geben.
@main
struct CutzApp: App {

    /// Der geteilte App-Zustand. Wird einmal erzeugt und lebt so lange
    /// wie die App. `@State` sorgt bei `@Observable`-Klassen dafür, dass
    /// das Objekt nicht bei jedem Neuzeichnen neu angelegt wird.
    @State private var appModel = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                // Damit steht `appModel` in ALLEN untergeordneten Views
                // zur Verfügung, ohne dass wir ihn durch jede Ebene
                // von Hand durchreichen müssen.
                .environment(appModel)

                // ── Die Sprache aus dem Profil ────────────────────
                //
                // Diese beiden Zeilen sind der ganze Trick hinter dem
                // Sprachschalter.
                //
                // `locale` ist das, woran SwiftUI erkennt, in welcher
                // Sprache ein `Text("Termin buchen")` erscheinen soll.
                // Normalerweise kommt der Wert von iOS; wir setzen ihn
                // hier selbst. Ändert sich die Auswahl, zeichnet SwiftUI
                // alles darunter neu — deshalb wirkt das Umschalten
                // sofort und braucht keinen Neustart.
                //
                // `layoutDirection` dreht das Layout für Arabisch.
                // Normalerweise leitet iOS das aus der Systemsprache ab;
                // da wir die Sprache aber selbst bestimmen, müssen wir
                // die Leserichtung auch selbst mitziehen.
                .environment(\.locale, appModel.language.current.locale)
                .environment(\.layoutDirection, appModel.language.current.layoutDirection)

                // ── Warum die Oberfläche beim Sprachwechsel neu entsteht ──
                //
                // `.id(…)` sagt SwiftUI: Ändert sich dieser Wert, ist das
                // eine ANDERE View. Alles darunter wird weggeworfen und
                // frisch aufgebaut, statt nur aktualisiert.
                //
                // Klingt nach Verschwendung, ist aber der Unterschied
                // zwischen "funktioniert" und "kaputt": Listen, Tab-Leiste
                // und Navigation sind unter SwiftUI noch alte UIKit-Bauteile.
                // Die fragen die Leserichtung EINMAL beim Anlegen ab und
                // merken sich das. Stellt man von Arabisch zurück auf
                // Deutsch, wechselt der Text sofort — das Layout dieser
                // Bauteile bleibt aber von rechts nach links stehen, und
                // die Oberfläche sieht seitenverkehrt aus.
                //
                // Beim Umschalten der Sprache ist ein kurzer Neuaufbau
                // ohnehin nicht zu bemerken: Man tut es einmal und wartet
                // ohnehin darauf, dass sich alles ändert.
                .id(appModel.language.current)

                // ── Ein festes Erscheinungsbild ───────────────────
                //
                // CUTZ ist durchgehend hell, unabhängig davon, was am
                // iPhone eingestellt ist. Ohne das stünde `Theme.background`
                // (Weiß) im dunklen Systemmodus neben plötzlich schwarzen
                // Systemflächen — Listen, Sheets, Menüs, Tastatur — und
                // nichts würde mehr zusammenpassen.
                //
                // Hier stand vorher `.dark`. Der Designentwurf ist hell:
                // weißer Grund, schwarze Schrift, Lime als einzige Farbe.
                // Die Farbwerte dazu stehen in `Theme`.
                //
                // Steht hier und nicht in den einzelnen Screens, damit es
                // wirklich für ALLES gilt: Kundenseite, Friseurseite und
                // die Rollenwahl davor.
                .preferredColorScheme(.light)

                // ── Die Vorgabe für alles Antippbare ──────────────
                //
                // `.tint` ist die Farbe, in der iOS Dinge zeichnet, die
                // wir nicht selbst einfärben: Knöpfe in der
                // Navigationsleiste, Knöpfe in Meldungen, Schalter,
                // Ladekringel, die Textmarke im Eingabefeld.
                //
                // Ohne diese Zeile nimmt iOS `Assets.xcassets/AccentColor`
                // — also Lime. Auf dem weißen Grund wäre ein Lime
                // „Speichern" oben rechts praktisch unsichtbar: Lime hat
                // gegen Weiß fast keinen Kontrast. Deshalb ist die Vorgabe
                // die Tinte.
                //
                // Lime steht dort, wo wir es ausdrücklich hinschreiben —
                // die Tab-Leiste, ausgewählte Chips, Balken, Sterne. Genau
                // so ist es im Entwurf: Lime ist immer eine Fläche.
                .tint(Theme.textPrimary)
        }
    }
}
