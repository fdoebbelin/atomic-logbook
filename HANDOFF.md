# Übergabe

| | |
|---|---|
| Stand | 2026-12-22 18:50 |
| Von Rechner | `lenovo-yoga-920-13ikb` |
| Branch | `main` @ `a0dc1ff` (vor dem Commit dieser Übergabe) |
| Uncommittet | nein; NoctaRow ist auf GitHub ebenfalls aktuell (`main`), der Remote `origin` war nicht erreichbar |

## Ziel
Alle vier Rechner (Fedora Sway Atomic / Bluefin) im Logbuch erfassen und pflegen. Offen ist nur noch der KI-PC (NVIDIA). Das gemeinsame Image entsteht im Projekt NoctaRow (`~/Projekte/NoctaRow`).

## Erledigt auf dem Yoga (2026-12-22, abends)
- ADR 0001: Image entsteht in NoctaRow (Soll), dieses Repository hält das Ist fest. `AGENTS.md` und READMEs angepasst.
- Yoga läuft auf Fedora 45 mit Noctalia 5 und Noctalia-Greeter (`localhost/noctarow:45`), nach dem Neustart geprüft. Details in `hosts/lenovo-yoga-920-13ikb/log.md`.

## Erledigt davor auf `p8b75-v`
- `p8b75-v`: Nach dem Wechsel von SDDM auf den Noctalia-Greeter fehlten `~/.local/bin` und Homebrew im `PATH` („`zoxide` not found“). Behoben mit `~/.config/environment.d/10-path.conf`, vom Nutzer bestätigt (`8213b63`).
- NoctaRow `31b09d2`: `greetd` und Noctalia-Greeter fest im Basis-Image, `greeter.toml` als Vorgabe und je Rechner, `PATH` über `/usr/lib/environment.d/`. SDDM bleibt als Rückweg installiert. `:45`-Images (Basis und DisplayLink) neu gebaut, jetzt auch mit `oo7-daemon`.
- `p8b75-v` läuft auf dem neuen Image ohne gelayerte Pakete. Monitoranordnung, Anmeldung und `noctalia msg greeter-sync` sind in Ordnung, Testreste gelöscht. Logbuch und Steckbrief sind aktuell (`80d20eb`, `7a32869`).
- Acht Chatprotokolle nach `~/Projekte/00-Poststelle/eingang/` verschoben und gepusht (`d48dc31`), darunter das zu dieser Session.

## Nächster Schritt
Zuerst mit `scripts/machine-id.sh` feststellen, auf welchem Rechner die Session läuft.

**`p8b75-v`, Frist Ende Dezember 2026:** vor der Rückgabe die SSD des Nutzers ausbauen (gleiches Modell wie die andere, erkennbar am eingerichteten Benutzer).

Danach, je nach Rechner:
1. **Yoga:** Entsperren, Deckel und Toolbx sind bestätigt. Noch prüfen: automatischer Ruhezustand im Akkubetrieb, externer Monitor, Ausschalten. `systemd-suspend.service` meldet nach dem Aufwachen einen Fehler (`user.slice` nicht einfrierbar), der Ruhezustand klappt trotzdem: auf `p8b75-v` vergleichen, dann über den Umweg aus dem Logbuch entscheiden. `/var` ist aufgeräumt (35 GB frei); offen sind alte Images im Root-Speicher (`sudo podman images`) und der Nextcloud-Ordner (112 GB). Läuft alles stabil, den Pin von Fedora 44 lösen.
   **VivoBook:** entscheiden, ob es wechselt. Vorher `noctalia.toml` in `hosts/asus-x515ja/` (NoctaRow) anlegen, sonst sind Sperre und Bildschirm-aus ausgeschaltet.
2. **KI-PC (NVIDIA):** erfassen wie das VivoBook (Ablauf in `hosts/vivobook-asuslaptop-x515ja-r565ja/log.md`).
3. **Greeter:** Läuft er dauerhaft stabil, den Pin des Deployments mit gelayertem Greeter lösen und SDDM aus dem Image nehmen.
4. **Yoga:** WLAN-Test zum Shutdown-Hänger fortsetzen (3 Läufe, 0 Hänger unter Fedora 44; seitdem neuer Kernel), Flatpak-Timer ohne Netz prüfen, Desktop-Befund 4 erst im Büro. kanshi-Profil `beamer` erwartet `HDMI-A-1`, Beamer kommen aber als `DP-1`.

Kleinere Punkte:
- VivoBook: kanshi wird doppelt gestartet. `scripts/create-tauri-dev.sh` auf einem frischen Rechner testen.
- `p8b75-v`: Der Nutzer stellt die Oberfläche unter Noctalia 5 schrittweise wieder her.
- NoctaRow: `docs/06` nennt noch `:44` und `pgrep -a qs`; einzelne 44er-Verweise in `docs/10`, `13`, `19` bis `22`. Dem 45er Image fehlen die NetworkManager-Module für L2TP, Libreswan, SSTP und VPNC: Bedarf klären.

## Kandidaten fürs eigene Image
| Paket | Rechner | Grund |
|---|---|---|
| `qemu-kvm`, `edk2-ovmf` | `vivobook-asuslaptop-x515ja-r565ja` | Windows-VM auf echtem Datenträger, siehe `docs/runbooks/windows-vm.md` |

## Entscheidungen
- Greeter ins Basis-Image statt nur auf einen Rechner; Aussehen per `noctalia msg greeter-sync` (verworfen: festes Aussehen im Image).
- Greeter schaltet den Bildschirm nur auf den Laptops nach 5 Minuten aus – auf `p8b75-v` ist DisplayLink dabei ungetestet.
- `p8b75-v` läuft mit Noctalia 5. Das Yoga ebenfalls (seit 2026-12-22). Das VivoBook bleibt bis zu einer neuen Entscheidung bei v4 und Fedora 44; diese Images lassen sich nicht neu bauen, weil `noctalia-legacy` in Terra fehlt (letzter Repo-Stand `936b1e9`).
- `qemu-kvm` und `edk2-ovmf` bleiben auf dem VivoBook gelayert – die VM braucht ein rohes Blockgerät mit Root-Rechten.
- GitHub-Projekte als `github.com/<github-user>/<projekt>` nennen. Befehle für den Nutzer in Nushell-Syntax (keine Heredocs); `sudo` und Neustarts führt der Nutzer selbst aus. Commit und Push nur auf Auftrag.
- Ältere Entscheidungen und Notizen: `git show 7a32869:HANDOFF.md`, `git show ed2802b:HANDOFF.md`, `git show efe1b01:HANDOFF.md`.

## Sackgassen und Erkenntnisse
- `greetd` liest `/etc/profile` und `~/.profile`, nicht `~/.bash_profile`.
- Ein im Image-Build angelegter Benutzer gehört nach `/usr/lib/passwd`; in `/etc/passwd` kommt er bei lokal geänderter Datei womöglich nicht an.
- Gleiche Image-Referenz, neuer Inhalt: `rpm-ostree upgrade` nehmen, `bootc switch` tut dann nichts.
- Auf `p8b75-v` nicht `noctarow apply-host` ausführen: Die Tastaturdatei und die v4-Einstellungen weichen vom Repo ab.
- Push nach NoctaRow: mit `gh auth switch` auf das Konto des Repos wechseln (sonst Fehler 403), danach zurück.
- Ungeklärt: „Device or resource busy“ im Greeter-Journal; `user@961.service` und `systemd-remount-fs.service` schlagen fehl (schon vor dem neuen Image); Gruppe „Greeter“ fehlt in den Noctalia-Einstellungen.
- Sway 1.12 mit DisplayLink: Nach Bildschirm-aus kommt der Ausgang erst beim zweiten `power on` zurück (`displays-on.sh`).
- Noctalia-Menüs schwarz oder auf dem falschen Monitor: `swaymsg -t get_outputs` auf Überlappung prüfen, Noctalia neu starten.
- `toolbox run` scheitert ohne TTY an Nushell; stattdessen `podman exec --user <user>` mit Bash.

## Relevante Dateien
- `AGENTS.md` – Regeln; `hosts/p8b75-v/log.md` – Details zu dieser Session
- NoctaRow: `Containerfile`, `overlay/`, `hosts/<name>/greeter.toml`, `docs/05-hidpi-und-monitore.md` (Login-Screen)

## Nicht in Git
- Die `:45`-Images liegen nur im Podman-Speicher von `p8b75-v` und Yoga (Registry leer). Andere Rechner müssen selbst bauen.
- `p8b75-v`: Podman-Images ohne Namen und `:44`-Images belegen rund 6 GB je Image (`podman image prune`).
- VivoBook: Zwischenschichten eines gescheiterten Builds, `docker.io/koalaman/shellcheck:stable`, alte Fassung `~/.local/share/winpe/start-winpe.orig`.
- Skill `/handoff` liegt unter `~/.claude/skills/`; Quelle ist die Poststelle (`skills/LIESMICH.md`). Auf dem VivoBook ist er evtl. veraltet.
