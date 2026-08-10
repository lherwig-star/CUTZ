# CUTZ — Hinweise für Claude

Native iOS-App (Swift/SwiftUI): Barbershops finden, bewerten, Termine buchen.
"Neotaste für Friseure."

Zwei Entwickler: **Finn** (Karte, Suche) und **Lukas** (Profil, Buchung).
**Beide sind Programmier-Anfänger** — bitte entsprechend arbeiten:

- Kommentare auf **Deutsch**, und zwar zum *Warum*, nicht zum *Was*
- Dateien klein halten, lieber eine Datei mehr
- Keine fortgeschrittenen Patterns ohne Not (kein Combine, keine
  Property Wrapper von Hand, keine Generics wo ein konkreter Typ reicht)
- Wenn ein Konzept neu ist, kurz im Kommentar erklären
- Antworten auf Deutsch

## Aufbau

```
CUTZ/App/        Einstieg (CutzApp), Weiche (RootView), die beiden
                 Tab-Leisten (CustomerRootView, PartnerRootView), AppModel
CUTZ/Core/       Gemeinsam: Models, Data (Repositories), Localization,
                 Services, UI-Bausteine
                 Data/KasselShops.swift = die echten Kasseler Betriebe.
                 Was darin echt ist und was Platzhalter, steht oben in
                 der Datei — bitte vor jeder Veröffentlichung lesen.
CUTZ/Features/   Kunden: Discover/ · Profile/ · Booking/ · Favorites/ · Account/
                 Friseur: Partner/
                 Beide:   Onboarding/
CUTZTests/       Tests zu allem, was ohne Oberfläche prüfbar ist
supabase/        schema.sql und seed.sql für Phase 2
```

**Die App hat zwei Gesichter.** Beim ersten Start fragt sie, ob man
Kunde oder Friseur ist (`RoleChoiceScreen`), danach gabelt sich
`RootView`:

| | Kunde | Friseur |
|---|---|---|
| Tabs | Favoriten · **Entdecken** · Termine | **Übersicht** · Buchungen · Statistiken · Profil |
| Aussehen | hell (wie alles) | hell (wie alles) |
| Ordner | `Features/<Name>/` | `Features/Partner/` |
| Daten | `BarbershopRepository` | `ShopRepository` |

Fett = der Start-Tab. Das Nutzerprofil der Kundenseite (`Account/`)
hängt am Knopf oben rechts, nicht in der Tab-Leiste.

Die Rollenwahl ist **keine Berechtigung** — sie steuert nur, was man
sieht. Ob jemand wirklich einen Laden verwalten darf, sagt
`PartnerAccountStatus`: anmelden darf sich jeder selbst, freigegeben
wird von Hand.

**Wiederverwendbare Bausteine liegen in `Core/UI/`** — `BarberCard`,
`RatingStars`, `FavoriteButton`, `ShopImage`. Bevor du eine neue Karte
oder Zeile baust: erst dort nachsehen.

## Wichtige Regeln

**Xcode-Projekt wird generiert.** `CUTZ.xcodeproj` ist gitignored und entsteht
aus `project.yml`. Nach dem Anlegen neuer Dateien `./scripts/setup.sh`
ausführen. Niemals die `.xcodeproj` von Hand bearbeiten oder committen.

**Info.plist wird ebenfalls generiert** — aus dem `info:`-Block in
`project.yml`. Neue Berechtigungen dort eintragen, nicht in der Plist.

**Das Aussehen ist festgelegt, nicht geerbt.** CUTZ ist immer hell:
eine Zeile in `CutzApp` (`.preferredColorScheme(.light)`). Ohne sie
folgte die App dem iPhone und sähe auf einem dunkel eingestellten Gerät
völlig anders aus als auf allen Screenshots.

**Alle Farben stehen in `Core/UI/Theme.swift`.** Weiße Fläche,
hellgraue Karten, fast schwarze Schrift — und als einzige Farbe ein
Limettengrün. Kein Feature-Ordner hat eigene Farbwerte; wer den Entwurf
ändern will, ändert `Theme` und die eine Zeile in `CutzApp`.

Zwei Töne desselben Grüns, und die dürfen nicht verwechselt werden:

| Wofür | Farbe |
|---|---|
| gefüllte Flächen (Chip, Knopf, Pin) | `Theme.accent`, Text darauf `Theme.accentForeground` |
| Schrift, Symbole, Ränder auf Weiß | `Theme.accentInk` |

`Theme.accent` ist so hell, dass es als Schrift auf Weiß praktisch
unsichtbar ist. Auf dem eigenen Bildschirm fällt das oft nicht auf, im
Sonnenlicht sofort.

Die Akzentfarbe für Systembauteile — Schalter, Auswahlräder, Links —
steht zusätzlich in `CUTZ/Assets.xcassets/AccentColor` und hält denselben
Wert wie `Theme.accentInk`. Damit sie überhaupt gilt, braucht es die
Zeile `ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME` in `project.yml`;
in einem von Xcode angelegten Projekt stünde sie automatisch drin.

**Datenquelle ist ausgetauschbar.** Die App kennt nur die Protokolle
`BarbershopRepository` (Kunden) und `ShopRepository` (Friseure). Aktuell
liefern `MockBarbershopRepository` und `MockShopRepository` Testdaten.
In Phase 2 kommen die Supabase-Fassungen dazu — getauscht wird an genau
zwei Zeilen in `AppModel`. Diese Trennung bitte nicht aufweichen:
keine Netzwerkaufrufe direkt aus Views.

**Zwei Protokolle und nicht eins.** Die Kundenseite sucht Läden und
bucht; die Friseurseite sieht fremde Termine, sperrt Zeiten, ändert
Preise. In Phase 2 sind auch die Berechtigungen gegensätzlich — ein
Kunde darf nur seine eigenen Buchungen sehen, ein Friseur alle seines
Ladens. Bitte nichts zusammenlegen.

**Feature-Ordner sind Eigentum.** Beim Arbeiten an einem Feature nach
Möglichkeit nur den eigenen Ordner anfassen. Änderungen in `Core/` oder
`App/` betreffen beide Entwickler und sollten explizit erwähnt werden.

**Logik gehört nicht in Views.** Alles, was man ohne Bildschirm prüfen
kann, liegt in einem eigenen Typ mit statischen Funktionen und hat
Tests: `SlotCalculator`, `ReviewFiltering`, `BarberFiltering`,
`BarberSearch`, `AvailabilityText`, `OpeningStatus`, `DaySchedule`,
`DayTimelineLayout`, `FreeSlots`, `CustomerSummary`,
`PartnerDaySummary`, `PartnerStats`. Views zeigen nur an.

Dasselbe gilt für Rechnung, die an einem Modell hängt:
`TimeBlock.occurrence(on:)` sagt, ob eine Sperrzeit an einem Tag
greift — auch wenn sie sich täglich oder wöchentlich wiederholt.

**Feature-Ordner sind Eigentum — `Features/Partner/` auch.** Dort liegt
die ganze Friseurseite. Wer daran arbeitet, sollte die Kundenseite
möglichst nicht anfassen und umgekehrt.

**Keine Formatierung über `.formatted()` bei Datum und Wochentag.** Das
richtet sich nach der Region des Geräts, nicht nach der App-Sprache.
Die Namen stehen als übersetzbare Texte in `AvailabilityText`.

**Die App spricht Deutsch, Englisch, Arabisch und Türkisch.** Texte
liegen in `CUTZ/Resources/<sprache>.lproj/Localizable.strings`. Der Schlüssel ist
der deutsche Satz selbst — `Text("Termin buchen")` funktioniert also
ohne Zutun.

Drei Fallstricke:

1. **`Text(einString)` übersetzt NICHT**, nur `Text("literal")`. Nimmt
   eine Hilfsfunktion Text entgegen, muss der Parameter
   `LocalizedStringKey` heißen, nicht `String`.
2. **Berechnete Texte** (in Aufzählungen, `if`-Zweigen, Rückgabewerten)
   brauchen `AppText.string("…")` bzw. `AppText.format("…", wert)`.
   **Nicht** Apples `String(localized:)` — das ignoriert den
   Sprachschalter. Siehe unten.
3. **Ändert man einen deutschen Text**, ändert sich der Schlüssel — dann
   greifen `en`, `ar` und `tr` nicht mehr und englische Nutzer sehen
   Deutsch. Alle drei Dateien mitziehen. `LocalizationTests` fängt das ab.

**Die Sprache wird in der App umgestellt, nicht in den iOS-Einstellungen.**
Im Profil gibt es dafür eine Zeile (`AccountScreen`, Abschnitt
Einstellungen). Gespeichert wird sie im `LanguageStore`, angewendet in
`CutzApp` über `.environment(\.locale, …)` und
`.environment(\.layoutDirection, …)`.

Daraus folgt die Faustregel für neuen Text:

| Was du schreibst | Was zu tun ist |
|---|---|
| `Text("Termin buchen")` in einer View | nichts — SwiftUI folgt der `locale` |
| ein String, der berechnet und zurückgegeben wird | `AppText.string("…")` |
| dasselbe mit Werten darin | `AppText.format("…", wert)` |
| eine Zahl mit Nachkommastelle | `AppText.number(wert)` |

`String(localized:)` von Apple steht nur noch an genau einer Stelle im
Projekt: in `AppText` selbst. Taucht es woanders auf, folgt dieser Text
dem iPhone statt dem Schalter im Profil.

Für Arabisch dreht iOS das Layout automatisch. Deshalb überall
`leading`/`trailing` statt `left`/`right`, und `chevron.forward`
statt `chevron.right` — nur die spiegeln mit.

**Der Testlauf läuft immer auf Deutsch.** Das steht in `project.yml`
(`schemes: CUTZ: test: language: de`). Ohne diese Zeile richtet sich
die App nach dem Rechner — auf dem englischen Mac bei GitHub kommt
dann "Today 18:30" heraus, während der Test "Heute 18:30" erwartet.
Zum Ausprobieren der anderen Sprachen dort kurz auf `en` oder `ar`
stellen (oder `tr`) und `./scripts/setup.sh` laufen lassen.

## Konventionen

- Geldbeträge immer als `Int` in **Cent** (`priceCents`), nie `Double`
- Uhrzeiten in Öffnungszeiten als **Minuten seit Mitternacht** (`Int`)
- Wochentage nach Apples Zählung: **1 = Sonntag … 7 = Samstag**
- Mindest-iOS: **17.0** (`@Observable`, neue MapKit-API sind erlaubt)
- Nutzertexte auf Deutsch, Code-Bezeichner auf Englisch
- Zeitzone/Locale: `de_DE`, Europe/Berlin

## Stand

Phase 1 fertig (Testdaten, kein Backend). Die Friseurseite steht als
Oberfläche ebenfalls, läuft aber auf derselben Attrappe. Fahrplan:
`PLAN.md`.

## Bauen und testen

```bash
./scripts/setup.sh
xcodebuild test -project CUTZ.xcodeproj -scheme CUTZ -destination 'platform=iOS Simulator,name=iPhone 16'
```

Ohne installiertes Xcode lässt sich nur die Syntax prüfen:
`swiftc -parse <datei>.swift`
