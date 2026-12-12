# Yazi

Konfiguration für den Dateimanager [Yazi](https://yazi-rs.github.io/) mit Vorschau für Obsidian-Notizen und Mermaid-Diagramme, Farbschema Solarized Light. Stand: `lenovo-yoga-920-13ikb`, 2026-12-12. Der Ordner `home/` bildet das Home-Verzeichnis nach.

| Datei | Zweck |
|---|---|
| `.config/yazi/` | Yazi selbst: Tasten, Vorschau, Farbschema. Die Plugins stehen in `package.toml` und werden nachgeladen |
| `.local/bin/ofm-preview` | bereitet Obsidian-Markdown auf (Wikilinks, Callouts, Hervorhebungen) und zeigt es mit `glow` |
| `.local/bin/mermaid-view` | rendert die Mermaid-Diagramme einer Notiz als Bild (Taste `M` in Yazi) |
| `.config/glow/`, `.config/mermaid/` | Solarized-Light-Stile für `glow` und `mmdc` |

Das Farbschema ist von [peterfication/solarized.yazi](https://github.com/peterfication/solarized.yazi) abgeleitet (MIT, Lizenztexte liegen im Ordner).

## Voraussetzungen

- Nushell (`nu`) im `PATH`, beide Skripte sind darin geschrieben
- `~/.local/bin` im `PATH`
- aus Homebrew: `yazi glow mermaid-cli rich-cli ouch eza helix`
- `git`, weil `ya pkg` die Plugins damit lädt
- für Mermaid zusätzlich der Browser, den `mmdc` verlangt. Fehlt er oder ist er nach `brew upgrade` veraltet, nennt die Fehlermeldung die Version:

  ```nu
  cd $"(brew --prefix mermaid-cli)/libexec/lib/node_modules/@mermaid-js/mermaid-cli/node_modules"
  node .bin/browsers install chrome-headless-shell@<version> --path ~/.cache/puppeteer
  ```

## Einrichten

Auf einem frischen Rechner _noch nicht getestet_. Vorhandene Dateien werden überschrieben, vorher sichern. In Nushell, im Wurzelordner des Repositorys:

```nu
mkdir ~/.config ~/.local/bin
cp -r config/yazi/home/.config/yazi config/yazi/home/.config/glow config/yazi/home/.config/mermaid ~/.config/
cp config/yazi/home/.local/bin/mermaid-view config/yazi/home/.local/bin/ofm-preview ~/.local/bin/
ya pkg install
```

Rückweg: die kopierten Ordner und Skripte löschen oder die Sicherung zurückspielen.
