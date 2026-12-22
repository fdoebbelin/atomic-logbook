# Übergabe

| | |
|---|---|
| Stand | 2026-12-22 18:59 |
| Von Rechner | `lenovo-yoga-920-13ikb` |
| Branch | `main` @ `b2b9e8a` (vor dem Commit dieser Übergabe) |
| Uncommittet | nein; NoctaRow ist auf GitHub ebenfalls aktuell (`main` @ `9bc0aae`) |
| Chat-Protokoll | `2026-12-22 Yoga auf Fedora 45 mit NoctaRow.md` |

## Ziel
Alle vier Rechner (Fedora Sway Atomic / Bluefin) im Logbuch erfassen und pflegen. Zu erfassen ist nur noch der KI-PC (NVIDIA). Das gemeinsame Image entsteht im Projekt NoctaRow (`~/Projekte/NoctaRow`).

## Erledigt in dieser Session
- Yoga: von Fedora 44 auf `localhost/noctarow:45` gewechselt (Noctalia 5.8.0, Noctalia-Greeter). Nach dem Neustart geprüft; Entsperren, Deckel und Toolbx hat der Nutzer bestätigt. Fedora 44 ist gepinnt.
- NoctaRow `hosts/yoga920/`: Full HD statt der falschen 4K-Annahme, neue `noctalia.toml`, Doku korrigiert (`7c6c42a`, `0b5ca73`, `9bc0aae`).
- ADR 0001 (`docs/decisions/`): NoctaRow ist das Soll, dieses Repository das Ist. `AGENTS.md` Abschnitt 9 und beide READMEs angepasst.
- Yoga: `/var` aufgeräumt, 35 GB frei (vorher 16 GB).

## Nächster Schritt
Zuerst mit `scripts/machine-id.sh` feststellen, auf welchem Rechner die Session läuft.

**`p8b75-v`, Frist Ende Dezember 2026:**
1. Nach einem Ruhezustand `journalctl -b -u systemd-suspend.service` prüfen: Steht dort auch `Failed to freeze unit 'user.slice'`? Wenn ja, gehört der Umweg (siehe Yoga-Logbuch, „Befund Ruhezustand“) nach NoctaRow, sonst nur auf das Yoga.
2. Vor der Rückgabe die SSD des Nutzers ausbauen (gleiches Modell wie die andere, erkennbar am eingerichteten Benutzer).

Danach, je nach Rechner:
- **VivoBook:** entscheiden, ob es auf Fedora 45 wechselt. Vorher `hosts/asus-x515ja/` mit dem Rechner vergleichen und dort `noctalia.toml` anlegen (Vorlage: `hosts/yoga920/noctalia.toml`), sonst sind Sperre und Bildschirm-aus ausgeschaltet. Ablauf wie im Yoga-Logbuch vom 2026-12-22.
- **KI-PC (NVIDIA):** erfassen wie das VivoBook (Ablauf in `hosts/vivobook-asuslaptop-x515ja-r565ja/log.md`).
- **Yoga:** prüfen: Ruhezustand nach 30 min im Akkubetrieb, externer Monitor, Ausschalten (WLAN-Test: 3 Läufe, 0 Hänger, alle unter Fedora 44), Flatpak-Timer ohne Netz, Desktop-Befund 4 erst im Büro. kanshi-Profil `beamer` erwartet `HDMI-A-1`, Beamer kommen aber als `DP-1`. Aufräumen: `sudo podman images`, Nextcloud-Ordner (112 GB).
- **Yoga und `p8b75-v`:** Läuft Fedora 45 dauerhaft stabil, die Pins der alten Deployments lösen und SDDM aus dem Image nehmen.

Kleinere Punkte:
- VivoBook: kanshi wird doppelt gestartet. `scripts/create-tauri-dev.sh` auf einem frischen Rechner testen.
- NoctaRow: `docs/06` nennt noch `:44` und `pgrep -a qs`; einzelne 44er-Verweise in `docs/10`, `13`, `19` bis `22`. Dem 45er-Image fehlen die NetworkManager-Module für L2TP, Libreswan, SSTP und VPNC: Bedarf klären. Skript zum Vergleich von `hosts/<name>/` mit dem Rechner fehlt (ADR 0001).

## Kandidaten fürs eigene Image
| Paket | Rechner | Grund |
|---|---|---|
| `qemu-kvm`, `edk2-ovmf` | `vivobook-asuslaptop-x515ja-r565ja` | Windows-VM auf echtem Datenträger, siehe `docs/runbooks/windows-vm.md` |

## Entscheidungen
- Image nur in NoctaRow bauen – Build und Doku sind dort vorhanden (verworfen: Umzug nach `image/` in dieses Repository). Einzelheiten in ADR 0001.
- Umstieg erst nach fehlerfreiem Build samt `bootc container lint` und Test im Container – eine CI gibt es noch nicht.
- Suspend-Fehler auf dem Yoga vorerst nicht umgehen – der Ruhezustand klappt trotzdem.
- Das VivoBook bleibt bis zu einer neuen Entscheidung bei Noctalia 4 und Fedora 44. Diese Images lassen sich nicht neu bauen, weil `noctalia-legacy` in Terra fehlt (letzter Repo-Stand `936b1e9`). `qemu-kvm` und `edk2-ovmf` bleiben dort gelayert.
- GitHub-Projekte als `github.com/<github-user>/<projekt>` nennen. Befehle für den Nutzer in Nushell-Syntax, kurze Zeilen; `sudo` und Neustarts führt der Nutzer selbst aus. Commit und Push nur auf Auftrag.
- Ältere Entscheidungen und Notizen: `git show b2b9e8a:HANDOFF.md`, `git show 7a32869:HANDOFF.md`, `git show ed2802b:HANDOFF.md`.

## Sackgassen und Erkenntnisse
- Vor `noctarow apply-host` beide Stände vergleichen. Auf `p8b75-v` nicht ausführen: Tastaturdatei und v4-Einstellungen weichen vom Repo ab.
- Gleiche Image-Referenz, neuer Inhalt: `noctarow build --no-cache`, `noctarow to-root`, `sudo rpm-ostree upgrade`; `bootc switch` tut dann nichts.
- `bootc switch` verdrängt nicht gepinnte alte Deployments. Vorher pinnen, was als Rückweg bleiben soll.
- Noctalia 5: `noctalia config export full` zeigt alle Einstellungen. Eine Sperre per Leerlauf blendet erst 2 s ab, im Test länger warten.
- `podman image prune` bringt wenig, weil sich die Images die meisten Schichten teilen.
- `greetd` liest `/etc/profile` und `~/.profile`, nicht `~/.bash_profile`.
- Push nach NoctaRow: vom Yoga ohne Kontowechsel möglich. Bei Fehler 403 `gh auth switch`, danach zurück.
- Ungeklärt: Ursache des Suspend-Fehlers; `user@961.service` und `systemd-remount-fs.service` schlagen auf Yoga und `p8b75-v` fehl, ohne spürbare Folgen; auf `p8b75-v` „Device or resource busy“ im Greeter-Journal.
- `toolbox run` scheitert ohne TTY an Nushell; stattdessen `podman exec --user <user>` mit Bash.

## Relevante Dateien
- `AGENTS.md` – Regeln; `docs/decisions/0001-image-im-projekt-noctarow.md` – Abgrenzung zu NoctaRow
- `hosts/lenovo-yoga-920-13ikb/log.md` – Vorbereitung, Wechsel, Befunde; `hosts/p8b75-v/log.md` – erster Umstieg
- NoctaRow: `Containerfile`, `overlay/`, `hosts/<name>/`, `scripts/noctarow.nu`

## Nicht in Git
- Die `:45`-Images liegen nur lokal auf `p8b75-v` und Yoga. Andere Rechner müssen selbst bauen.
- NoctaRow und Poststelle auf dem Zielrechner vorher pullen. Der zweite NoctaRow-Remote `origin` war vom Yoga nicht erreichbar und ist nicht aktualisiert.
- Yoga: Sicherung `~/.local/share/keyrings.bak-2026-12-22`, kann später weg.
- VivoBook: Zwischenschichten eines gescheiterten Builds, `docker.io/koalaman/shellcheck:stable`, alte Fassung `~/.local/share/winpe/start-winpe.orig`. Skill `/handoff` ist dort evtl. veraltet.
