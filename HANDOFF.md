# Übergabe

| | |
|---|---|
| Stand | 2026-12-23 |
| Von Rechner | `lenovo-yoga-920-13ikb` |
| Branch | `main`, letzter Commit vor dieser Übergabe: `7b55647` |
| Uncommittet | nichts; NoctaRow: `main` @ `6c13c17`, gepusht |
| Chat-Protokoll | zum Yoga: `2026-12-22 Yoga auf Fedora 45 mit NoctaRow.md` |

## Ziel
Alle vier Rechner (Fedora Sway Atomic / Bluefin) im Logbuch erfassen und pflegen. Zu erfassen ist nur noch der KI-PC (NVIDIA). Das gemeinsame Image entsteht im Projekt NoctaRow (`~/Projekte/NoctaRow`) und wird über quay.io verteilt. Beide Notebooks folgen `:stable`.

## Zuletzt erledigt
- Yoga (2026-12-23): auf `quay.io/metarow/noctarow:stable` umgestellt, Vorgaben und Abweichungen mit `scripts/apply-host.sh --apply` eingespielt und geprüft. `localhost/noctarow:45` und Fedora 44 sind gepinnt.
- Vorgaben für alle Rechner (2026-12-23, [ADR 0003](docs/decisions/0003-vorgaben-fuer-alle-rechner-im-logbuch.md)): gemeinsame Konfiguration in `hosts/_default/files/`, unter `hosts/<id>/files/` nur Abweichungen. `scripts/apply-host.sh` spielt beides ein. Auf dem VivoBook eingespielt, wirksame Noctalia-Konfiguration unverändert. Auf dem Yoga ebenfalls eingespielt. `p8b75-v` ist ausgenommen (`no-defaults`).
- Starter (2026-12-23): links unter der Rakete, Tabs, größere Symbole, Schrift in allen Noctalia-Fenstern auf 0.8 (Leiste ausgeglichen). Steht in der Vorgabe, auf dem Yoga ebenfalls aktiv. Programmnamen im Raster lassen sich in Noctalia 5.8.0 nicht ausblenden. Sperrbildschirm mit der kleineren Schrift ist auf dem Yoga in Ordnung, noch anzusehen sind die Mitteilungen.
- Neue Aufteilung (2026-12-23, [ADR 0002](docs/decisions/0002-image-ueber-quay-anpassungen-im-logbuch.md)): NoctaRow enthält nur noch das gemeinsame Image, Anpassungen je Rechner liegen hier in `hosts/<id>/files/` (Umzug aus NoctaRow `hosts/`), eingespielt mit `scripts/apply-host.sh`. In NoctaRow neu: `noctarow release` und `noctarow promote`, `apply-host` entfernt.
- Dock (2026-12-23): halb so hoch, sammelt alle Programme auf dem Laptop-Display, auf dem VivoBook aktiv und vom Nutzer so gewollt. In NoctaRow für alle Rechner vorbereitet; auf `p8b75-v` erscheint es nur auf `HDMI-A-1` (Entscheidung des Nutzers, am Gerät noch zu prüfen).
- Leiste (2026-12-23): rechts nur Pfeil (Tray), Akku im Akkubetrieb und Eule. Auf dem VivoBook aktiv. In NoctaRow als gemeinsame Vorgabe `overlay/etc/xdg/noctalia/config.toml` angelegt, die Dateien je Rechner auf Abweichungen gekürzt. Noch kein Image damit gebaut.
- VivoBook (2026-12-23): von Fedora 44 auf `localhost/noctarow:45` gewechselt, gelayerte Pakete entfernt, Fedora 44 gepinnt. Steckbrief, `config/desktop/` und `docs/runbooks/windows-vm.md` angepasst.
- Yoga: von Fedora 44 auf `localhost/noctarow:45` gewechselt (Noctalia 5.8.0, Noctalia-Greeter). Nach dem Neustart geprüft; Entsperren, Deckel und Toolbx hat der Nutzer bestätigt. Fedora 44 ist gepinnt.
- NoctaRow `hosts/yoga920/`: Full HD statt der falschen 4K-Annahme, neue `noctalia.toml`, Doku korrigiert (`7c6c42a`, `0b5ca73`, `9bc0aae`).
- Yoga: `/var` aufgeräumt, 35 GB frei (vorher 16 GB).

## Nächster Schritt
Zuerst mit `scripts/machine-id.sh` feststellen, auf welchem Rechner die Session läuft.

**`p8b75-v`, Frist Ende Dezember 2026:**
1. Nach einem Ruhezustand `journalctl -b -u systemd-suspend.service` prüfen: Steht dort auch `Failed to freeze unit 'user.slice'`? Yoga und VivoBook zeigen den Fehler beide. Ein Umweg (siehe Yoga-Logbuch, „Befund Ruhezustand“) gehört deshalb nach NoctaRow, nicht auf einzelne Rechner; ob er kommt, entscheidet der Nutzer.
2. Vor der Rückgabe die SSD des Nutzers ausbauen (gleiches Modell wie die andere, erkennbar am eingerichteten Benutzer).

**Gemeinsames Image über quay.io (ADR 0002), Ablauf in `docs/runbooks/noctarow-image.md`:**
1. Erledigt (2026-12-23, VivoBook): Image gebaut, im Container geprüft und als `:45.20261223.1` und `:45` hochgeladen (Image-ID `910782254d0c`, Overlay-Stand NoctaRow `5c93aad`). Abruf ohne Anmeldung klappt, kein Ablaufdatum.
2. Der erste Upload `:45.20261223` erbte vom Fedora-Basis-Image `quay.expires-after=4w` und verschwindet am 2027-01-20 von selbst. Nicht freigeben. In NoctaRow behoben (`2def120`).
3. Erledigt: `:stable` zeigt auf `45.20261223.1` (Digest geprüft).
4. Erledigt (2026-12-23): VivoBook umgestellt, Dateien mit `scripts/apply-host.sh --apply` eingespielt. Leiste mit Pfeil, Dock, WLAN und Deckel sind geprüft. Yoga ebenso umgestellt.
5. kanshi-Platzhalter `"Dell Inc. DELL P1911 *"` am VivoBook mit dem Dell-Monitor prüfen.

`p8b75-v` bleibt beim lokalen DisplayLink-Image. Für Leiste und Dock dort Basis- und DisplayLink-Image neu bauen; ob sich das vor der Rückgabe lohnt, entscheidet der Nutzer.

Danach, je nach Rechner:
- **VivoBook:** Auf Fedora 45 gewechselt und geprüft (Logbuch 2026-12-23). Am Gerät noch zu testen: Skalierung im Greeter, Ruhezustand nach 30 min im Akkubetrieb, IPv6 in einem anderen WLAN als dem Telefon-Hotspot (WLAN über IPv4 klappt). Deckel und Ruhezustand klappen, aber mit demselben Suspend-Fehler wie auf dem Yoga. Mit externem Monitor ignoriert logind den Deckel absichtlich.
- **KI-PC (NVIDIA):** erfassen wie das VivoBook (Ablauf in `hosts/vivobook-asuslaptop-x515ja-r565ja/log.md`).
- **Yoga:** Das Dock bleibt größer als die Vorgabe (31 statt 22, Entscheidung des Nutzers, steht als Abweichung in `files/`). Pfeil, Deckel und Sperrbildschirm sind mit dem neuen Image geprüft. Noch prüfen: Ruhezustand nach 30 min im Akkubetrieb, externer Monitor, Ausschalten (WLAN-Test: 3 Läufe, 0 Hänger, alle unter Fedora 44), Flatpak-Timer ohne Netz, Desktop-Befund 4 erst im Büro. kanshi-Profil `beamer` erwartet `HDMI-A-1`, Beamer kommen aber als `DP-1`. Aufräumen: `sudo podman images`, Nextcloud-Ordner (112 GB).
- **Yoga, `p8b75-v` und VivoBook:** Läuft Fedora 45 dauerhaft stabil, die Pins der alten Deployments lösen und SDDM aus dem Image nehmen.

Kleinere Punkte:
- VivoBook: kanshi wird doppelt gestartet (harmlos, eine Instanz bleibt). `scripts/create-tauri-dev.sh` auf einem frischen Rechner testen.
- NoctaRow: `docs/06` nennt noch `:44` und `pgrep -a qs`; einzelne 44er-Verweise in `docs/10`, `13`, `19` bis `22`. Dem 45er-Image fehlen die NetworkManager-Module für L2TP, Libreswan, SSTP und VPNC: Bedarf klären.

## Kandidaten fürs eigene Image
- `swaybg_command -`: In NoctaRow eingetragen (`6c13c17`, noch in keinem Image). Sonst verdeckt `swaybg` nach `swaymsg reload` das Hintergrundbild von Noctalia. Bis dahin kommt die Zeile aus `hosts/_default/files/`. Läuft auf allen Rechnern ein Image mit der Zeile, `20-no-swaybg.conf` dort und auf den Rechnern löschen.

Keine Pakete. `qemu-kvm` und `edk2-ovmf` auf dem VivoBook waren laut Nutzer (2026-12-23) nur ein Test.

## Entscheidungen
- Image nur in NoctaRow bauen – Build und Doku sind dort vorhanden (verworfen: Umzug nach `image/` in dieses Repository). Einzelheiten in ADR 0001 und 0002.
- Umstieg erst nach fehlerfreiem Build samt `bootc container lint` und Test im Container – eine CI gibt es noch nicht.
- Suspend-Fehler (Yoga, VivoBook) vorerst nicht umgehen – der Ruhezustand klappt trotzdem.
- Das VivoBook ist auf Fedora 45 mit Noctalia 5 gewechselt (Nutzer, 2026-12-23), ohne die gelayerten Pakete. 44er-Images lassen sich nicht neu bauen, weil `noctalia-legacy` in Terra fehlt.
- GitHub-Projekte als `github.com/<github-user>/<projekt>` nennen. Befehle für den Nutzer in Nushell-Syntax, kurze Zeilen; `sudo` und Neustarts führt der Nutzer selbst aus. Commit und Push nur auf Auftrag.
- Ältere Entscheidungen und Notizen: `git show b2b9e8a:HANDOFF.md`, `git show 7a32869:HANDOFF.md`, `git show ed2802b:HANDOFF.md`.

## Sackgassen und Erkenntnisse
- Scan auf quay.io (2026-12-23): 12 kritische Meldungen, alle in Paketen des Fedora-Basis-Images. Offen sind laut Abgleich mit den Fedora-Paketänderungen CVE-2026-112398 und CVE-2026-96639 in `python3-pillow` (nur von `hplip` gebraucht, noch kein Update in Fedora 45). Neu bauen, sobald Fedora aktualisiert. Podman ist ein Fehlalarm, certifi nutzt die Zertifikatsliste des Systems.
- Vor `scripts/apply-host.sh --apply` den Lauf ohne `--apply` ansehen. Für `p8b75-v` ist die Tastaturdatei des Rechners übernommen (die in NoctaRow wich ab); geprüft ist das nur gegen die Momentaufnahme.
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
- `AGENTS.md` – Regeln; `docs/decisions/0002-image-ueber-quay-anpassungen-im-logbuch.md` – Abgrenzung zu NoctaRow; `docs/runbooks/noctarow-image.md` – Ablauf quay.io
- `hosts/lenovo-yoga-920-13ikb/log.md` – Vorbereitung, Wechsel, Befunde; `hosts/p8b75-v/log.md` – erster Umstieg
- NoctaRow: `Containerfile`, `overlay/`, `scripts/noctarow.nu`

## Nicht in Git
- Die `:45`-Images liegen nur lokal auf `p8b75-v`, Yoga und VivoBook. Auf quay.io liegt `:45.20261223.1`, freigegeben als `:stable`.
- NoctaRow und Poststelle auf dem Zielrechner vorher pullen. Der zweite NoctaRow-Remote `origin` war vom Yoga nicht erreichbar und ist nicht aktualisiert.
- Yoga: Sicherung `~/.local/share/keyrings.bak-2026-12-22`, kann später weg.
- VivoBook: Sicherung `~/.local/share/keyrings.bak-2026-12-23` (kann später weg), Zwischenschichten eines gescheiterten Builds, `docker.io/koalaman/shellcheck:stable`, alte Fassung `~/.local/share/winpe/start-winpe.orig`. Skill `/handoff` ist dort evtl. veraltet.
