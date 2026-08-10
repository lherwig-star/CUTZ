# Mitgelieferte Bilder

Hier liegen Bilddateien, die fest mit der App ausgeliefert werden.

Alles in diesem Ordner landet automatisch im App-Bundle — XcodeGen sammelt
es mit ein, weil `project.yml` den ganzen `CUTZ/`-Ordner als Quelle hat.
Nach dem Hinzufügen einer Datei einmal `./scripts/setup.sh` ausführen.

## Verwendung im Code

Ein Shop bekommt in `MockData.swift` den Dateinamen **ohne Endung**:

```swift
imageName: "onehair-title"
```

Das mitgelieferte Bild hat Vorrang vor `imageURL`. Fehlt die Datei,
fällt die App stillschweigend auf die Adresse bzw. den Platzhalter
zurück — es entsteht also nie eine kaputte Stelle.

## Aktuell erwartete Dateien

| Dateiname | Wofür | Status |
|---|---|---|
| `onehair-title.jpg` | Titelbild One Hair (Pilotkunde) | ⬜ noch abzulegen |

## Warum nicht für alle Shops?

Weil Bilder ab Phase 2 über Supabase Storage kommen und dann für jeden
Laden einzeln gepflegt werden. Der Ordner hier ist für die wenigen
Fälle gedacht, in denen ein Bild schon vorliegt und sofort dabei sein
soll — beim Pilotkunden etwa, damit die App auch ohne Internet
vorzeigbar ist.
