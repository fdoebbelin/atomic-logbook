# Nushell

Konfiguration für die Shell [Nushell](https://www.nushell.sh/) mit dem Prompt [Starship](https://starship.rs/). Stand: `lenovo-yoga-920-13ikb`, Nushell 0.116.0, 2026-12-12. Der Ordner `home/` bildet das Home-Verzeichnis nach.

| Datei | Zweck |
|---|---|
| `.config/nushell/env.nu` | Pfade für Homebrew, Editor, Ablage der Registry-Anmeldung, Suchpfad für das `noctarow`-Modul; in Toolbx-Containern eigenes Rust je Container und Prompt mit Containername |
| `.config/nushell/config.nu` | Farben, Einstellungen, Funktion `y` (Yazi starten und danach in den zuletzt geöffneten Ordner wechseln) |
| `.config/starship.toml` | Aufbau des Prompts |

Bewusst nicht enthalten: der Befehlsverlauf (`history.txt`) und Verweise auf private Projekte (eine Variable in `env.nu`, ein Modul in `autoload/`).

## Voraussetzungen

Zwei Zeilen in `config.nu` setzen Dateien voraus, die nicht auf jedem Rechner liegen. Fehlt eine davon, lädt Nushell `config.nu` nicht. Dann die Zeile auskommentieren:

- `use scripts/noctarow.nu *` braucht das Projekt `noctarow` unter `~/Projekte/NoctaRow/`
- `source "~/.cargo/env.nu"` braucht Rust über rustup

Außerdem: Homebrew unter `/var/home/linuxbrew/.linuxbrew`, daraus `helix`, `yazi` und `zoxide`, dazu `starship`.

## Einrichten

Auf einem frischen Rechner _noch nicht getestet_. Vorhandene Dateien werden überschrieben, vorher sichern. In Nushell, im Wurzelordner des Repositorys:

```nu
mkdir ~/.config/nushell
cp config/nushell/home/.config/nushell/env.nu config/nushell/home/.config/nushell/config.nu ~/.config/nushell/
cp config/nushell/home/.config/starship.toml ~/.config/
```

Starship und zoxide erzeugen ihre Anbindung selbst:

```nu
let autoload = ($nu.data-dir | path join vendor autoload)
mkdir $autoload
starship init nu | save -f ($autoload | path join starship.nu)
zoxide init nushell | save -f ($autoload | path join zoxide.nu)
```

Rückweg: die Sicherung zurückspielen und die beiden Dateien in `vendor/autoload` löschen.
