# Übergabe

| | |
|---|---|
| Stand | 2026-12-23 |
| Von Rechner | `vivobook-asuslaptop-x515ja-r565ja` |
| Branch | `main` @ `37191a8` (vor den Commits dieser Übergabe) |
| Uncommittet | nichts; NoctaRow: `main` @ `7d8fb6c`, gepusht |
| Chat-Protokoll | zum Yoga: `2026-12-22 Yoga auf Fedora 45 mit NoctaRow.md` |

## Ziel
Alle vier Rechner (Fedora Sway Atomic / Bluefin) im Logbuch erfassen und pflegen. Zu erfassen ist nur noch der KI-PC (NVIDIA). Das gemeinsame Image entsteht im Projekt NoctaRow (`~/Projekte/NoctaRow`).

## Zuletzt erledigt
- Dock (2026-12-23): halb so hoch, sammelt alle Programme auf dem Laptop-Display, auf dem VivoBook aktiv und vom Nutzer so gewollt. In NoctaRow für alle Rechner vorbereitet; für `p8b75-v` fehlt noch der Hauptmonitor (`VGA-1`, `HDMI-A-1` oder `DVI-I-1`), bis dahin dort wie bisher.
- Leiste (2026-12-23): rechts nur Pfeil (Tray), Akku im Akkubetrieb und Eule. Auf dem VivoBook aktiv. In NoctaRow als gemeinsame Vorgabe `overlay/etc/xdg/noctalia/config.toml` angelegt, `hosts/<name>/noctalia.toml` auf Abweichungen gekürzt. Noch kein Image damit gebaut.
- VivoBook (2026-12-23): von Fedora 44 auf `localhost/noctarow:45` gewechselt, gelayerte Pakete entfernt, Fedora 44 gepinnt. Steckbrief, `config/desktop/` und `docs/runbooks/windows-vm.md` angepasst.
- Yoga: von Fedora 44 auf `localhost/noctarow:45` gewechselt (Noctalia 5.8.0, Noctalia-Greeter). Nach dem Neustart geprüft; Entsperren, Deckel und Toolbx hat der Nutzer bestätigt. Fedora 44 ist gepinnt.
- NoctaRow `hosts/yoga920/`: Full HD statt der falschen 4K-Annahme, neue `noctalia.toml`, Doku korrigiert (`7c6c42a`, `0b5ca73`, `9bc0aae`).
- ADR 0001 (`docs/decisions/`): NoctaRow ist das Soll, dieses Repository das Ist. `AGENTS.md` Abschnitt 9 und beide READMEs angepasst.
- Yoga: `/var` aufgeräumt, 35 GB frei (vorher 16 GB).

## Nächster Schritt
Zuerst mit `scripts/machine-id.sh` feststellen, auf welchem Rechner die Session läuft.

**`p8b75-v`, Frist Ende Dezember 2026:**
1. Nach einem Ruhezustand `journalctl -b -u systemd-suspend.service` prüfen: Steht dort auch `Failed to freeze unit 'user.slice'`? Yoga und VivoBook zeigen den Fehler beide. Ein Umweg (siehe Yoga-Logbuch, „Befund Ruhezustand“) gehört deshalb nach NoctaRow, nicht auf einzelne Rechner; ob er kommt, entscheidet der Nutzer.
2. Vor der Rückgabe die SSD des Nutzers ausbauen (gleiches Modell wie die andere, erkennbar am eingerichteten Benutzer).

**Gemeinsame Leiste und Dock ausrollen:** Am VivoBook bestätigt. Der Nutzer möchte vor dem Image-Build noch weitere Anpassungen machen (2026-12-23), also erst nachfragen. Danach je Rechner Image neu bauen (`noctarow build --no-cache`, `noctarow to-root`, `sudo rpm-ostree upgrade`, Neustart), erst danach die gekürzte `noctalia.toml` einspielen. Vorher `noctarow apply-host` nicht ausführen, sonst erscheint die Standardleiste. Auf `p8b75-v` kommt dabei der Pfeil neu neben die Eule.

Danach, je nach Rechner:
- **VivoBook:** Auf Fedora 45 gewechselt und geprüft (Logbuch 2026-12-23). Am Gerät noch zu testen: Skalierung im Greeter, Ruhezustand nach 30 min im Akkubetrieb, IPv6 in einem anderen WLAN als dem Telefon-Hotspot (WLAN über IPv4 klappt). Deckel und Ruhezustand klappen, aber mit demselben Suspend-Fehler wie auf dem Yoga. Mit externem Monitor ignoriert logind den Deckel absichtlich.
- **KI-PC (NVIDIA):** erfassen wie das VivoBook (Ablauf in `hosts/vivobook-asuslaptop-x515ja-r565ja/log.md`).
- **Yoga:** prüfen: Ruhezustand nach 30 min im Akkubetrieb, externer Monitor, Ausschalten (WLAN-Test: 3 Läufe, 0 Hänger, alle unter Fedora 44), Flatpak-Timer ohne Netz, Desktop-Befund 4 erst im Büro. kanshi-Profil `beamer` erwartet `HDMI-A-1`, Beamer kommen aber als `DP-1`. Aufräumen: `sudo podman images`, Nextcloud-Ordner (112 GB).
- **Yoga, `p8b75-v` und VivoBook:** Läuft Fedora 45 dauerhaft stabil, die Pins der alten Deployments lösen und SDDM aus dem Image nehmen.

Kleinere Punkte:
- VivoBook: kanshi wird doppelt gestartet (harmlos, eine Instanz bleibt). `scripts/create-tauri-dev.sh` auf einem frischen Rechner testen.
- NoctaRow: `docs/06` nennt noch `:44` und `pgrep -a qs`; einzelne 44er-Verweise in `docs/10`, `13`, `19` bis `22`. Dem 45er-Image fehlen die NetworkManager-Module für L2TP, Libreswan, SSTP und VPNC: Bedarf klären. Skript zum Vergleich von `hosts/<name>/` mit dem Rechner fehlt (ADR 0001).

## Kandidaten fürs eigene Image
Zurzeit keine. `qemu-kvm` und `edk2-ovmf` auf dem VivoBook waren laut Nutzer (2026-12-23) nur ein Test.

## Entscheidungen
- Image nur in NoctaRow bauen – Build und Doku sind dort vorhanden (verworfen: Umzug nach `image/` in dieses Repository). Einzelheiten in ADR 0001.
- Umstieg erst nach fehlerfreiem Build samt `bootc container lint` und Test im Container – eine CI gibt es noch nicht.
- Suspend-Fehler (Yoga, VivoBook) vorerst nicht umgehen – der Ruhezustand klappt trotzdem.
- Das VivoBook ist auf Fedora 45 mit Noctalia 5 gewechselt (Nutzer, 2026-12-23), ohne die gelayerten Pakete. 44er-Images lassen sich nicht neu bauen, weil `noctalia-legacy` in Terra fehlt.
- GitHub-Projekte als `github.com/<github-user>/<projekt>` nennen. Befehle für den Nutzer in Nushell-Syntax, kurze Zeilen; `sudo` und Neustarts führt der Nutzer selbst aus. Commit und Push nur auf Auftrag.
- Ältere Entscheidungen und Notizen: `git show b2b9e8a:HANDOFF.md`, `git show 7a32869:HANDOFF.md`, `git show ed2802b:HANDOFF.md`.

## Sackgassen und Erkenntnisse
- Vor `noctarow apply-host` beide Stände vergleichen. Auf `p8b75-v` nicht ausführen: Tastaturdatei und v4-Einstellungen weichen vom Repo ab.
- Gleiche Image-Referenz, neuer Inhalt: `noctarow build --no-cache`, `noctarow to-root`, `sudo rpm-ostree upgrade`; `bootc switch` tut dann nichts.
- `bootc switch` verdrängt nicht gepinnte alte Deployments. Vorher pinnen, was als Rückweg bleiben soll.
- Noctalia 5: `noctalia config export full` zeigt alle Einstellungen. Eine Sperre per Leerlauf blendet erst 2 s ab, im Test länger warten.
- `podman image prune` bringt wenig, weil sich die Images die meisten Schichten teilen.
- Fedora 45: Ein leeres `/etc/yum.repos.d/` ist normal, die mitgelieferten Paketquellen liegen unter `/usr/share/dnf5/repos.d/`.
- `greetd` liest `/etc/profile` und `~/.profile`, nicht `~/.bash_profile`.
- Push nach NoctaRow: vom Yoga ohne Kontowechsel möglich. Bei Fehler 403 `gh auth switch`, danach zurück.
- Ungeklärt: Ursache des Suspend-Fehlers; `user@961.service` und `systemd-remount-fs.service` schlagen auf Yoga, `p8b75-v` und VivoBook fehl, ohne spürbare Folgen; auf `p8b75-v` „Device or resource busy“ im Greeter-Journal.
- `toolbox run` scheitert ohne TTY an Nushell; stattdessen `podman exec --user <user>` mit Bash.

## Relevante Dateien
- `AGENTS.md` – Regeln; `docs/decisions/0001-image-im-projekt-noctarow.md` – Abgrenzung zu NoctaRow
- `hosts/lenovo-yoga-920-13ikb/log.md` – Vorbereitung, Wechsel, Befunde; `hosts/p8b75-v/log.md` – erster Umstieg
- NoctaRow: `Containerfile`, `overlay/`, `hosts/<name>/`, `scripts/noctarow.nu`

## Nicht in Git
- Die `:45`-Images liegen nur lokal auf `p8b75-v`, Yoga und VivoBook. Andere Rechner müssen selbst bauen.
- NoctaRow und Poststelle auf dem Zielrechner vorher pullen. Der zweite NoctaRow-Remote `origin` war vom Yoga nicht erreichbar und ist nicht aktualisiert.
- Yoga: Sicherung `~/.local/share/keyrings.bak-2026-12-22`, kann später weg.
- VivoBook: Sicherung `~/.local/share/keyrings.bak-2026-12-23` (kann später weg), Zwischenschichten eines gescheiterten Builds, `docker.io/koalaman/shellcheck:stable`, alte Fassung `~/.local/share/winpe/start-winpe.orig`. Skill `/handoff` ist dort evtl. veraltet.
