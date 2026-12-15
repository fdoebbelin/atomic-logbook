# Logbuch: p8b75-v

Neueste Einträge oben. Format siehe [AGENTS.md, Abschnitt 7](../../AGENTS.md#7-logbuch-format).

### 2026-12-15 – Image-Update bewusst ausgesetzt

- **Anlass:** Befund 2 der Erfassung (Image seit 2026-09-08 nicht aktualisiert). Im Eintrag „Befunde der Erfassung mit dem Nutzer geklärt“ stand dazu „hängt noch, Ursache offen“.
- **Änderung:** keine. Klarstellung des Nutzers: Es gibt kein technisches Problem. Er hat das Image nur nicht weiter aktualisiert, weil auf diesem System alles läuft. Der Rechner wird Ende Dezember 2026 zurückgegeben.
- **Ergebnis:** Befund 2 ist erledigt. Bis zur Rückgabe wird das Image nicht aktualisiert.
- **Rückweg:** entfällt.
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, keine gelayerten Pakete

### 2026-12-15 – `agy` und doppelte Bazaar-Installation entfernt

- **Anlass:** Befunde 4 und 5 der Erfassung. Ein dritter KI-Agent neben Claude Code und opencode wird nicht gebraucht (wie auf dem Yoga am 2026-12-12). Bazaar war systemweit und für den Benutzer installiert, beide in Version 0.9.7.
- **Änderung:** vom Agenten ausgeführt:
  ```bash
  rm ~/.local/bin/agy                    # Antigravity CLI 1.1.14, 198 MB
  rmdir ~/.cache/antigravity             # leerer Cache-Ordner
  flatpak uninstall --user -y io.github.kolunmi.Bazaar
  ```
  Die systemweite Installation von Bazaar bleibt (wie auf dem Yoga). `~/.gemini/` (18 MB) bleibt ebenfalls, wie auf dem Yoga.
- **Ergebnis:** `~/.local/bin/agy` und `~/.cache/antigravity` gibt es nicht mehr. `flatpak list --app` zeigt Bazaar nur noch als `system`. Die Daten in `~/.var/app/io.github.kolunmi.Bazaar/` sind unverändert, weil beide Installationen sie gemeinsam nutzen.
- **Rückweg:** `flatpak install --user flathub io.github.kolunmi.Bazaar`; Antigravity CLI neu installieren.
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, keine gelayerten Pakete

### 2026-12-15 – Reste von `wezterm` entfernt

- **Anlass:** Nach dem Entfernen von `wezterm` waren die Copr-Paketquelle und die Konfiguration übrig. Der Nutzer wollte beides weg haben.
- **Änderung:**
  - `~/.config/wezterm/` (nur `wezterm.lua`, 11 Zeilen: ohne Fensterrahmen und Tableiste, Farbschema Solarized Light, Nushell als Shell) mit `gio trash ~/.config/wezterm` in den Papierkorb verschoben (vom Agenten ausgeführt).
  - `/etc/yum.repos.d/_copr:copr.fedorainfracloud.org:wezfurlong:wezterm-nightly.repo` mit `sudo rm` gelöscht (vom Nutzer ausgeführt). Die Datei gehörte zu keinem Paket (`rpm -qf`) und lag nicht im Image, war also am 2026-10-06 von Hand angelegt worden. Die vorgeschlagene Sicherung nach `~/wezterm-nightly.repo.bak` existiert nicht.
- **Ergebnis:** In `/etc/yum.repos.d/` und `~/.config/` gibt es keinen Eintrag mit `wezterm` mehr. Der Ordner liegt in `~/.local/share/Trash/files/wezterm`.
- **Rückweg:**
  - Konfiguration: `mv ~/.local/share/Trash/files/wezterm ~/.config/wezterm` (solange der Papierkorb nicht geleert ist).
  - Paketquelle: neu von Copr laden (_unbestätigt_, ob der Inhalt genau der alten Datei entspricht):
    ```bash
    sudo curl -o "/etc/yum.repos.d/_copr:copr.fedorainfracloud.org:wezfurlong:wezterm-nightly.repo" \
      https://copr.fedorainfracloud.org/coprs/wezfurlong/wezterm-nightly/repo/fedora-44/wezfurlong-wezterm-nightly-fedora-44.repo
    ```
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, keine gelayerten Pakete

### 2026-12-15 – `wezterm` entfernt, `shellcheck` installiert

- **Anlass:** Befund 1 der Erfassung: `wezterm` war gelayert und wird nicht mehr gebraucht (Rio ist vorhanden). `shellcheck` fehlte für die Prüfung vor dem Commit (AGENTS.md, Abschnitt 10).
- **Änderung:** vom Nutzer in einem eigenen Terminal ausgeführt:
  ```bash
  rpm-ostree uninstall wezterm
  systemctl reboot
  brew install shellcheck
  ```
  Laut Journal lief die Transaktion `PkgChange` von 08:00:47 bis 08:01:20 erfolgreich, Neustart um 08:06.
- **Ergebnis:** `rpm-ostree status`: Das gebootete Deployment hat keine `LayeredPackages` mehr, das Rollback-Deployment enthält noch `wezterm`. `rpm -q wezterm` meldet „nicht installiert“. `shellcheck` 0.12.0 läuft, `shellcheck scripts/*.sh` ohne Befund. Übrig bleiben die Copr-Datei `wezterm-nightly` in `/etc/yum.repos.d/` und `~/.config/wezterm/`.
- **Rückweg:** `rpm-ostree rollback` und neu starten (bringt `wezterm` zurück); `brew uninstall shellcheck`.
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, keine gelayerten Pakete

### 2026-12-15 – Befunde der Erfassung mit dem Nutzer geklärt

- **Anlass:** Fragen aus der Erfassung (Eintrag darunter).
- **Änderung:** nur Dokumentation und Repository, am Rechner nichts:
  - **Rolle:** Dozentendesktop. Von Interesse ist vor allem der Anschluss des dritten Monitors. Dazu lesend ausgewertet: `systemctl status displaylink-driver.service`, `lsusb -t`, `lsusb -v`, `modinfo evdi`, `rpm -qi displaylink`, `journalctl -b`. Ergebnis im Steckbrief unter „Dritter Monitor über DisplayLink“.
  - **`wezterm`:** wird nicht mehr gebraucht und soll entfernt werden (Befund 1). Der Befehl liegt beim Nutzer, Eintrag folgt.
  - **Image-Update:** hängt noch, Ursache offen (Befund 2).
  - **Erste SSD (`sda`):** enthält das System, mit dem der Rechner übergeben wird. Die zweite SSD (`sdb`, Fedora Sway Atomic) baut der Nutzer bei der Rückgabe aus.
  - **Sammelskript (Befund 6) behoben:** `scripts/collect-desktop-config.sh` erkennt jetzt auch das Paket `noctalia-legacy` (`versions.txt`, Zeile `noctalia:` statt `noctalia-shell:`) und kopiert `~/.config/sway/scripts/`. Danach neu gesammelt, `collabora-start.nu` liegt jetzt in `config/desktop/p8b75-v/`.
- **Ergebnis:** `versions.txt` zeigt `noctalia-legacy-4.7.7-3.fc44.x86_64`; `sway-user-extra-entries.txt` entfällt, weil `scripts` jetzt mitkopiert wird.
- **Rückweg:** `git revert` des Commits.
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, `LayeredPackages: wezterm`

### 2026-12-15 – Erfassung

- **Anlass:** Rechner ins Repository aufgenommen. Der Agent lief direkt auf diesem Rechner und hat die lesenden Befehle selbst ausgeführt.
- **Änderung:** keine am Rechner, nur Bestandsaufnahme:
  `hostnamectl`, `rpm-ostree status -v`, `rpm-ostree kargs`, `lspci`, `lsusb`, `lsblk`, `lscpu`, `free`, `mokutil --sb-state`, `flatpak list --app`, `toolbox list`, `podman images`, `brew bundle dump`, `swaymsg -t get_outputs`, `rpm -qi wezterm`, `systemctl list-timers`.
  Danach `scripts/collect-desktop-config.sh` → `config/desktop/p8b75-v/`; Flatpak-Liste und Brewfile nach `config/`.
- **Ergebnis:** Steckbrief angelegt. Befunde:
  1. **Gelayertes Paket `wezterm`** (Nightly aus Copr, seit 2026-10-06), Grund _unbestätigt_. Widerspricht der Reihenfolge in AGENTS.md, Abschnitt 5, solange keine Begründung vorliegt.
  2. **Image seit 2026-09-08 nicht aktualisiert**, Name `localhost/noctarow-displaylink:44`. Kein Update-Timer für Image oder Flatpaks.
  3. **Rollback-Deployment** ist dasselbe Image ohne `wezterm`, kein Fedora-Standard-Image als Rückweg.
  4. **Bazaar doppelt** installiert (System und Benutzer).
  5. **`agy`** liegt noch in `~/.local/bin/` (auf dem Yoga entfernt), `zoxide` doppelt (0.10.0 in `~/.local/bin/` und über Homebrew).
  6. **Sammelskript:** `versions.txt` meldet Noctalia als „nicht installiert“, weil das Paket hier `noctalia-legacy` heißt; `~/.config/sway/scripts/` wird nicht mitkopiert.
  7. **kanshi** installiert, aber ohne Konfiguration; die Monitoranordnung steht fest in `~/.config/sway/config.d/outputs.conf`.
- **Rückweg:** entfällt.
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, `LayeredPackages: wezterm`
