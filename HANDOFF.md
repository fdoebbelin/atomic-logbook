# Übergabe

| | |
|---|---|
| Stand | 2026-12-16 10:20 |
| Von Rechner | `lenovo-yoga-920-13ikb` |
| Branch | `main` = `origin/main` (alles gepusht) |
| Uncommittet | nichts |

## Ziel
Alle vier Rechner (Fedora Sway Atomic / Bluefin) im Logbuch erfassen und pflegen. Erfasst sind `lenovo-yoga-920-13ikb`, `p8b75-v` und `vivobook-asuslaptop-x515ja-r565ja`; offen ist nur noch der KI-PC (NVIDIA).

## Erledigt in dieser Session
- Yoga: zweiter Monitor (ASUS MX299, 2560×1080) über dem Laptop eingerichtet, kanshi-Profil `schreibtisch` in `~/.config/kanshi/config` und `config/desktop/lenovo-yoga-920-13ikb/home/.config/kanshi/config`. Ursache der schwarzen Noctalia-Menüs war die Überlappung beider Ausgaben auf `0,0`; behoben, vom Nutzer bestätigt. Details im Logbuch vom 2026-12-16.
- Commit `191efc7` gepusht.
- Yoga: `~/.config/sway/config.d/outputs.conf` entfernt (Sicherung `~/.config/sway/outputs.conf.bak-2026-12-16`), Positionen nur noch über kanshi. Noctalia neu gestartet, Menüs öffnen sich jetzt auf dem richtigen Monitor. Logbuch-Befund zum kanshi-Profil `dock` anhand des Journals korrigiert.

Vorige Session (VivoBook erfasst, Noctalia-v4-Entscheidung): `git show 3de6eb5:HANDOFF.md`.

## Nächster Schritt
Zuerst mit `scripts/machine-id.sh` feststellen, auf welchem Rechner die Session läuft.
- **KI-PC (NVIDIA):** erfassen wie das VivoBook (Ablauf im Erfassungseintrag von `hosts/vivobook-asuslaptop-x515ja-r565ja/log.md`).
- **`lenovo-yoga-920-13ikb`:** WLAN-Test zum Shutdown-Hänger fortsetzen (bisher 3 Läufe, 0 Hänger), Flatpak-Timer ohne Netz prüfen, Desktop-Befund 4 erst im Büro.

Weitere offene Punkte:
- Yoga, kanshi-Profil `dock` (eDP-1 aus, `DP-1` 2560×1440): greift bei jedem Monitor an `DP-1`, also praktisch bei jedem fremden Monitor oder Beamer über USB-C; scheitert, wenn der Monitor 2560×1440 nicht kann. Nutzer fragen, ob es den Dock-Monitor noch gibt; dann an dessen Beschreibung binden, sonst löschen. Das Profil `beamer` (`HDMI-A-1`) greift am Yoga wohl nie, er hat kein HDMI.
- VivoBook: kanshi wird doppelt gestartet.
- `noctarow`-Images lassen sich zurzeit nicht neu bauen (Terra ohne `noctalia-legacy`). Wenn wieder Updates nötig sind: v4-Paket anders beschaffen (z. B. RPM aus dem alten Image oder eigener Build von `noctalia-legacy`/`noctalia-qs`) oder die Entscheidung für v4 neu prüfen.
- `scripts/create-tauri-dev.sh` auf einem frischen Rechner testen.
- `p8b75-v`: bis zur Rückgabe Ende Dezember 2026 nichts Dringendes, SSD `sdb` vorher ausbauen.

## Kandidaten fürs eigene Image
| Paket | Rechner | Grund |
|---|---|---|
| `qemu-kvm`, `edk2-ovmf` | `vivobook-asuslaptop-x515ja-r565ja` | Windows-VM auf echten Datenträger, siehe `docs/runbooks/windows-vm.md` |

Ältere Kandidaten (nicht gelayert): `git show ed2802b:HANDOFF.md`.

## Entscheidungen
- `qemu-kvm` und `edk2-ovmf` bleiben auf dem VivoBook gelayert – die VM braucht ein rohes Blockgerät mit Root-Rechten (verworfen: GNOME Boxes als Flatpak; QEMU in Toolbx nicht ausprobiert).
- Lehrprojekte bringen ihre Container-Definition selbst mit (z. B. `Containerfile` im Kistenschieber); `config/distrobox/README.md` verweist nur darauf. `tauri-dev` hat keine eigene Projektdefinition, deshalb das Skript hier.
- Noctalia bleibt bei v4 (`noctalia-legacy`), Entscheidung des Nutzers vom 2026-12-15 (verworfen: Umstieg auf Noctalia 5, dort nur Beta/Nightly). Folge: Die `noctarow`-Images bleiben auf ihrem Stand, bis es wieder eine Bezugsquelle für v4 gibt; das VivoBook bleibt auf 44.20260825.0.
- GitHub-Projekte werden als `github.com/<github-user>/<projekt>` genannt (Datenschutzregel: keine Benutzernamen).
- Befehle für den Nutzer in nushell-Syntax (keine `&&`, keine Heredocs). `sudo` und Neustarts führt der Nutzer in einem eigenen Terminal aus.
- Push nur auf ausdrücklichen Auftrag des Nutzers; Commits erst nach den Prüfungen aus AGENTS.md, Abschnitt 10.
- Ältere Entscheidungen und Grundsatzfragen: `git show ed2802b:HANDOFF.md` und `git show efe1b01:HANDOFF.md`.

## Sackgassen und Erkenntnisse
- Noctalia-Menüs auf dem falschen Monitor nach einer Monitoränderung: Noctalia neu starten.
- Schwarze Noctalia-Menüs: zuerst `swaymsg -t get_outputs` auf überlappende Ausgaben prüfen. kanshi wendet das erste Profil an, dessen Ausgabenmenge genau passt (auch mit `disable`). Scheitert es, setzt kanshi nichts, und Sway nimmt seine eigenen Positionen.
- `toolbox run` startet die Login-Shell Nushell und scheitert ohne TTY („STDIN is not a TTY“). Für Abfragen im Container `podman start <name>` und `podman exec --user <user> -e HOME=/home/<user> <name> bash -c '…'`.
- `swaymsg` braucht ohne Terminal-Umgebung `SWAYSOCK=/run/user/<uid>/sway-ipc.*.sock` und `-p` für lesbare Ausgabe.
- `lscpu` gibt auf deutschem System „Modellname“ aus; `LC_ALL=C` setzen.
- Die Optane-H10-SSD erscheint als zwei NVMe-Geräte; der kleine Optane-Teil ist unter Linux ungenutzt.

## Relevante Dateien
- `AGENTS.md` – Regeln
- `hosts/vivobook-asuslaptop-x515ja-r565ja/` – neuester Steckbrief, Vorbild für den KI-PC
- `config/distrobox/README.md`, `scripts/create-tauri-dev.sh` – Container
- `docs/runbooks/windows-vm.md`, `scripts/start-winpe.sh` – Windows-VM
- `scripts/collect-desktop-config.sh`, `scripts/machine-id.sh` – Erfassung
- `README.md`, `README.de.md` – Rechnertabelle (immer gemeinsam ändern)

## Nicht in Git
- `shellcheck`: auf allen drei erfassten Rechnern über Homebrew installiert.
- VivoBook: alte Fassung von `start-winpe` in `~/.local/share/winpe/start-winpe.orig`.
- VivoBook, Podman-Speicher des Benutzers: neues Basis-Image `quay.io/fedora-ostree-desktops/sway-atomic:44` (44.20261215.0) und Zwischenschichten des gescheiterten Builds; freigeben mit `podman image prune`.
- VivoBook: Podman-Image `docker.io/koalaman/shellcheck:stable` (Notlösung vor `brew install`, kann mit `podman rmi` weg).
- Skill `/handoff` liegt unter `~/.claude/skills/handoff/`, nicht im Repo. Auf dem VivoBook schreibt er noch den Vornamen des Nutzers statt „Notiz des Nutzers“; die Änderung von `p8b75-v` ist hier nicht angekommen.
