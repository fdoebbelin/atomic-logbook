# Übergabe

| | |
|---|---|
| Stand | 2026-12-22, `p8b75-v` läuft mit dem Noctalia-Greeter aus dem NoctaRow-Image |
| Von Rechner | `p8b75-v` |
| Branch | `main` = `origin/main` (alles gepusht) |
| Uncommittet | nichts; NoctaRow ist ebenfalls gepusht (`main`, `31b09d2`) |

## Ziel
Alle vier Rechner (Fedora Sway Atomic / Bluefin) im Logbuch erfassen und pflegen. Erfasst sind `lenovo-yoga-920-13ikb`, `p8b75-v` und `vivobook-asuslaptop-x515ja-r565ja`; offen ist nur noch der KI-PC (NVIDIA).

## Erledigt in dieser Session
- 2026-12-22, `p8b75-v`: Der Nutzer hat SDDM durch den Noctalia-Greeter (`greetd`) ersetzt; danach fehlten `~/.local/bin` und Homebrew im `PATH` („`zoxide` not found“). Behoben über `~/.config/environment.d/10-path.conf`, vom Nutzer bestätigt. Der Greeter ist nur zum Test gelayert und kommt seitdem fest aus dem NoctaRow-Image, vom Nutzer bestätigt. Aussehen übernehmen: `noctalia msg greeter-sync`.
- 2026-12-22, `p8b75-v`: Noctalia-5-Leiste und Dock nach Wunsch des Nutzers eingestellt (Leiste über die ganze Breite und schmaler, Rakete links, nur Eule rechts; Dock kleiner und nur mit laufenden Programmen; Kontrollzentrum oben rechts, 560 px breit; Uhr mit Wochentag und Datum; `TERMINAL=foot` über environment.d, wirkt erst nach neuer Anmeldung). Der Nutzer will Schritt für Schritt weitere Teile der Oberfläche wiederherstellen. Details stehen im Logbuch.
- `p8b75-v`: Image `localhost/noctarow-displaylink:45` (Fedora 45, Noctalia 5) gebaut, der Wechsel ist erfolgt. DisplayLink-Monitor blieb nach dem Aufwecken dunkel, gelöst mit `displays-on.sh`. Details im Logbuch vom 2026-12-21.
- NoctaRow: Branch `fedora-45` durchgesehen, `oo7-daemon` im `Containerfile` eingeschaltet, Terra-Reste und `--noctalia-ref` entfernt, in `main` integriert und gepusht (`a6b643a`). README und Doku auf Fedora 45 und Noctalia 5 nachgezogen (`361fda8`).
- `p8b75-v`: geprüft, in `~/.config/gh/hosts.yml` steht kein Token mehr.

Vorige Session (Yoga):
- Yoga: zweiter Monitor (ASUS MX299, 2560×1080) über dem Laptop eingerichtet, kanshi-Profil `schreibtisch` in `~/.config/kanshi/config` und `config/desktop/lenovo-yoga-920-13ikb/home/.config/kanshi/config`. Ursache der schwarzen Noctalia-Menüs war die Überlappung beider Ausgaben auf `0,0`; behoben, vom Nutzer bestätigt. Details im Logbuch vom 2026-12-16.
- Commit `191efc7` gepusht.
- Yoga: `~/.config/sway/config.d/outputs.conf` entfernt (Sicherung `~/.config/sway/outputs.conf.bak-2026-12-16`), Positionen nur noch über kanshi. Noctalia neu gestartet, Menüs öffnen sich jetzt auf dem richtigen Monitor. Logbuch-Befund zum kanshi-Profil `dock` anhand des Journals korrigiert.
- Yoga: kanshi-Profil `dock` gelöscht (Monitor gibt es nicht mehr), Sicherung `~/.config/kanshi/config.bak-2026-12-16`.

Vorige Session (VivoBook erfasst, Noctalia-v4-Entscheidung): `git show 3de6eb5:HANDOFF.md`.

## Nächster Schritt
Zuerst mit `scripts/machine-id.sh` feststellen, auf welchem Rechner die Session läuft.
- **`p8b75-v`, Greeter-Reste:** `/etc/tmpfiles.d/noctalia-greeter.conf` und `/etc/yum.repos.d/terra.repo` löschen. Läuft der Greeter dauerhaft stabil, SDDM aus dem Image nehmen.
- **`p8b75-v`:** Konfiguration abgeschlossen, Schlüsselbund läuft, kein Token mehr in `~/.config/gh/hosts.yml`. Offen ist nur der Ausbau der SSD vor der Rückgabe (siehe unten).
- **NoctaRow abschließen:** siehe Abschnitt „Notiz für NoctaRow“.
- **KI-PC (NVIDIA):** erfassen wie das VivoBook (Ablauf im Erfassungseintrag von `hosts/vivobook-asuslaptop-x515ja-r565ja/log.md`).
- **`lenovo-yoga-920-13ikb`:** WLAN-Test zum Shutdown-Hänger fortsetzen (bisher 3 Läufe, 0 Hänger), Flatpak-Timer ohne Netz prüfen, Desktop-Befund 4 erst im Büro.

Weitere offene Punkte:
- Yoga, kanshi-Profil `beamer` erwartet `HDMI-A-1`; der Yoga hat kein HDMI, Beamer kommen über USB-C als `DP-1`. Beim nächsten Beamer-Einsatz Beschreibung mit `swaymsg -t get_outputs` lesen und Profil anpassen.
- VivoBook: kanshi wird doppelt gestartet.
- `noctarow`-Images mit Noctalia v4 (Yoga, VivoBook) lassen sich zurzeit nicht neu bauen (Terra ohne `noctalia-legacy`). Wenn wieder Updates nötig sind: v4-Paket anders beschaffen (z. B. RPM aus dem alten Image oder eigener Build von `noctalia-legacy`/`noctalia-qs`) oder die Entscheidung für v4 neu prüfen.
- `scripts/create-tauri-dev.sh` auf einem frischen Rechner testen.
- `p8b75-v`: vor der Rückgabe Ende Dezember 2026 die SSD des Nutzers ausbauen (gleiches Modell wie die andere, erkennbar am eingerichteten Benutzer).

## Notiz für NoctaRow (Projekt `~/Projekte/NoctaRow`)
Stand 2026-12-21: `fedora-45` ist per Fast-Forward in `main` integriert (`a6b643a`), danach kam auf `main` die Doku dazu (`361fda8`); alles gepusht. `main` baut damit Fedora 45 mit Noctalia 5. Letzter Stand mit Fedora 44 und Noctalia 4: `936b1e9`.

**Fertig und auf `p8b75-v` im Betrieb**
- `Containerfile`: `ARG FEDORA_MAJOR=45`, Noctalia 5 (`noctalia`) aus den Fedora-Updates statt `noctalia-legacy` aus Terra, QML-Kopie nach `/usr/share/noctarow/noctalia-shell` entfällt, Guards auf v5 angepasst.
- `Containerfile.displaylink`: `evdi`-Version aus dem Paket abgeleitet, Copr-Schlüssel wird importiert.
- `overlay/`: `95-noctalia.conf` startet `noctalia`, Kommentar in `90-swayidle.conf`.
- `scripts/noctarow.nu`: Standard-Tag 45; `apply-host` kopiert auch `noctalia.toml` und `*.sh`.
- `hosts/dozenten-pc/`: `noctalia.toml`, `displays-on.sh`, README.

**Fertig in `main`, noch nicht im laufenden Image**
- `Containerfile`: `systemctl --global enable oo7-daemon.service`, weil Fedora 45 `gnome-keyring` durch `oo7-daemon` ersetzt, ihn aber nicht einschaltet. In einem Test-Build des Basis-Images geprüft (`enabled`). Die vorhandenen `:45`-Images enthalten das noch nicht; auf `p8b75-v` ist der Dienst von Hand eingeschaltet.
- `terra.repo`, `terra.repo.bak`, `--noctalia-ref` und `NOCTALIA_REF` entfernt, README-Tabelle und die Warnung zu `--tag` in `docs/03` angepasst.

**Noch zu tun**
1. Entscheiden, ob Yoga und VivoBook auf Noctalia 5 wechseln. Sie laufen noch mit Noctalia 4 auf Fedora 44; ein Neubau aus `main` bringt ihnen Noctalia 5. Vorher je eine `noctalia.toml` in `hosts/yoga920/` und `hosts/asus-x515ja/` anlegen, sonst sind Sperre und Bildschirm-aus bei Inaktivität ausgeschaltet.
2. Erledigt am 2026-12-22: `:45`-Images (Basis und DisplayLink) neu gebaut, mit `oo7-daemon` und Noctalia-Greeter; auf `p8b75-v` im Betrieb. Yoga und VivoBook bekommen den Greeter mit dem Wechsel auf 45, ihre `greeter.toml` liegt bereit, ist aber ungetestet.
3. Doku-Reste: `docs/06` nennt im Umschaltbefehl `:44` und prüft mit `pgrep -a qs` (passt nur zu Noctalia 4, beim Wechsel des Yoga ändern). `docs/10`, `docs/13` und `docs/19` bis `docs/22` enthalten noch einzelne Verweise auf 44.
4. **VPN:** Die NetworkManager-Module für L2TP, Libreswan, SSTP und VPNC fehlen gegenüber dem Image `:44`. Prüfen, ob ein Rechner sie braucht.
5. Podman aufräumen, rund 6 GB je Image, teils mit gemeinsamen Schichten: Images ohne Namen (`podman image prune`), später die `:44`-Images. Sie sind für Yoga und VivoBook nicht nötig, lassen sich aber wegen des fehlenden `noctalia-legacy` nicht neu bauen.

**Push:** Auf `p8b75-v` ist in `gh` das persönliche Konto aktiv; es darf NoctaRow nur lesen (Fehler 403). Vor dem Push mit `gh auth switch` auf das Konto wechseln, dem das Repo gehört, danach zurück. Dauerhafte Alternative: dem persönlichen Konto im Repo Schreibrecht geben.

## Kandidaten fürs eigene Image
| Paket | Rechner | Grund |
|---|---|---|
| `qemu-kvm`, `edk2-ovmf` | `vivobook-asuslaptop-x515ja-r565ja` | Windows-VM auf echten Datenträger, siehe `docs/runbooks/windows-vm.md` |

Ältere Kandidaten (nicht gelayert): `git show ed2802b:HANDOFF.md`.

## Entscheidungen
- `qemu-kvm` und `edk2-ovmf` bleiben auf dem VivoBook gelayert – die VM braucht ein rohes Blockgerät mit Root-Rechten (verworfen: GNOME Boxes als Flatpak; QEMU in Toolbx nicht ausprobiert).
- Lehrprojekte bringen ihre Container-Definition selbst mit (z. B. `Containerfile` im Kistenschieber); `config/distrobox/README.md` verweist nur darauf. `tauri-dev` hat keine eigene Projektdefinition, deshalb das Skript hier.
- `p8b75-v` wechselt auf Fedora 45 mit Noctalia 5 (Entscheidung des Nutzers vom 2026-12-21), weil 5.8.0 jetzt regulär in Fedora 45 liegt. Für Yoga und VivoBook gilt weiter der nächste Punkt, bis der Nutzer neu entscheidet.
- Noctalia bleibt bei v4 (`noctalia-legacy`), Entscheidung des Nutzers vom 2026-12-15 (verworfen: Umstieg auf Noctalia 5, dort nur Beta/Nightly). Folge: Die `noctarow`-Images bleiben auf ihrem Stand, bis es wieder eine Bezugsquelle für v4 gibt; das VivoBook bleibt auf 44.20260825.0.
- GitHub-Projekte werden als `github.com/<github-user>/<projekt>` genannt (Datenschutzregel: keine Benutzernamen).
- Befehle für den Nutzer in nushell-Syntax (keine `&&`, keine Heredocs). `sudo` und Neustarts führt der Nutzer in einem eigenen Terminal aus.
- Push nur auf ausdrücklichen Auftrag des Nutzers; Commits erst nach den Prüfungen aus AGENTS.md, Abschnitt 10.
- Ältere Entscheidungen und Grundsatzfragen: `git show ed2802b:HANDOFF.md` und `git show efe1b01:HANDOFF.md`.

## Sackgassen und Erkenntnisse
- Sway 1.12 mit DisplayLink: Nach Bildschirm-aus kommt der `evdi`-Ausgang erst beim zweiten `power on` zurück.
- Ab Fedora 45 lehnt `rpm -i` Pakete mit unbekanntem Signaturschlüssel ab; Schlüssel vorher mit `rpm --import` laden.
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
