# 0003 – Vorgaben für alle Rechner in diesem Repository

| | |
|---|---|
| Status | angenommen |
| Datum | 2026-12-23 |
| Ersetzt | [ADR 0002](0002-image-ueber-quay-anpassungen-im-logbuch.md), soweit danach gemeinsame Konfiguration ins Image gehört |

## Kontext

Nach ADR 0002 gehört ins Image, was mehrere Rechner gleich brauchen. Für Konfiguration ist das unpraktisch: Jede kleine Änderung, etwa am Starter von Noctalia, braucht einen Build, eine Freigabe und auf jedem Rechner einen Neustart. In der Praxis standen dieselben Einstellungen deshalb mehrfach unter `hosts/<id>/files/`.

Idee des Nutzers: NoctaRow baut ein einheitliches Image. Dieses Repository enthält die Vorgaben für alle Rechner und weicht je Rechner nur ab, wo es nötig ist.

## Entscheidung

| Ebene | Ort | Inhalt |
|---|---|---|
| Image | NoctaRow | Programme, Dienste, Grundgerüst von Leiste und Dock |
| Vorgabe für alle | `hosts/_default/files/` | gemeinsame Konfiguration |
| Abweichung | `hosts/<id>/files/` | nur, was dieser Rechner anders braucht |

- [`scripts/apply-host.sh`](../../scripts/apply-host.sh) spielt Vorgabe und Abweichung ein. Gibt es dieselbe Datei in beiden Ordnern, gilt die des Rechners.
- **Noctalia** führt alle `*.toml` in `~/.config/noctalia/` zusammen, spätere Dateien gewinnen. Die Vorgabe heißt deshalb `10-default.toml`, die Abweichung `config.toml`. Listen, etwa die angehefteten Programme, werden ganz ersetzt.
- Leiste und Dock bleiben als Grundgerüst im Image, damit ein frisch installierter Rechner gleich brauchbar aussieht.
- Eine Datei `hosts/<id>/no-defaults` nimmt einen Rechner von den Vorgaben aus. Das gilt für `p8b75-v`, weil er Ende Dezember 2026 zurückgegeben wird.

## Verworfene Alternativen

- **Alles ins Image:** siehe Kontext.
- **Eine vollständige Datei je Rechner:** Gemeinsame Änderungen müssten mehrfach eingetragen werden, die Dateien liefen auseinander.

## Folgen

- Eine Änderung für alle braucht keinen Build. Sie verteilt sich aber nicht von selbst: auf jedem Rechner `git pull`, `scripts/apply-host.sh` und nach Ansicht der Unterschiede `scripts/apply-host.sh --apply`.
- Einstellungen aus dem Einstellungsfenster von Noctalia (`~/.local/state/noctalia/settings.toml`) haben weiter Vorrang vor beiden Dateien.
- Das Skript löscht nichts. Wird eine Datei hier entfernt, muss sie auf den Rechnern von Hand gelöscht werden.
