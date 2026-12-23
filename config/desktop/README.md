# Desktop-Konfiguration (Sway, kanshi, Noctalia)

Ein Ordner pro Rechner: `config/desktop/<id>/`. Erzeugt mit [`scripts/collect-desktop-config.sh`](../../scripts/collect-desktop-config.sh), damit alle Rechner auf dieselbe Weise erfasst werden und sich mit `diff` vergleichen lassen:

```bash
diff -r config/desktop/<id-a> config/desktop/<id-b>
```

Die Ordner sind **Momentaufnahmen** des Ist-Zustands, keine verwaltete Konfiguration. Was auf einen Rechner eingespielt wird, liegt in `hosts/<id>/files/` (siehe [ADR 0002](../../docs/decisions/0002-image-ueber-quay-anpassungen-im-logbuch.md)).

## Erfassen

Auf dem Rechner, im geklonten Repository:

```bash
scripts/collect-desktop-config.sh
```

Das Skript ändert nichts am System, es liest nur. Ein zweiter Lauf ersetzt den Ordner vollständig. Vor dem Commit das Ergebnis prüfen (`git diff`), vor allem auf Hostnamen, Pfade und Ortsangaben.

## Aufbau eines Ordners

Sway wird in drei Schichten konfiguriert. Eine Datei in einer späteren Schicht **ersetzt** die gleichnamige Datei einer früheren Schicht vollständig, sie ergänzt sie nicht.

| Pfad im Ordner | Herkunft | Schicht |
|---|---|---|
| `usr/share/sway/config.d/` | aus dem Image, schreibgeschützt | 1 |
| `etc/sway/` | `/etc/sway/`: `config`, `environment`, `config.d/` | 2 |
| `home/.config/sway/` | `~/.config/sway/` | 3 |
| `home/.config/kanshi/config` | Monitorprofile | – |
| `home/.config/noctalia/` | Noctalia-Einstellungen (`settings.json` mit sortierten Schlüsseln) | – |

Dazu erzeugte Dateien:

- `sway-effective-includes.txt`: welche Drop-ins Sway tatsächlich lädt, mit dem Helfer `/usr/libexec/sway/layered-include`, den Sway selbst verwendet
- `sway-user-extra-entries.txt`: weitere Einträge in `~/.config/sway/` (z. B. Sicherungen), nur aufgelistet
- `noctalia-settings-vs-default.txt`: Abweichungen von den mitgelieferten Standardwerten (`settings-default.json` des Pakets). Diese Datei ist für den Vergleich meist aussagekräftiger als `settings.json` selbst.
- `versions.txt`: Versionen von Sway, kanshi und Noctalia

## Schwärzung

Das Skript ersetzt den Home-Pfad durch `/home/<user>`, den Benutzernamen durch `<user>`, Geheimnisse in `settings.json` (API-Schlüssel, Tokens) durch `<redacted>` und den Ortsnamen für das Wetter durch `<location>`. Hostnamen ersetzt es nicht, weil sie oft zu allgemein sind (z. B. `fedora`). Findet es den Hostnamen in den Dateien, gibt es eine Warnung aus.

## Grenzen

- Auf Bluefin (GNOME) gibt es kein Sway. Dort sammelt das Skript nur, was vorhanden ist. GNOME-Einstellungen (`dconf dump /`) erfasst es noch nicht.
- `colors.json` von Noctalia wird beim Start neu erzeugt und ändert sich deshalb häufiger.
