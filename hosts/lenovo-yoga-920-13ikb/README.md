# lenovo-yoga-920-13ikb

Steckbrief: beschreibt den **aktuellen** Zustand des Rechners. Der Verlauf steht in [`log.md`](log.md).

| Feld | Wert |
|---|---|
| ID | `lenovo-yoga-920-13ikb` |
| Hardware | `Lenovo` `Lenovo YOGA 920-13IKB` |
| Basis | Fedora Sway Atomic, über das abgeleitete Image `noctarow` (eigenes Projekt, gepflegt über den Firmen-Account `metarow` auf quay.io) |
| Betriebssystem | Fedora Linux 44.20260714.0 (Sway Atomic) |
| Kernel | `7.1.3-200.fc44.x86_64` |
| Image-Referenz | `ostree-unverified-image:containers-storage:quay.io/metarow/noctarow:44-amd64` |
| Image-Version | 44.20260714.0 (2026-08-14T17:33:07Z) |
| Rolle | Linux-Entwicklungssystem (freiberufliche Arbeit) |
| Erfasst am | 2026-12-10 |

## Deployment

Gekürzte Ausgabe von `rpm-ostree status --booted`, Stand 2026-12-10:

```text
State: idle
BootedDeployment:
● ostree-unverified-image:containers-storage:quay.io/metarow/noctarow:44-amd64
                   Digest: sha256:ba500daa0cbc553a68cba753994b576dca797e46bdddeecbbd48a55251ae26c1
                  Version: 44.20260714.0 (2026-08-14T17:33:07Z)
```

Auffällig:

- **`ostree-unverified-image`:** Die Signatur des Images wird beim Update nicht geprüft.
- **`containers-storage:`:** Das Image kommt aus dem lokalen Podman-Speicher, nicht direkt aus der Registry. `rpm-ostree upgrade` sieht ein neues Image deshalb erst, wenn es vorher mit `podman pull` lokal geholt wurde (_unbestätigt_, wie das auf diesem Rechner abläuft).
- Das zweite (Rollback-)Deployment ist das Fedora-Standard-Image: `ostree-unverified-registry:quay.io/fedora-ostree-desktops/sway-atomic:44`, Version 44.20260724.0. Im GRUB-Menü lässt es sich direkt starten, zum Beispiel für einen Vergleichstest.
- Das Image ist nicht das Fedora-Standard-Image `quay.io/fedora/fedora-sway-atomic`, sondern das eigene Image `noctarow`.

## Gelayerte Pakete

Keine: `rpm-ostree status --booted` zeigt keine `LayeredPackages`.

| Paket | Seit | Grund |
|---|---|---|

## Kernel-Argumente

Abweichungen vom Standard (`rpm-ostree kargs`): keine eigenen. Vorhanden sind nur die Standardargumente:

```text
ostree=/ostree/boot.0/fedora/<checksum>/0 rhgb quiet root=UUID=<uuid> vconsole.keymap=de-nodeadkeys rootflags=subvol=root rw
```

## Flatpaks

Liste in [`config/flatpak/lenovo-yoga-920-13ikb.list`](../../config/flatpak/lenovo-yoga-920-13ikb.list): 17 Apps, alle von Flathub, systemweit installiert (Stand 2026-12-12). Updates laufen täglich über `flatpak-auto-update.timer` in `/etc/systemd/system/` (Quelle: [`config/systemd/system/`](../../config/systemd/system/)).

## Homebrew

Homebrew liegt unter `/var/home/linuxbrew/.linuxbrew`. 19 bewusst installierte Programme, Liste in [`config/brew/lenovo-yoga-920-13ikb.Brewfile`](../../config/brew/lenovo-yoga-920-13ikb.Brewfile), mit Abhängigkeiten 81 Pakete (Stand 2026-12-12). Dazu ein Cask für die Schrift JetBrainsMono Nerd Font (liegt in `~/.local/share/fonts/`). Keine zusätzlichen Taps. Updates von Hand: `brew upgrade`.

## Programme im Home-Verzeichnis

Stand 2026-12-12. Keine Paketverwaltung hält diese Programme gemeinsam aktuell.

| Programm | Version | Ort | Herkunft |
|---|---|---|---|
| Claude Code | 2.1.346 | `~/.local/bin/claude` | Shellskript `https://claude.ai/install.sh` |
| opencode (neben Claude Code für agentisches Programmieren) | 2.1.2 | `~/.opencode/bin/` | Shellskript `https://opencode.ai/v2/install` |
| Nushell (Konfiguration in [`config/nushell/`](../../config/nushell/)) | 0.116.0 | `~/.local/share/nushell/`, Link in `~/.local/bin/nu` | Archiv von den GitHub-Releases |
| Starship | 1.26.0 | `~/.local/bin/` | Shellskript `https://starship.rs/install.sh` |
| Go | 1.27.3 | `~/.local/opt/go` | Shellskript `https://webi.sh/golang` |
| `webi` | – | `~/.local/bin/` | Installationshelfer von webinstall.dev |
| `bootdev` | 1.32.6 | `~/go/bin/` | `go install` |
| Rust (stable) | rustup 1.29.0 | `~/.cargo`, `~/.rustup` | rustup |
| Rio (Standardterminal, Reserve `foot`) | 0.5.28 | `~/.cargo/bin/rio`, Starter `~/.local/share/applications/com.rioterm.Rio.desktop` | im Container `rio-build` mit cargo gebaut: [`scripts/build-rio.sh`](../../scripts/build-rio.sh) |
| Tauri CLI | 2.11.4 | `~/.cargo/bin/cargo-tauri` | cargo (`tauri-cli`) |
| `obsidian` | – | `~/.local/bin/` | Kommandozeilenzugriff auf das laufende Obsidian |
| `mermaid-view`, `ofm-preview` | – | `~/.local/bin/` | Nushell-Skripte für die Vorschau in Yazi, gesichert in [`config/yazi/`](../../config/yazi/) |

## Container (Toolbx / Distrobox)

Toolbx, alle auf `registry.fedoraproject.org/fedora-toolbox:44`. Distrobox ist nicht installiert.

Die sechs am 2026-12-12 erfassten Container werden gebraucht und bleiben; `codekasten` kam am 2026-12-14 dazu. Bis auf `rio-build` gehören sie zu Entwicklungsarbeiten außerhalb dieses Repositorys; hier steht nur, was zusätzlich zum Basis-Image installiert wurde (laut `dnf history`, Stand 2026-12-12, `codekasten` 2026-12-14).

| Name | Zweck | Mit `dnf install` ergänzt |
|---|---|---|
| `rio-build` | baut Rio | `cargo gcc-c++ cmake freetype-devel fontconfig-devel libxkbcommon-devel glslang` |
| `tauri-dev` | lokale Entwicklung (Tauri) | `webkit2gtk4.1-devel gtk3-devel glib2-devel gcc gcc-c++ make pkg-config openssl-devel curl wget xdg-utils file patchelf desktop-file-utils squashfs-tools smartmontools ddrescue` |
| `glas` | lokale Entwicklung (PHP, MariaDB) | `php-cli php-mbstring php-xml php-pdo php-mysqlnd php-intl php-zip php-bcmath php-process php-gd php-sodium php-pecl-pcov composer nodejs npm mariadb-server unzip chromium chromedriver` |
| `qemu` | virtuelle Maschinen | `qemu-system-x86 qemu-img qemu-ui-gtk qemu-audio-pipewire xorriso` |
| `rescue` | Datenrettung | `ddrescue` |
| `hwtools` | Hardware auslesen | `edid-decode` |
| `codekasten` | _unbestätigt_ | `git gh uv rustup gcc` |

Homebrew ist in Toolbx-Containern nicht sichtbar. In `codekasten` macht ein Symlink `/home/linuxbrew` → `/run/host/var/home/linuxbrew` die Programme verfügbar (siehe [Logbuch](log.md) vom 2026-12-14). Nach dem Neuanlegen des Containers muss er wieder angelegt werden.

## Desktop

Sway 1.11 mit Noctalia 4.7.7 als Panel und Shell, Monitorprofile über kanshi 1.9.0. Die vollständige Konfiguration aller drei Schichten (Image, `/etc`, Home) liegt in [`config/desktop/lenovo-yoga-920-13ikb/`](../../config/desktop/lenovo-yoga-920-13ikb/) (Stand 2026-12-12).

| Schicht | Eigene Dateien |
|---|---|
| `/etc/sway/config.d/` | `50-keyboard.conf` (Tastatur, Touchpad), `70-output.conf` (eDP-1, kanshi-Start) |
| `~/.config/sway/` | `config` (bindet `/etc/sway/config` ein), `config.d/50-obsidian-floating.conf`, `config.d/60-terminal.conf` (Rio); Monitorpositionen nur über kanshi |
| `~/.config/kanshi/config` | Profile `mobil`, `beamer`, `schreibtisch` (ASUS MX299 über dem Laptop), `dock` |
| Noctalia | Abweichungen vom Standard in `noctalia-settings-vs-default.txt` |
| Flatpak-Overrides | `~/.local/share/flatpak/overrides/md.obsidian.Obsidian` (`sockets=wayland`, derzeit wirkungslos) |
| `~/.config/mimeapps.list` | Markdown öffnet Obsidian |

Befunde (Auflösung und Tastenwiederholung – erledigt, doppelte Drop-ins, fehlende Bildschirmsperre) im [Logbuch](log.md) vom 2026-12-11.

## Besonderheiten

- **Display:** Full HD (1920×1080, AU Optronics), nicht 4K. Skalierung 1.5 (logisch 1280×720), so gewollt; 1.25 war zu klein. Die frühere 4K-Annahme ist seit 2026-12-11 entfernt.
- **WLAN:** Qualcomm Atheros QCA6174 (Treiber `ath10k_pci`). Meldet in fast jedem Boot `failed to remove key … from hardware (-110)`, also einen Timeout der WLAN-Firmware.
- **Suspend:** Standardmodus ist `s2idle`, `deep` (S3) wird ebenfalls angeboten (`/sys/power/mem_sleep`). Suspend und Resume über den Deckel funktionieren laut Journal.
- **Bekanntes Problem:** Das Gerät schaltet sich nach dem Herunterfahren manchmal nicht aus, siehe [Logbuch](log.md) vom 2026-12-10.

## Offene Punkte

- Klären, wie `noctarow` zum geplanten eigenen Image in `image/` steht (dasselbe, Basis dafür oder getrennt)
- Klären, ob ein signiertes Image (`ostree-image-signed:docker://…`) statt `ostree-unverified-image:containers-storage:…` möglich ist
- Zweck der Toolbx-Container nachtragen
- Desktop-Befunde vom 2026-12-11 beheben: Auflösung und Tastenwiederholung erledigt; offen sind doppelte Drop-ins, widersprüchliche Monitorangaben, Bildschirmsperre, Telemetrie, alte Sicherung
- Gerät schaltet sich nach dem Shutdown manchmal nicht aus (Diagnose läuft)
