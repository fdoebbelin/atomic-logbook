# 0001 – Das eigene Image entsteht im Projekt NoctaRow

| | |
|---|---|
| Status | teilweise ersetzt durch [ADR 0002](0002-image-ueber-quay-anpassungen-im-logbuch.md) (Vorgaben je Rechner, Bau auf jedem Rechner) |
| Datum | 2026-12-22 |

## Kontext

Geplant war, das eigene Image in diesem Repository unter `image/` zu bauen, mit GitHub Actions und cosign. Tatsächlich entsteht es seit Längerem im eigenen Projekt NoctaRow (`github.com/<github-user>/NoctaRow`, lokal `~/Projekte/NoctaRow`). Die drei bisher erfassten Rechner laufen damit. `image/` wurde nie angelegt.

Gleichzeitig liegt Konfiguration in beiden Projekten, ohne dass die Zuständigkeit geregelt war. Folge beim Yoga: Die Korrektur der falschen 4K-Annahme vom 2026-12-11 stand auf dem Rechner und in diesem Repository, aber nicht in NoctaRow. `noctarow apply-host yoga920` hätte sie überschrieben. Aufgefallen ist das erst am 2026-12-22.

## Entscheidung

Das Image wird nur in NoctaRow gebaut. Dieses Repository hält fest, was auf den Rechnern läuft.

| NoctaRow (Soll) | atomic-logbook (Ist) |
|---|---|
| `Containerfile`, `overlay/`, Build, Tests des Images | welches Image auf welchem Rechner läuft, seit wann, mit welchem Rückweg |
| Vorgaben je Rechner in `hosts/<name>/` (Sway, kanshi, Noctalia, Greeter) | Steckbrief, Logbuch und gesammelte Konfiguration in `config/desktop/<id>/` |
| Dokumentation zu Aufbau und Fehlern des Images | Umstieg eines Rechners: pinnen, umschalten, prüfen, protokollieren |

- Dateien, die es in `hosts/<name>/` gibt, werden dort geändert und dann auf den Rechner gebracht. Wird ausnahmsweise direkt auf dem Rechner geändert, wird NoctaRow in derselben Sitzung nachgezogen.
- `config/desktop/<id>/` ist eine Momentaufnahme des Rechners und keine Quelle zum Einspielen.
- Änderungen am Image bekommen eine eigene Sitzung in NoctaRow. Hier folgen Umstieg und Protokoll.

## Verworfene Alternativen

- **Image nach `image/` in dieses Repository holen:** Build, Overlay und Dokumentation sind in NoctaRow vorhanden und in Gebrauch. Ein Umzug brächte Aufwand ohne erkennbaren Nutzen.
- **Beides wie bisher ohne Regel:** führt zu abweichenden Ständen, siehe Yoga.

## Folgen

- Image-Änderung und Umstieg stehen in zwei Repositories. Das Logbuch nennt deshalb den NoctaRow-Commit, aus dem das Image gebaut wurde.
- Die Ordnernamen unterscheiden sich: `yoga920` = `lenovo-yoga-920-13ikb`, `asus-x515ja` = `vivobook-asuslaptop-x515ja-r565ja`, `dozenten-pc` = `p8b75-v`.

## Offen

- Build in CI und Signatur mit cosign: Zurzeit wird lokal auf dem jeweiligen Rechner gebaut und nicht signiert. Ob und wo CI kommt, wird in NoctaRow entschieden.
- Ein Skript, das `hosts/<name>/` in NoctaRow mit dem Rechner vergleicht und Abweichungen meldet.
