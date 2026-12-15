# Logbuch: vivobook-asuslaptop-x515ja-r565ja

Neueste Einträge oben. Format siehe [AGENTS.md, Abschnitt 7](../../AGENTS.md#7-logbuch-format).

### 2026-12-15 – `start-winpe` durch die Fassung aus dem Repository ersetzt, Toolbx-Block in `config/nushell/`

- **Anlass:** Der Nutzer hat beiden offenen Punkten aus dem Eintrag darunter zugestimmt.
- **Änderung:**
  - Auf dem Rechner (vom Agenten ausgeführt):
    ```bash
    mkdir -p ~/.local/share/winpe
    mv ~/.local/bin/start-winpe ~/.local/share/winpe/start-winpe.orig
    install -m 755 scripts/start-winpe.sh ~/.local/bin/start-winpe
    ```
  - Im Repository: Der Toolbx-Block aus `~/.config/nushell/env.nu` dieses Rechners (Rust je Container, Prompt mit Containername) steht jetzt auch in `config/nushell/home/.config/nushell/env.nu`, Abschnitt `toolbox`. Die lokale `env.nu` ist unverändert.
- **Ergebnis:** `start-winpe` ohne Argumente zeigt die Hilfe. Die Repository-Fassung von `env.nu` lässt sich mit `nu -c 'source …/env.nu'` fehlerfrei laden. Wichtig: Der Aufruf ist jetzt `start-winpe <datenträger> [<iso>]`, nicht mehr ohne Argumente.
- **Rückweg:** `mv ~/.local/share/winpe/start-winpe.orig ~/.local/bin/start-winpe`; Repository per `git revert`.
- **Image-Stand:** `localhost/noctarow:44`, Version 44.20260825.0, `LayeredPackages: edk2-ovmf qemu-kvm`

### 2026-12-15 – Befunde geklärt, VM und Container nachbaubar dokumentiert, `shellcheck` installiert

- **Anlass:** Fragen aus der Erfassung (Eintrag darunter).
- **Änderung:**
  - **Rolle** laut Nutzer: zweiter Dozentenrechner. Hier werden Lehrprojekte vorbereitet, die über GitHub-Projekte auf anderen Systemen nutzbar werden sollen.
  - **`qemu-kvm` und `edk2-ovmf`** bleiben gelayert (Entscheidung des Nutzers). Begründung nach AGENTS.md, Abschnitt 5, und Anleitung zum Nachbauen in `docs/runbooks/windows-vm.md`. Neue Fassung des Skripts in `scripts/start-winpe.sh`: Datenträger und ISO als Argumente, verweigert eingebundene Datenträger, fragt nach `yes`, legt die NVRAM-Datei unter `~/.local/share/winpe/` aus der OVMF-Vorlage an. `~/.local/bin/start-winpe` auf dem Rechner ist unverändert.
  - **Container** dokumentiert in `config/distrobox/README.md`. Dazu lesend ausgewertet: `podman image history` des Kistenschieber-Images, `werkzeuge/toolbox.sh` im Projekt, `dnf history` in `tauri-dev` (der Container wurde dafür kurz gestartet und wieder gestoppt), Rust-Version in `~/.local/share/toolbox/tauri-dev/`. Neu: `scripts/create-tauri-dev.sh` baut `tauri-dev` nach.
  - **`shellcheck`** installiert (vom Agenten ausgeführt, auf Auftrag des Nutzers):
    ```bash
    brew install shellcheck
    ```
    Brewfile neu erzeugt.
- **Ergebnis:** `shellcheck` 0.12.0 läuft, `shellcheck scripts/*.sh` ohne Befund. `start-winpe.sh` geprüft: Ohne Argumente erscheint die Hilfe, `/dev/nvme0n1` (Systemdisk) wird verweigert, `/dev/nvme1n1` wird angezeigt und nach der Antwort `n` abgebrochen. Eine VM wurde nicht gestartet. `create-tauri-dev.sh` ist auf einem frischen Rechner _unbestätigt_.
- **Rückweg:** `brew uninstall shellcheck`; Dokumentation und Skripte per `git revert`.
- **Image-Stand:** `localhost/noctarow:44`, Version 44.20260825.0, `LayeredPackages: edk2-ovmf qemu-kvm`

### 2026-12-15 – Erfassung

- **Anlass:** Rechner ins Repository aufgenommen. Der Agent lief direkt auf diesem Rechner und hat die lesenden Befehle selbst ausgeführt.
- **Änderung:** am System nichts, nur Bestandsaufnahme:
  `hostnamectl`, `rpm-ostree status -v`, `rpm-ostree kargs`, `lscpu`, `free`, `lspci`, `lsblk`, `mokutil --sb-state`, `flatpak list --app`, `toolbox list`, `podman images`, `brew bundle dump`, `swaymsg -t get_outputs`, `rpm -q qemu-kvm edk2-ovmf`, `systemctl list-timers`, Akkuwerte aus `/sys/class/power_supply/`.
  Danach `scripts/collect-desktop-config.sh` → `config/desktop/vivobook-asuslaptop-x515ja-r565ja/`; Flatpak-Liste und Brewfile nach `config/`.
  Weil `shellcheck` fehlt, lief die Prüfung über das Container-Image `docker.io/koalaman/shellcheck:stable` (0.12.0, liegt jetzt im Podman-Speicher des Benutzers).
- **Ergebnis:** Steckbrief angelegt. Befunde:
  1. **Gelayerte Pakete `qemu-kvm` und `edk2-ovmf`** (seit 2026-10-19), Grund _unbestätigt_. Vermutlich für `~/.local/bin/start-winpe`, das eine Windows-11-Installation in einer VM auf das ganze Gerät `/dev/sda` startet. Widerspricht AGENTS.md, Abschnitt 5, solange keine Begründung vorliegt.
  2. **Image vom 2026-08-25**, Name `localhost/noctarow:44`, `AutomaticUpdates: disabled`, kein Update-Timer für Image oder Flatpaks.
  3. **Monitor-Seriennummer:** Die kanshi-Konfiguration nennt den Dell-Monitor mit Seriennummer. Das Sammelskript hat sie nicht geschwärzt. Behoben: `scripts/collect-desktop-config.sh` ersetzt in kanshi- und Sway-Dateien das letzte Wort eines Monitornamens in `output "…"` durch `<serial>`. Danach neu gesammelt.
  4. **kanshi wird doppelt gestartet:** `exec kanshi` in `~/.config/sway/config.d/kanshi.conf` und `exec_always "pkill -x kanshi; exec kanshi"` in `/etc/sway/config.d/70-output.conf`. Wirkung _unbestätigt_; durch `pkill` bleibt vermutlich nur eine Instanz.
  5. **Optane-Teil `nvme1n1`** (27,3 GiB) ohne Partitionen, ungenutzt.
  6. **`shellcheck` fehlt** auf diesem Rechner.
  7. **Container `rio-build`** vorhanden, Rio aber nicht installiert.
- **Rückweg:** `git revert` des Commits; Shellcheck-Image: `podman rmi docker.io/koalaman/shellcheck:stable`.
- **Image-Stand:** `localhost/noctarow:44`, Version 44.20260825.0, `LayeredPackages: edk2-ovmf qemu-kvm`
