# HANDOFF

Übergabe zwischen Sitzungen. Wird **am Ende jeder Sitzung** aktualisiert: „Aktueller Stand“ und „Nächste Schritte“ werden überschrieben, der „Verlauf“ bekommt oben eine Zeile dazu.

**Letzte Aktualisierung:** 2026-12-10

## Aktueller Stand

- Grundgerüst des Repositorys ist angelegt: `README.md` (EN), `README.de.md` (DE), `AGENTS.md`, `CLAUDE.md`, `HANDOFF.md`, `scripts/machine-id.sh`, `hosts/_template/`.
- Das Repository liegt öffentlich auf GitHub: https://github.com/fdoebbelin/atomic-logbook. Der erste Commit ist auf `main`. Beschreibung und Topics sind gesetzt.
- Erfasst (1 von 4): `lenovo-yoga-920-13ikb`. Fedora Sway Atomic, läuft aber auf dem abgeleiteten Image `quay.io/metarow/noctarow:44-amd64` (Version 44.20260714.0), geladen aus dem lokalen Podman-Speicher (`containers-storage`) ohne Signaturprüfung. `noctarow` ist ein eigenes Projekt des Nutzers (Firmen-Account `metarow`). Keine gelayerten Pakete. Rolle: Linux-Entwicklungssystem. Ist-Zustand vollständig erfasst (Kernel-Argumente, Flatpaks, Toolbx).
- Drei weitere Rechner sind noch nicht erfasst (jeweils Fedora Sway Atomic oder Bluefin):
  - zwei Rechner für die Dozententätigkeit. Sie werden noch erfasst, ab Januar 2027 aber nicht mehr genutzt;
  - ein KI-PC mit NVIDIA-Grafikkarte.

## Nächste Schritte

1. **`lenovo-yoga-920-13ikb`: Shutdown-Problem eingrenzen** (siehe Bekannte Probleme und Logbuch). Nächster Test: beim Herunterfahren `Esc` drücken, damit Plymouth die Textausgabe zeigt. Hängt er, ein Foto der letzten Zeilen machen.
   Danach klären, wie der Rechner aktualisiert wird (`podman pull` + `rpm-ostree upgrade`?) und wofür die Toolbx-Container da sind.
2. **Die übrigen drei Rechner erfassen** (zuerst die beiden Dozentenrechner, solange sie noch verfügbar sind). Auf jedem Rechner ausführen und die Ausgabe einfügen:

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
- **`noctarow` und das eigene Image:** Ist `noctarow` das geplante eigene Image, dessen Basis, oder bleibt es getrennt von `image/` in diesem Repository?
- **Dozentenrechner:** Nutzung endet Ende Dezember 2026. Nur erfassen, nicht in die Image-Planung einbeziehen? Was passiert danach mit den Einträgen in `hosts/` (archivieren oder löschen)?
- **KI-PC (NVIDIA):** Treiber über eine NVIDIA-Variante des Basis-Images (z. B. `bluefin-nvidia`) oder über das eigene Image?
- **Sprache der Commit-Messages:** vorläufig Englisch (siehe AGENTS.md); bei Bedarf ändern.

## Kandidaten fürs eigene Image

Pakete, die auf einem oder mehreren Rechnern per `rpm-ostree install` gelayert sind und deshalb ins Image gehören könnten:

| Paket | Rechner | Grund |
|---|---|---|
| – | – | – |

## Bekannte Probleme

- **`lenovo-yoga-920-13ikb` schaltet sich nach dem Shutdown manchmal nicht aus.** Er läuft dann die Nacht durch, bis der Akku leer ist, und wird warm. Das Journal endet sauber bei `systemd-shutdown`, der Hänger liegt also danach. Belegt für die Nacht vom 2026-12-09 auf den 2026-12-10 (77 % → 6 %). Verdacht (_unbestätigt_): WLAN-Firmware `ath10k` (QCA6174). Details im Logbuch des Rechners.

## Verlauf

- **2026-12-10** – `lenovo-yoga-920-13ikb`: Ist-Zustand vervollständigt; Shutdown-Problem untersucht und eingegrenzt (Hänger nach `systemd-shutdown`).
- **2026-12-10** – Ersten Rechner erfasst: `lenovo-yoga-920-13ikb` (Fedora Sway Atomic, Image `noctarow`, Linux-Entwicklungssystem). Rollen der übrigen drei Rechner bekannt.
- **2026-12-10** – Topics auf GitHub per `gh repo edit` eingetragen; Beschreibung geprüft.
- **2026-12-10** – Repository auf GitHub angelegt (öffentlich) und ersten Commit gepusht.
- **2026-12-10** – Projekt angelegt: Name, Beschreibung, README (EN/DE), AGENTS.md, HANDOFF.md, Skript für die Rechner-ID, Vorlagen für Rechner.
