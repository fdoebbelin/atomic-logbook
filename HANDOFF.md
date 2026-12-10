# HANDOFF

Übergabe zwischen Sitzungen. Wird **am Ende jeder Sitzung** aktualisiert: „Aktueller Stand“ und „Nächste Schritte“ werden überschrieben, der „Verlauf“ bekommt oben eine Zeile dazu.

**Letzte Aktualisierung:** 2026-12-10

## Aktueller Stand

- Grundgerüst des Repositorys ist angelegt: `README.md` (EN), `README.de.md` (DE), `AGENTS.md`, `CLAUDE.md`, `HANDOFF.md`, `scripts/machine-id.sh`, `hosts/_template/`.
- Das Repository liegt öffentlich auf GitHub: https://github.com/fdoebbelin/atomic-logbook. Der erste Commit ist auf `main`.
- Noch kein Rechner ist erfasst. Bekannt ist nur: vier Rechner, jeweils Fedora Sway Atomic oder Bluefin.

## Nächste Schritte

1. **Topics auf GitHub eintragen** (Zahnrad neben „About“): `fedora-atomic`, `sway`, `bluefin`, `universal-blue`, `rpm-ostree`, `bootc`, `immutable-linux`, `flatpak`, `distrobox`, `dotfiles`. Prüfen, ob die Beschreibung gesetzt ist.
2. **Die vier Rechner erfassen.** Auf jedem Rechner ausführen und die Ausgabe einfügen:

   ```bash
   hostnamectl | grep -iE "hardware (vendor|model)|operating system|kernel"
   ```

   ```bash
   rpm-ostree status --booted
   ```

   Daraus legt der Agent `hosts/<id>/README.md` und `hosts/<id>/log.md` aus den Vorlagen an und trägt den Rechner in die Tabellen beider READMEs ein.
3. **Lizenz festlegen** (Vorschlag: MIT für Skripte und Image, CC BY 4.0 für Dokumentation).
4. Erste Runbooks unter `docs/runbooks/` schreiben: Update, Rollback, Pinning.

## Offene Entscheidungen

- **Image-Build:** einfaches Containerfile mit eigenem Workflow oder BlueBuild-Rezept?
- **Anzahl Images:** je ein eigenes Image für Sway Atomic und Bluefin, oder alle Rechner auf eine Basis bringen?
- **Dotfiles-Verwaltung:** chezmoi, GNU Stow oder als Teil des Images (`/etc/skel`, `/usr/share`)?
- **Lizenz:** siehe Nächste Schritte.
- **Sprache der Commit-Messages:** vorläufig Englisch (siehe AGENTS.md); bei Bedarf ändern.

## Kandidaten fürs eigene Image

Pakete, die auf einem oder mehreren Rechnern per `rpm-ostree install` gelayert sind und deshalb ins Image gehören könnten:

| Paket | Rechner | Grund |
|---|---|---|
| – | – | – |

## Bekannte Probleme

Keine.

## Verlauf

- **2026-12-10** – Repository auf GitHub angelegt (öffentlich) und ersten Commit gepusht.
- **2026-12-10** – Projekt angelegt: Name, Beschreibung, README (EN/DE), AGENTS.md, HANDOFF.md, Skript für die Rechner-ID, Vorlagen für Rechner.
