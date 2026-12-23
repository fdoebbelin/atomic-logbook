# Logbuch: vivobook-asuslaptop-x515ja-r565ja

Neueste Einträge oben. Format siehe [AGENTS.md, Abschnitt 7](../../AGENTS.md#7-logbuch-format).

### 2026-12-23 – Konfiguration in Vorgabe und Abweichung getrennt

- **Anlass:** Idee des Nutzers, siehe [ADR 0003](../../docs/decisions/0003-vorgaben-fuer-alle-rechner-im-logbuch.md).
- **Änderung:** vom Agenten ausgeführt mit `scripts/apply-host.sh --apply`, danach `noctalia msg config-reload`: `~/.config/noctalia/10-default.toml` neu (Vorgabe für alle), `config.toml` auf Dock-Monitor, Ruhezustand im Akkubetrieb und angeheftete Programme gekürzt. `20-no-swaybg.conf` kommt jetzt aus der Vorgabe, auf dem Rechner unverändert.
- **Ergebnis:** `noctalia config validate` ohne Fehler, `noctalia config export full` vorher und nachher gleich.
- **Rückweg:** `rm ~/.config/noctalia/10-default.toml; cp ~/.local/state/atomic-logbook/backup/20261223-143401/home/.config/noctalia/config.toml ~/.config/noctalia/config.toml; noctalia msg config-reload`
- **Image-Stand:** `quay.io/metarow/noctarow:stable`, Version 45.20261223.0

### 2026-12-23 – Starter links unter der Rakete, weniger Knöpfe

- **Anlass:** Wunsch des Nutzers: Starter links unter der Rakete, mit den Tabs für angeheftete und zuletzt benutzte Programme und Kategorien, sonst nur App-Icons.
- **Änderung:** vom Agenten ausgeführt, in `~/.config/noctalia/config.toml` (Soll unter `files/home/`, eingespielt mit `scripts/apply-host.sh --apply`), danach `noctalia msg config-reload`:
  - `[shell.panel]`: `launcher_placement = "floating"`, `launcher_position = "top_left"` (vorher Mitte)
  - `[shell.launcher]`: `layout = "full"`, `default_view = "pinned"` (vorher `recent`), `show_app_origin_indicator`, `show_settings_button` und `show_session_button` auf `false`
  - Größe, ebenfalls Wunsch des Nutzers: `compact = false` (größere Symbole), `width = 560` (vorher 760; 520 und 420 sahen gleich breit aus, das Fenster hat also eine Mindestbreite)
  - Schrift: `[accessibility] font_scale = 0.8`. Das gilt für alle Noctalia-Fenster, nur für den Starter gibt es keine Einstellung. Die Leiste gleicht `[bar.default] font_scale = 1.25` wieder aus.
- **Ergebnis:** `noctalia config validate` ohne Fehler. Screenshot: Starter links oben unter der Rakete, Tabs Pinned, Recent, All, Categories, Providers.
- **Verworfen:** `layout = "simple"` entfernt die Tabs ganz, vom Nutzer nicht gewollt.
- **Nicht möglich:** Programmnamen im Raster ausblenden. Noctalia 5.8.0 hat dafür keine Einstellung, die Doku beschreibt das Raster als „icon grid with names underneath“. Auch einzelne Tabs lassen sich laut Doku nicht abwählen.
- **Rückweg:** `cp ~/.local/state/atomic-logbook/backup/20261223-142222/home/.config/noctalia/config.toml ~/.config/noctalia/config.toml; noctalia msg config-reload`
- **Image-Stand:** `quay.io/metarow/noctarow:stable`, Version 45.20261223.0

### 2026-12-23 – Hintergrundbild nach `swaymsg reload` verdeckt

- **Anlass:** Nach dem Einspielen der Dateien war das Hintergrundbild von Noctalia (Eule) weg, gemeldet vom Nutzer.
- **Ursache:** `/etc/sway/config` setzt mit `output * bg …` einen eigenen Hintergrund. `swaymsg reload` startet dafür `swaybg` neu, das dann über dem Bild von Noctalia liegt. Beim Anmelden startet Noctalia nach `swaybg`, deshalb fiel es bisher nicht auf.
- **Änderung:** vom Agenten ausgeführt: neue Datei `~/.config/sway/config.d/20-no-swaybg.conf` mit `swaybg_command -` (Soll unter `files/home/`), eingespielt mit `scripts/apply-host.sh --apply`, danach `swaymsg reload`.
- **Ergebnis:** Nach zweimaligem `swaymsg reload` läuft kein `swaybg`, die Eule ist im Screenshot zu sehen.
- **Offen:** Betrifft vermutlich alle Rechner mit dem NoctaRow-Image, deshalb in NoctaRow für das nächste Image eingetragen (`6c13c17`). Läuft das, die Datei hier wieder entfernen.
- **Rückweg:** `rm ~/.config/sway/config.d/20-no-swaybg.conf; swaymsg reload`
- **Image-Stand:** `quay.io/metarow/noctarow:stable`, Version 45.20261223.0

### 2026-12-23 – Dateien aus `hosts/<id>/files/` eingespielt

- **Anlass:** letzter Schritt der Umstellung auf das gemeinsame Image, siehe Eintrag darunter.
- **Änderung:** nach Zustimmung des Nutzers vom Agenten ausgeführt: `scripts/apply-host.sh --apply`, danach `swaymsg reload`, `kanshictl reload`, `noctalia msg config-reload`. Ersetzt wurden `~/.config/kanshi/config` (Platzhalter statt Seriennummer) und `~/.config/noctalia/config.toml` (nur noch Abweichungen, Leiste und Dock kommen aus dem Image).
- **Ergebnis:** Ein zweiter Lauf von `scripts/apply-host.sh` zeigt keine Unterschiede. `noctalia config validate` ohne Fehler, `noctalia config export full` vorher und nachher gleich. kanshi wendet `mobil` an. Screenshot im Akkubetrieb: Leiste mit Pfeil, Akku und Eule, Dock auf `eDP-1`. WLAN verbunden, GitHub erreichbar.
- **Am Gerät geprüft:** Pfeil und Deckel klappen (vom Nutzer bestätigt). Laut Journal schläft das Gerät mit S3 ein und wacht beim Aufklappen auf; `systemd-suspend.service` meldet dabei weiter den bekannten Fehler `Failed to freeze unit 'user.slice'`.
- **Offen:** Platzhalter `"Dell Inc. DELL P1911 *"` mit dem Dell-Monitor, _unbestätigt_.
- **Rückweg:** Dateien aus `~/.local/state/atomic-logbook/backup/20261223-141507/home/` nach `~/` zurückkopieren, danach neu laden wie oben.
- **Image-Stand:** `quay.io/metarow/noctarow:stable`, Version 45.20261223.0

### 2026-12-23 – Umstellung auf das gemeinsame Image von quay.io

- **Anlass:** Auftrag des Nutzers, siehe [ADR 0002](../../docs/decisions/0002-image-ueber-quay-anpassungen-im-logbuch.md).
- **Änderung:** Wechsel von `localhost/noctarow:45` auf `quay.io/metarow/noctarow:stable` (fester Stand `45.20261223.1`, Digest `sha256:ef957a337e9d…`, Overlay-Stand NoctaRow `5c93aad`). Gleiche Fedora-Version 45.20261223.0, neu im Image sind die gemeinsame Leiste und das Dock. Vom Nutzer ausgeführt:
  ```nu
  sudo ostree admin pin 0
  sudo bootc switch quay.io/metarow/noctarow:stable
  systemctl reboot
  ```
  Noch nicht ausgeführt: `scripts/apply-host.sh --apply` für kanshi (Platzhalter statt Seriennummer) und die gekürzte Noctalia-Datei.
- **Vorher geprüft:** laufendes Deployment ist Index 0, keine gelayerten Pakete, Fedora 44 bereits gepinnt, 1,3 GB frei in `/boot`. Image im Container geprüft, `:stable` ohne Anmeldung abrufbar und ohne Ablaufdatum.
- **Ergebnis:** Nach dem Neustart (13:37 Uhr) läuft laut `rpm-ostree status` `quay.io/metarow/noctarow:stable` mit dem erwarteten Digest. `localhost/noctarow:45` und Fedora 44 sind gepinnt. Sway, kanshi und Noctalia laufen, fehlgeschlagen sind nur die bekannten Dienste `systemd-remount-fs.service` und `user@961.service`. `scripts/apply-host.sh` ohne `--apply` zeigt nur die zwei erwarteten Unterschiede (kanshi, Noctalia).
- **Offen:** nichts, Dateien eingespielt und geprüft, siehe Eintrag darüber.
- **Rückweg:** im GRUB-Menü das gepinnte Deployment `localhost/noctarow:45` wählen oder `sudo bootc rollback` und neu starten. Dateien aus `~/.local/state/atomic-logbook/backup/<zeitpunkt>/` zurückkopieren.
- **Image-Stand:** `quay.io/metarow/noctarow:stable`, Version 45.20261223.0 (vorher `localhost/noctarow:45`, gleiche Version)

### 2026-12-23 – Dock halb so hoch, Symbole enger

- **Anlass:** Wunsch des Nutzers.
- **Änderung:** vom Agenten ausgeführt, in `~/.config/noctalia/config.toml` (Sicherung `config.toml.bak-2026-12-23-dock-size`), Abschnitt `[dock]`: `icon_size = 22` (vorher 40), `cross_axis_padding = 0` (8), `main_axis_padding = 8` (16), `item_spacing = 0` (6). Auch in der gemeinsamen Vorgabe in NoctaRow.
- **Ergebnis:** Reservierte Höhe laut Sway 33 px statt rund 68 px (vorher aus dem Screenshot gemessen). Noctalia rechnet um jedes Symbol etwa 12 px dazu; negative Werte für `item_spacing` setzt es auf 0. Noch enger geht es nur mit kleineren Symbolen.
- **Rückweg:** `cp ~/.config/noctalia/config.toml.bak-2026-12-23-dock-size ~/.config/noctalia/config.toml; noctalia msg config-reload`
- **Image-Stand:** `localhost/noctarow:45`, Version 45.20261223.0

### 2026-12-23 – Dock sammelt alle Programme auf dem Laptop-Display

- **Anlass:** Unter Noctalia 5 zeigte das Dock nur die Programme des sichtbaren Workspace, unter v4 die des ganzen Monitors.
- **Ursache:** `active_monitor_only = true` blendet unter Sway auch Fenster auf verdeckten Workspaces aus (am Rechner getestet). Vermutlich meldet Sway sie als „auf keinem Monitor“, _unbestätigt_. Eine Dock-Einstellung für Workspaces gibt es nicht.
- **Änderung:** vom Agenten ausgeführt, in `~/.config/noctalia/config.toml` (Sicherung `config.toml.bak-2026-12-23-dock`): `[dock]` mit `enabled = false` und `active_monitor_only = false`, dazu `[dock.monitor.eDP-1]` mit `enabled = true`. Danach `noctalia msg config-reload`. In NoctaRow stehen die Dock-Einstellungen in der gemeinsamen Vorgabe, die Monitorwahl in `hosts/<name>/noctalia.toml`.
- **Ergebnis:** Mit HDMI-Monitor per Screenshot geprüft: Das Dock erscheint nur auf `eDP-1` und zeigt die Programme beider Monitore und aller Workspaces. Entscheidung des Nutzers: bleibt so. _Unbestätigt:_ Verhalten, wenn `eDP-1` ausgeschaltet ist (dann vermutlich kein Dock).
- **Alternative, getestet und nicht gewählt:** Leisten-Widget `taskbar` mit `group_by_workspace = true` zeigt je Monitor nur dessen Programme, über alle Workspaces.
- **Rückweg:** `cp ~/.config/noctalia/config.toml.bak-2026-12-23-dock ~/.config/noctalia/config.toml; noctalia msg config-reload`
- **Image-Stand:** `localhost/noctarow:45`, Version 45.20261223.0

### 2026-12-23 – Leiste rechts: nur Pfeil, Akku und Eule

- **Anlass:** Wunsch des Nutzers: Neben der Eule soll nur das Akkusymbol stehen, und das nur im Akkubetrieb. Alles andere soll hinter einen Pfeil.
- **Änderung:** vom Agenten ausgeführt, in `~/.config/noctalia/config.toml` (Sicherung `config.toml.bak-2026-12-23`): `end = ["tray", "battery", "control-center"]`, `[widget.tray]` mit `drawer = true`, `[widget.battery]` mit `show_label = false` und `hide_when_plugged = true`. Danach `noctalia msg config-reload`. Gleiche Datei nach `config/desktop/` und NoctaRow `hosts/asus-x515ja/noctalia.toml` kopiert.
- **Befund:** Die Schublade hinter dem Pfeil nimmt laut Doku nur Tray-Symbole auf (hier NetworkManager und Blueman). Lautstärke, Helligkeit und Mitteilungen stehen deshalb nicht mehr in der Leiste, sondern nur im Kontrollzentrum (Eule).
- **Ergebnis:** `noctalia config validate` ohne Fehler. Screenshot im Akkubetrieb: Pfeil, Akku ohne Prozentzahl, Eule. Vom Nutzer am Gerät bestätigt: Das Akkusymbol verschwindet am Netzteil, die Schublade öffnet sich beim Klick auf den Pfeil (`noctalia msg panel-open tray-drawer` zeigte dagegen nichts an).
- **Nachtrag, gemeinsame Vorgabe:** Auf Wunsch des Nutzers liegt die Leiste in NoctaRow jetzt für alle Rechner unter `overlay/etc/xdg/noctalia/config.toml` (Commit `1e9d9ba`, noch in keinem Image). `hosts/<name>/noctalia.toml` enthält nur noch Abweichungen. Mit `noctalia config export full` verglichen: Für das VivoBook ergibt sich dieselbe Konfiguration wie jetzt. `~/.config/noctalia/config.toml` auf dem Rechner bleibt bis zum neuen Image vollständig, sonst erscheint die Standardleiste.
- **Rückweg:** `cp ~/.config/noctalia/config.toml.bak-2026-12-23 ~/.config/noctalia/config.toml; noctalia msg config-reload`
- **Image-Stand:** `localhost/noctarow:45`, Version 45.20261223.0

### 2026-12-23 – Wechsel auf Fedora 45 mit Noctalia 5 und Noctalia-Greeter

- **Anlass:** Auftrag des Nutzers, Vorbereitung siehe Eintrag darunter.
- **Änderung:** vom Nutzer ausgeführt (laut Journal), Image aus NoctaRow `9bc0aae`: Fedora 44 gepinnt, `greeter.toml` nach `/etc/noctalia-greeter/` kopiert, Image in den Root-Speicher geladen, dann in einem Schritt gewechselt und die gelayerten Pakete entfernt, Neustart:
  ```bash
  sudo rpm-ostree rebase ostree-unverified-image:containers-storage:localhost/noctarow:45 --uninstall qemu-kvm --uninstall edk2-ovmf
  ```
  Danach `config/desktop/` mit `scripts/collect-desktop-config.sh` neu gesammelt (vom Agenten).
- **Ergebnis:** rund 80 Minuten nach dem Start geprüft:
  - Kernel 7.3.10, Sway 1.12, Noctalia 5.8.0; `greetd` ist aktiv, SDDM ausgeschaltet, keine gelayerten Pakete.
  - Anmeldung am Greeter klappt. `oo7-daemon` hat den Schlüsselbund übernommen, er ist entsperrt; `gh` ist angemeldet.
  - Dell-Monitor (1440×900) und `eDP-1` (Skalierung 1.3) sind beide aktiv, Tastatur `de nodeadkeys`. Es läuft genau eine kanshi-Instanz.
  - WLAN: Treiber und Firmware geladen, Netze werden gefunden. Verbunden war der Rechner per Kabel.
  - Die drei Toolbx-Container starten und führen Befehle aus. Nushell, Helix, Starship, zoxide, Yazi und Claude Code starten, alle 14 Flatpaks sind da.
  - Noctalia-, Greeter- und Sway-Dateien stimmen mit NoctaRow `hosts/asus-x515ja/` überein.
- **Paketquellen:** `/etc/yum.repos.d/` ist leer, auch `terra.repo` ist weg. Das ist kein Fehler: Fedora 45 legt die Quellen unter `/usr/share/dnf5/repos.d/` ab. Copr `phracek/PyCharm` ist dort nicht mehr dabei.
- **Fehlgeschlagene Dienste:** `systemd-remount-fs.service` und `user@961.service`, wie auf dem Yoga und `p8b75-v`, ohne erkennbare Folgen.
- **Nachtrag 2026-12-23:** Sperren und Entsperren klappt (laut Journal).
- **Befund Deckel:** Mit angeschlossenem Dell-Monitor löst das Zuklappen keinen Ruhezustand aus. logind erkennt den Deckel (`Lid closed`), meldet wegen des externen Monitors aber `Docked = true`, und dann gilt der Standard `HandleLidSwitchDocked=ignore`. Das ist so vorgesehen, kein Fehler. Ohne externen Monitor gilt `HandleLidSwitch=suspend`. Entscheidung des Nutzers: bleibt beim Standard.
- **Befund Ruhezustand:** Ohne externen Monitor klappt es: Beim Zuklappen greift die Sperre, das Gerät schläft ein (`deep`, S3), wacht beim Aufklappen auf und lässt sich entsperren; kanshi wechselt beim Abziehen auf `mobil`. `systemd-suspend.service` meldet danach trotzdem denselben Fehler wie auf dem Yoga: `Failed to freeze unit 'user.slice': No such file or directory`, beim Aufwachen mit `thaw`. Er tritt also auf zwei verschiedenen Geräten mit Fedora 45 (systemd 262.2) auf, bei `s2idle` wie bei S3, und liegt damit vermutlich nicht an der Hardware. Ursache weiter _unbestätigt_.
- **WLAN:** Verbindung ohne Netzwerkkabel klappt (2,4 GHz, Hotspot eines Telefons): Anmeldung und Adresse in unter 5 s, keine Fehler des Treibers `rtw88_8821ce`, HTTPS und GitHub über IPv4 erreichbar. Über IPv6 kam in diesem Netz keine Verbindung zustande („Keine Route“), obwohl eine Adresse zugeteilt war. Vermutlich liegt das am Hotspot, _unbestätigt_.
- **Unbestätigt:** Skalierung 1.3 im Greeter, automatischer Ruhezustand nach 30 min im Akkubetrieb, IPv6 in einem anderen WLAN.
- **Rückweg:** im GRUB-Menü das gepinnte Deployment 44.20260825.0 wählen (enthält die gelayerten Pakete noch) oder `rpm-ostree rollback` und neu starten.
- **Image-Stand:** `localhost/noctarow:45`, Version 45.20261223.0

### 2026-12-23 – Umstieg auf Fedora 45 mit Noctalia 5 und Noctalia-Greeter vorbereitet

- **Anlass:** Auftrag des Nutzers. Hebt die Entscheidung vom 2026-12-15 auf (Noctalia 4 und Fedora 44 behalten).
- **Entscheidung (Nutzer, 2026-12-23):** Die gelayerten Pakete `qemu-kvm` und `edk2-ovmf` waren nur ein Test und fallen beim Wechsel weg. `start-winpe` läuft danach nicht mehr.
- **Änderung:** vom Agenten ausgeführt, das laufende Deployment ist unverändert:
  - `localhost/noctarow:45` ohne Root gebaut, aus NoctaRow `9bc0aae`, Basis-Image vorher frisch geholt.
  - `~/.config/noctalia/config.toml` neu, von Hand aus den v4-Einstellungen übertragen. Neu gegenüber v4: Sperre nach 5 min, Bildschirm aus nach 6 min, Ruhezustand nach 30 min nur im Akkubetrieb (unter v4 war der Leerlauf ausgeschaltet); Wetter aus. Dieselbe Datei liegt in NoctaRow unter `hosts/asus-x515ja/noctalia.toml`.
  - Schlüsselbund nach `~/.local/share/keyrings.bak-2026-12-23` kopiert.
- **Ergebnis:** Kernel 7.3.10-300.fc45, Sway 1.12, Noctalia 5.8.0, Noctalia-Greeter 1.7.3. `bootc container lint`: 11 Prüfungen bestanden, 3 Warnungen. Im Container (headless) geprüft: Leiste, Sperre durch Leerlauf, Bildschirm aus, Befehl nach Leerlauf (mit verkürzten Zeiten); `noctalia config validate` ohne Fehler. `greetd` ist statt SDDM eingeschaltet, `oo7-daemon` ebenfalls. Nushell, Helix, Starship, Claude Code und die geprüften Homebrew-Programme (`zoxide`, `yazi`, `shellcheck`, `gh`) starten. Sway-Dateien in `/etc` und NoctaRow sind gleich.
- **Befund `/etc`:** wie auf dem Yoga: `system-auth` und `fingerprint-auth` weichen vom Image nur bei der Anmeldung per Fingerabdruck ab, alle PAM-Module sind vorhanden.
- **Unbestätigt bis zum Neustart:** Anmeldung am Greeter, Skalierung 1.3 dort, Schlüsselbund, Entsperren, Deckel, WLAN (RTL8821CE), Dell-Monitor, Toolbx-Container, Verschwinden von `/etc/yum.repos.d/terra.repo`.
- **Rückweg:** `rm ~/.config/noctalia/config.toml; podman rmi localhost/noctarow:45 quay.io/metarow/noctarow:45-amd64`. Nach dem Umstieg: im GRUB-Menü das gepinnte Deployment 44.20260825.0 wählen (enthält die gelayerten Pakete noch) oder `rpm-ostree rollback` und neu starten.
- **Image-Stand:** `localhost/noctarow:44`, Version 44.20260825.0, `LayeredPackages: edk2-ovmf qemu-kvm`

### 2026-12-15 – Image-Update gescheitert: `noctalia-legacy` nicht mehr in Terra

- **Anlass:** Der Nutzer möchte das Image vom 2026-08-25 aktualisieren. Es wird lokal aus dem Projekt NoctaRow gebaut (`localhost/noctarow:44`); der Weg laut NoctaRow ist `noctarow build` → `noctarow to-root` → Upgrade → Neustart.
- **Änderung:** nur Build-Versuch ohne Root-Rechte, am System nichts (vom Agenten ausgeführt):
  ```bash
  podman pull quay.io/fedora-ostree-desktops/sway-atomic:44   # jetzt 44.20261215.0
  cd ~/Projekte/NoctaRow
  nu -c 'use scripts/noctarow.nu *; noctarow build'
  ```
- **Ergebnis:** Der Build bricht bei `dnf install -y noctalia-legacy` ab: „No match for argument: noctalia-legacy“. Terra führt die v4-Linie nicht mehr. Stand 2026-12-15 gibt es dort nur `noctalia` 5.0.0~beta.9, `noctalia-nightly` 5.8.0 und `noctalia-greeter` 1.7.3. Ein Update geht deshalb nur mit einem Wechsel auf Noctalia 5. Das ist der offene Punkt „v4 (`-legacy`) vs. v5-Track“ im Projekt NoctaRow und braucht eine Entscheidung des Nutzers. `localhost/noctarow:44` im Speicher des Benutzers ist unverändert (44.20260825.0). Neu im Speicher ist das Basis-Image `sway-atomic:44` mit 44.20261215.0.
  Hinweis: `noctarow build` holt das Basis-Image nicht selbst neu (kein `--pull`). Ohne vorheriges `podman pull` würde ein Neubau den alten Stand verwenden.
- **Entscheidung (Nutzer, 2026-12-15):** Noctalia bleibt bei v4. Kein Umstieg auf Noctalia 5. Das Image bleibt deshalb vorerst auf 44.20260825.0.
- **Rückweg:** entfällt. Speicher freigeben, falls gewünscht: `podman image prune`.
- **Image-Stand:** `localhost/noctarow:44`, Version 44.20260825.0, `LayeredPackages: edk2-ovmf qemu-kvm`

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
