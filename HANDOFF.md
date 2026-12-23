# Übergabe

| | |
|---|---|
| Stand | 2026-12-23 21:52 |
| Von Rechner | `lenovo-yoga-920-13ikb` |
| Branch | `main` @ `55bc1ee` (letzter Commit vor dieser Übergabe) |
| Uncommittet | nichts; NoctaRow: `main` @ `6c13c17`, gepusht |
| Chat-Protokoll | `2026-12-23 Yoga auf gemeinsames NoctaRow-Image.md`; zum VivoBook: `2026-12-23 VivoBook auf Fedora 45 Restarbeiten.md` |

## Ziel
Alle vier Rechner (Fedora Sway Atomic / Bluefin) im Logbuch erfassen und pflegen. Zu erfassen ist nur noch der KI-PC (NVIDIA). Das gemeinsame Image entsteht im Projekt NoctaRow (`~/Projekte/NoctaRow`) und wird über quay.io verteilt. Beide Notebooks (Yoga, VivoBook) folgen `quay.io/metarow/noctarow:stable`.

## Erledigt in dieser Session
- Yoga von `localhost/noctarow:45` auf `quay.io/metarow/noctarow:stable` umgestellt (fester Stand `45.20261223.1`). `localhost/noctarow:45` und Fedora 44 sind gepinnt.
- Vorgaben und Abweichungen auf dem Yoga mit `scripts/apply-host.sh --apply` eingespielt. Leiste, Dock und Starter per Screenshot geprüft; Pfeil, Deckel und Sperrbildschirm hat der Nutzer am Gerät bestätigt.
- Größeres Dock als Abweichung in `hosts/lenovo-yoga-920-13ikb/files/home/.config/noctalia/config.toml` eingetragen.
- Logbuch, Steckbrief, `config/desktop/lenovo-yoga-920-13ikb/`, beide READMEs und das Runbook nachgezogen (`7b55647`, `68c9750`).

## Nächster Schritt
Zuerst mit `scripts/machine-id.sh` feststellen, auf welchem Rechner die Session läuft.

**`p8b75-v`, Frist Ende Dezember 2026:**
1. Nach einem Ruhezustand `journalctl -b -u systemd-suspend.service` prüfen: Steht dort auch `Failed to freeze unit 'user.slice'`? Yoga und VivoBook zeigen den Fehler beide. Ein Umweg (Yoga-Logbuch, „Befund Ruhezustand“) gehört deshalb nach NoctaRow; ob er kommt, entscheidet der Nutzer.
2. Vor der Rückgabe die SSD des Nutzers ausbauen (gleiches Modell wie die andere, erkennbar am eingerichteten Benutzer).
3. Der Rechner bleibt beim lokalen DisplayLink-Image und ist von den Vorgaben ausgenommen (`no-defaults`). Für die neue Leiste und das Dock (dort nur auf `HDMI-A-1`) wären Basis- und DisplayLink-Image neu zu bauen; ob sich das noch lohnt, entscheidet der Nutzer.

Danach, je nach Rechner:
- **KI-PC (NVIDIA):** erfassen, Ablauf wie in `hosts/vivobook-asuslaptop-x515ja-r565ja/log.md`.
- **VivoBook:** Skalierung im Greeter, Ruhezustand nach 30 min im Akkubetrieb, IPv6 in einem anderen WLAN als dem Telefon-Hotspot, kanshi-Platzhalter `"Dell Inc. DELL P1911 *"` mit dem Dell-Monitor. kanshi startet dort doppelt (harmlos).
- **Yoga, Ausschalten:** Am 2026-12-23 um 21:33 wieder hängen geblieben (Fedora 45, WLAN an). Versuch: `wifi-off-at-shutdown.service` schaltet das WLAN beim Herunterfahren ab (liegt unter `hosts/lenovo-yoga-920-13ikb/files/`, seit 2026-12-23 aktiv, erster Lauf sauber ausgeschaltet). Über einige Wochen beobachten; hängt das Gerät trotzdem, `ath10k_pci` beim Herunterfahren entladen (Yoga-Logbuch, 2026-12-23).
- **Yoga:** Mitteilungen mit der kleineren Schrift, Ruhezustand nach 30 min im Akkubetrieb, externer Monitor, Flatpak-Timer ohne Netz, Desktop-Befund 4 erst im Büro. kanshi-Profil `beamer` erwartet `HDMI-A-1`, Beamer kommen aber als `DP-1`. Aufräumen: `sudo podman images`, Nextcloud-Ordner (112 GB).
- **Beide Notebooks:** Updates mit `sudo bootc upgrade` erproben (Runbook, Abschnitt 4), sobald ein neues Image freigegeben ist.
- **Yoga, `p8b75-v` und VivoBook:** Läuft Fedora 45 dauerhaft stabil, die Pins der alten Deployments lösen und SDDM aus dem Image nehmen.
- **NoctaRow:** `docs/06` nennt noch `:44` und `pgrep -a qs`; einzelne 44er-Verweise in `docs/10`, `13`, `19` bis `22`. Dem 45er-Image fehlen die NetworkManager-Module für L2TP, Libreswan, SSTP und VPNC: Bedarf klären.
- `scripts/create-tauri-dev.sh` auf einem frischen Rechner testen.

## Kandidaten fürs eigene Image
- `swaybg_command -`: in NoctaRow eingetragen (`6c13c17`), noch in keinem Image. Bis dahin kommt die Zeile aus `hosts/_default/files/`. Läuft überall ein Image mit der Zeile, `20-no-swaybg.conf` dort und auf den Rechnern löschen.

Keine Pakete.

## Entscheidungen
- Dock auf dem Yoga größer als die Vorgabe (31 statt 22) – Wunsch des Nutzers (verworfen: Wert in `settings.toml` löschen).
- Image nur in NoctaRow bauen, Konfiguration hier: Vorgabe in `hosts/_default/files/`, Abweichungen in `hosts/<id>/files/` – Einzelheiten in ADR 0001 bis 0003.
- Umstieg erst nach fehlerfreiem Build samt `bootc container lint` und Test im Container – eine CI gibt es noch nicht.
- Suspend-Fehler vorerst nicht umgehen – der Ruhezustand klappt trotzdem.
- GitHub-Projekte als `github.com/<github-user>/<projekt>` nennen. Befehle für den Nutzer in Nushell-Syntax, kurze Zeilen; `sudo` und Neustarts führt der Nutzer selbst aus. Commit und Push nur auf Auftrag.
- Ältere Stände: `git show 68c9750:HANDOFF.md`, `git show b2b9e8a:HANDOFF.md`, `git show 7a32869:HANDOFF.md`, `git show ed2802b:HANDOFF.md`.

## Sackgassen und Erkenntnisse
- `~/.local/state/noctalia/settings.toml` (Einstellungsfenster) hat Vorrang vor allen Dateien in `~/.config/noctalia/`. Weicht das Aussehen vom Soll ab, zuerst dort nachsehen. `noctalia config export full` zeigt die wirksamen Werte.
- `bootc switch` verdrängt nicht gepinnte alte Deployments. Vorher pinnen, was als Rückweg bleiben soll.
- Vor `scripts/apply-host.sh --apply` den Lauf ohne `--apply` ansehen. Das Skript löscht nichts.
- Lokales Image, gleiche Referenz, neuer Inhalt: `noctarow build --no-cache`, `noctarow to-root`, `sudo rpm-ostree upgrade`; `bootc switch` tut dann nichts.
- quay.io: Der Stand `45.20261223` (ohne `.1`) läuft am 2027-01-20 ab, nicht freigeben. In NoctaRow behoben (`2def120`).
- Scan auf quay.io (2026-12-23): Offen sind CVE-2026-112398 und CVE-2026-96639 in `python3-pillow` (nur von `hplip` gebraucht). Neu bauen, sobald Fedora aktualisiert.
- `greetd` liest `/etc/profile` und `~/.profile`, nicht `~/.bash_profile`.
- Fedora 45: Ein leeres `/etc/yum.repos.d/` ist normal, die Paketquellen liegen unter `/usr/share/dnf5/repos.d/`.
- `toolbox run` scheitert ohne TTY an Nushell; stattdessen `podman exec --user <user>` mit Bash.
- Push nach NoctaRow: Bei Fehler 403 `gh auth switch`, danach zurück.
- Ungeklärt: Ursache des Suspend-Fehlers; `user@961.service` und `systemd-remount-fs.service` schlagen auf Yoga, `p8b75-v` und VivoBook fehl, ohne spürbare Folgen; auf `p8b75-v` „Device or resource busy“ im Greeter-Journal.

## Relevante Dateien
- `AGENTS.md` – Regeln; `docs/decisions/` – ADR 0001 bis 0003; `docs/runbooks/noctarow-image.md` – Ablauf quay.io
- `scripts/apply-host.sh` – spielt Vorgabe und Abweichungen ein
- `hosts/p8b75-v/log.md`, `hosts/p8b75-v/README.md` – nächster Rechner; `hosts/lenovo-yoga-920-13ikb/log.md` – Befund Ruhezustand
- NoctaRow: `Containerfile`, `overlay/`, `scripts/noctarow.nu`

## Nicht in Git
- NoctaRow und Poststelle auf dem Zielrechner vorher pullen. Der zweite NoctaRow-Remote `origin` war vom Yoga nicht erreichbar und ist nicht aktualisiert.
- `localhost/noctarow:45` liegt nur lokal auf Yoga und VivoBook (gepinnt), auf `p8b75-v` zusätzlich das DisplayLink-Image.
- Yoga: Sicherungen `~/.local/share/keyrings.bak-2026-12-22` und `~/.local/state/atomic-logbook/backup/`, können später weg.
- VivoBook: Sicherung `~/.local/share/keyrings.bak-2026-12-23`, Zwischenschichten eines gescheiterten Builds, `docker.io/koalaman/shellcheck:stable`, `~/.local/share/winpe/start-winpe.orig`. Skill `/handoff` ist dort evtl. veraltet.
