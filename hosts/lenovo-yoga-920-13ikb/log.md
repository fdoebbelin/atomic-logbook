# Logbuch: lenovo-yoga-920-13ikb

Neueste Einträge oben. Format siehe [AGENTS.md, Abschnitt 7](../../AGENTS.md#7-logbuch-format).

### 2026-12-23 – Gerät schaltet sich wieder nicht aus, erstmals unter Fedora 45

- **Anlass:** Nach dem Herunterfahren um 21:33 (Sitzungsmenü von Noctalia) blieb die Tastaturbeleuchtung an. Der Nutzer musste das Gerät mit langem Druck auf den Netzschalter ausschalten. WLAN war eingeschaltet.
- **Änderung:** Zuerst nur lesende Prüfungen (Journal aller Boots, Akku-Historie), danach einen Dienst als Versuch eingespielt (siehe unten).
- **Ergebnis:**
  - Das Journal endet wie immer sauber: `Reached target poweroff.target`, dann `Journal stopped` (21:33:07). Der Hänger liegt wieder danach, in der späten Shutdown-Phase. Er tritt also auch mit Kernel 7.3.10 auf.
  - Beim Trennen des WLANs antwortete die Firmware 3 s lang nicht: `ath10k_pci … failed to install key …: -110`, `failed to remove key … (-110)` (21:33:06).
  - Derselbe Timeout beim Herunterfahren steht auch vor dem Hänger vom 2026-12-09 und dem wahrscheinlichen vom 2026-12-04. Er allein reicht aber nicht: Am 2026-12-22 (19:15 und 21:19) trat er ebenfalls auf, und das Gerät war laut Akkustand danach aus.
  - Bei 8 Poweroffs wurde das WLAN vorher abgeschaltet (2026-12-10 bis 2026-12-20). Bei 6 davon trat der Timeout auch auf, aber schon beim Abschalten des WLANs, also vor Beginn des Herunterfahrens. Bei 3 der 8 ist belegt, dass das Gerät aus war (Läufe 1 bis 3), von den übrigen ist kein Hänger bekannt.
  - Der Verdacht gegen die WLAN-Firmware bleibt _unbestätigt_. Weil das Gerät auch mit WLAN meistens ausgeht, sagen 8 Läufe ohne bekannten Hänger wenig aus.
- **Dienst, vom Nutzer eingespielt und aktiviert:** `files/etc/systemd/system/wifi-off-at-shutdown.service` schaltet das WLAN beim Herunterfahren ab, bevor NetworkManager stoppt, und beim Start wieder ein. `systemd-analyze verify` meldet keine Fehler. Eingespielt mit `scripts/apply-host.sh --apply`, `sudo systemctl daemon-reload` und `sudo systemctl enable --now wifi-off-at-shutdown.service`. Hängt das Gerät trotzdem, wäre der nächste Versuch, den Treiber `ath10k_pci` beim Herunterfahren zu entladen.
- **Erster Lauf mit Dienst (21:48):** Der Dienst stoppte ohne Fehler, das WLAN war aus, bevor NetworkManager beendet wurde. Der Timeout `-110` trat dabei wieder auf (21:48:55). Nächster Start um 21:49:16, das WLAN war wieder an. Das Gerät ging samt Tastaturbeleuchtung von selbst aus (vom Nutzer bestätigt).
- **Rückweg:** `sudo systemctl disable --now wifi-off-at-shutdown.service` (schaltet das WLAN dabei ab), `nmcli radio wifi on`, `sudo rm /etc/systemd/system/wifi-off-at-shutdown.service`, `sudo systemctl daemon-reload`; die Datei auch aus `files/` löschen.
- **Image-Stand:** `quay.io/metarow/noctarow:stable`, Version 45.20261223.0

### 2026-12-23 – Umstellung auf das gemeinsame Image von quay.io, Vorgaben eingespielt

- **Anlass:** Auftrag des Nutzers, siehe [ADR 0002](../../docs/decisions/0002-image-ueber-quay-anpassungen-im-logbuch.md) und [ADR 0003](../../docs/decisions/0003-vorgaben-fuer-alle-rechner-im-logbuch.md).
- **Änderung:** Wechsel von `localhost/noctarow:45` auf `quay.io/metarow/noctarow:stable` (fester Stand `45.20261223.1`, Digest `sha256:ef957a337e9d…`, Overlay-Stand NoctaRow `5c93aad`). Vom Nutzer ausgeführt:
  ```nu
  sudo ostree admin pin 0
  sudo bootc switch quay.io/metarow/noctarow:stable
  systemctl reboot
  ```
  Danach vom Agenten: `scripts/apply-host.sh --apply`, `swaymsg reload`, `kanshictl reload`, `noctalia msg config-reload`. Neu sind `~/.config/noctalia/10-default.toml` und `~/.config/sway/config.d/20-no-swaybg.conf`, `~/.config/noctalia/config.toml` enthält nur noch Abweichungen. Greeter, Tastatur, Skalierung und kanshi stimmten schon.
- **Ergebnis:** Neustart und Anmeldung klappen (Nutzer). Es läuft der erwartete Digest mit Kernel 7.3.10. Fehlgeschlagen sind nur die bekannten Dienste `systemd-remount-fs.service` und `user@961.service`. Ein zweiter Lauf von `scripts/apply-host.sh` zeigt keine Unterschiede, `noctalia config validate` keine Fehler. kanshi wendet `mobil` an, `swaybg` läuft nicht mehr. Screenshots im Akkubetrieb: Leiste mit Pfeil, Akku und Eule, Dock auf `eDP-1`, Starter links unter der Rakete mit den angehefteten Programmen.
- **Befund Dock:** Es ist größer als die Vorgabe (`icon_size` 31 statt 22, `main_axis_padding` 15 statt 8). Die Werte stehen in `~/.local/state/noctalia/settings.toml` (zuletzt geändert 2026-12-22), und diese Datei hat Vorrang. Der Nutzer will die Größe behalten, deshalb stehen beide Werte jetzt auch als Abweichung in `files/home/.config/noctalia/config.toml` (eingespielt, am Aussehen ändert sich nichts).
- **Am Gerät geprüft:** Pfeil, Deckel und Sperrbildschirm klappen (vom Nutzer bestätigt). Laut Journal schläft das Gerät beim Zuklappen mit `s2idle` ein und wacht beim Aufklappen auf; `systemd-suspend.service` meldet dabei weiter den bekannten Fehler `Failed to freeze unit 'user.slice'`.
- **Unbestätigt:** Mitteilungen mit der kleineren Schrift, automatischer Ruhezustand nach 30 min im Akkubetrieb.
- **Rückweg:** im GRUB-Menü das gepinnte Deployment `localhost/noctarow:45` wählen oder `sudo bootc rollback` und neu starten. Dateien: `cp ~/.local/state/atomic-logbook/backup/20261223-173200/home/.config/noctalia/config.toml ~/.config/noctalia/config.toml; rm ~/.config/noctalia/10-default.toml ~/.config/sway/config.d/20-no-swaybg.conf`, danach neu laden wie oben.
- **Image-Stand:** `quay.io/metarow/noctarow:stable`, Version 45.20261223.0 (vorher `localhost/noctarow:45`, Version 45.20261222.0)

### 2026-12-22 – `/var` aufgeräumt

- **Anlass:** `/var` war zu 94 % voll (219 von 236 GB).
- **Änderung:** vom Agenten ausgeführt:
  - `podman image prune`: nur Images ohne Namen, darunter drei Builds von Fedora 44 vom 2026-07-16.
  - Drei Bluefin-ISOs (17 GB) aus dem Papierkorb gelöscht, der übrige Inhalt blieb.
  - Caches geleert: `uv cache clean`, `~/.cache/rio-build`, `~/.cache/Homebrew` (ohne den Ordner `Backup`, 36 KB).
- **Ergebnis:** 198 GB belegt, 35 GB frei (86 %). Die benannten Images und alle sieben Toolbx-Container sind noch da, Rio, uv und Homebrew starten. Das Podman-Aufräumen brachte wenig, weil sich die Images die meisten Schichten teilen. Größter Posten im Home-Verzeichnis ist der Nextcloud-Ordner mit 112 GB.
- **Offen:** Images im Root-Speicher von Podman sind nicht geprüft (braucht `sudo`).
- **Rückweg:** keiner. ISOs lassen sich neu herunterladen, Caches entstehen neu; der nächste Rio-Build dauert länger.
- **Image-Stand:** `localhost/noctarow:45`, Version 45.20261222.0

### 2026-12-22 – Wechsel auf Fedora 45 mit Noctalia 5 und Noctalia-Greeter

- **Anlass:** Auftrag des Nutzers, Vorbereitung siehe Eintrag darunter.
- **Änderung:** vom Nutzer ausgeführt: Fedora 44 gepinnt, Schlüsselbund nach `~/.local/share/keyrings.bak-2026-12-22` kopiert, `greeter.toml` nach `/etc/noctalia-greeter/`, `noctarow to-root`, `sudo bootc switch --transport containers-storage localhost/noctarow:45`, Neustart. Image aus NoctaRow `31b09d2`.
- **Ergebnis:** rund 2 Minuten nach dem Start geprüft: Kernel 7.3.9, Sway 1.12, Noctalia 5.8.0 und kanshi laufen, `greetd` ist aktiv, SDDM inaktiv. Anmeldung am Greeter klappt. `eDP-1` mit logisch 1280×720 (Skalierung 1,5), Tastatur `de nodeadkeys`. `PATH` und `TERMINAL` stimmen. `oo7-daemon` hat den alten Schlüsselbund übernommen und wird bei der Anmeldung entsperrt, `gh` ist angemeldet. Sperre, Bildschirm-aus und Ruhezustand sind mit 300, 360 und 1800 s registriert. Alle sieben Toolbx-Container sind noch da. Eindruck des Nutzers: alles in Ordnung.
- **Fehlgeschlagene Dienste:** `systemd-remount-fs.service`, ebenso bei den drei Starts davor unter Fedora 44. `user@961.service` (Greeter-Benutzer) ist neu, wie auf `p8b75-v`: `unix_chkpwd` findet den Benutzer `greetd` nicht. Die Anmeldung stört das nicht.
- **Nebenwirkung:** `bootc switch` hat das Fedora-Standard-Image aus dem Bootmenü verdrängt. Rückweg ist nur noch das gepinnte Fedora 44.
- **Nachtrag 2026-12-22:** Entsperren mit Passwort, Deckel zu und wieder auf sowie das Starten einer Toolbox klappen (vom Nutzer bestätigt).
- **Befund Ruhezustand:** Laut Journal schläft das Gerät beim Zuklappen ein (`s2idle`) und wacht beim Aufklappen auf, die Sperre greift vorher. `systemd-suspend.service` meldet danach trotzdem einen Fehler: `Failed to freeze unit 'user.slice': No such file or directory`, beim Aufwachen dasselbe mit `thaw`. In den fünf Starts davor unter Fedora 44 (vier mit Ruhezustand) gab es das nicht. Ursache _unbestätigt_ (systemd 262.2; `user.slice` und `cgroup.freeze` sind vorhanden). Möglicher Umweg, nicht ausgeführt: Drop-in für `systemd-suspend.service` mit `Environment=SYSTEMD_SLEEP_FREEZE_USER_SESSIONS=0`.
- **Unbestätigt:** automatischer Ruhezustand nach 30 min im Akkubetrieb, externer Monitor, Ausschalten (WLAN-Hänger) mit dem neuen Kernel.
- **Rückweg:** im GRUB-Menü das gepinnte Deployment 44.20260714.0 wählen oder `sudo bootc rollback` und neu starten.
- **Image-Stand:** `localhost/noctarow:45`, Version 45.20261222.0

### 2026-12-22 – Umstieg auf Fedora 45 mit Noctalia 5 und Noctalia-Greeter vorbereitet

- **Anlass:** Auftrag des Nutzers, nach dem erfolgreichen Umstieg von `p8b75-v`.
- **Änderung:** vom Agenten ausgeführt, das laufende Deployment ist unverändert:
  - `localhost/noctarow:45` gebaut, ohne Root, aus NoctaRow `31b09d2`.
  - `~/.config/noctalia/config.toml` neu, von Hand aus den v4-Einstellungen übertragen: Leiste, angeheftete Programme, Sperre nach 5 min, Bildschirm aus nach 6 min, Ruhezustand nach 30 min nur im Akkubetrieb. v4 liest weiter `settings.json`.
  - `~/.config/environment.d/90-terminal.conf` neu: `TERMINAL` zeigt auf Rio, weil Noctalia 5 keine eigene Terminal-Einstellung hat. Wirkt ab der nächsten Anmeldung.
  - NoctaRow `hosts/yoga920/`: an den Rechner angeglichen (`7c6c42a`), dort stand noch das falsche 4K-Panel. Dazu `noctalia.toml`.
- **Ergebnis:** Kernel 7.3.9-300.fc45, Sway 1.12, Noctalia 5.8.0, Noctalia-Greeter 1.7.3. `bootc container lint`: 11 Prüfungen bestanden, 3 Warnungen. Im Container (headless) geprüft: Leiste, Starter, Kontrollzentrum, Sperre von Hand und durch Leerlauf, Befehl nach Leerlauf, Greeter-Datei verlinkt, `greetd` statt SDDM eingeschaltet, `oo7-daemon` eingeschaltet. Rio, Nushell, Starship und Tauri CLI starten mit den Bibliotheken von Fedora 45.
- **Befund `/etc`:** Lokal geänderte PAM-Dateien (`authselect` mit `with-fingerprint`) bleiben beim Umstieg erhalten. Sie weichen von Fedora 45 nur in der Anmeldung per Fingerabdruck ab, alle Module sind im neuen Image vorhanden.
- **Unbestätigt bis zum Neustart:** Anmeldung am Greeter, Skalierung 1,5 im Greeter, Schlüsselbund, Ruhezustand, externer Monitor, Entsperren mit Passwort.
- **Rückweg:** `rm ~/.config/noctalia/config.toml ~/.config/environment.d/90-terminal.conf; podman rmi localhost/noctarow:45 quay.io/metarow/noctarow:45-amd64`. Nach dem Umstieg: im GRUB-Menü das gepinnte Deployment 44.20260714.0 wählen oder `sudo bootc rollback` und neu starten.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-16 – kanshi-Profil `dock` gelöscht

- **Anlass:** `dock` (eDP-1 aus, `DP-1` mit 2560×1440) griff bei jedem Monitor an `DP-1`, also praktisch bei jedem fremden Monitor oder Beamer über USB-C, und scheiterte, wenn dieser 2560×1440 nicht kann (so heute mit dem ASUS MX299). Den zugehörigen Monitor gibt es laut Nutzer nicht mehr.
- **Änderung:** Block `profile dock` aus `~/.config/kanshi/config` gelöscht (vom Agenten ausgeführt, Sicherung `~/.config/kanshi/config.bak-2026-12-16`), danach `kanshictl reload`.
- **Ergebnis:** kanshi wendet weiterhin `schreibtisch` an. Profile jetzt: `mobil`, `beamer`, `schreibtisch`. Ein unbekannter Monitor passt zu keinem Profil; dann setzt kanshi nichts und Sway stellt ihn rechts neben das Laptop-Display, ohne Überlappung (aus dem Verhalten von Sway abgeleitet, am Yoga _unbestätigt_).
- **Rückweg:** `mv ~/.config/kanshi/config.bak-2026-12-16 ~/.config/kanshi/config; kanshictl reload`
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-16 – `outputs.conf` entfernt, Noctalia-Menüs auf dem richtigen Monitor

- **Anlass:** `~/.config/sway/config.d/outputs.conf` setzte Positionen für `DP-1` und `eDP-1` zusätzlich zu kanshi und hat die Überlappung im Eintrag darunter mitverursacht. Außerdem öffneten sich alle Noctalia-Menüs auf `eDP-1`, auch beim Klick in die Statusleiste auf dem ASUS.
- **Änderung:**
  - Datei aus `config.d` verschoben (vom Agenten ausgeführt), danach `swaymsg reload`:
    ```nu
    mv ~/.config/sway/config.d/outputs.conf ~/.config/sway/outputs.conf.bak-2026-12-16
    ```
    Die Skalierung 1.5 für `eDP-1` steht weiterhin in `/etc/sway/config.d/70-output.conf`, die Positionen setzt nur noch kanshi.
  - Noctalia neu gestartet (vom Nutzer ausgeführt): `pkill -x qs; swaymsg exec 'qs -p /etc/xdg/quickshell/noctalia-shell/shell.qml'`. Der laufende Prozess stammte vom Login, 15 s vor dem Einstecken des Monitors. Noctalia legt Menüs pro Bildschirm an und weicht auf einen anderen Bildschirm aus, wenn für den geklickten keins registriert ist (`PanelService.getPanel`). Vermutlich wurden die Menüs für `DP-1` während der Überlappung nicht angelegt; aus dem Journal nicht belegbar.
- **Ergebnis:** Nach dem Reload wendet kanshi `schreibtisch` an, Layout unverändert (`DP-1` `0,0`, `eDP-1` `640,1080`). Nach dem Neustart von Noctalia öffnen sich die Menüs auf dem Monitor, auf dem geklickt wurde (vom Nutzer bestätigt). Erkenntnis: Bleiben Noctalia-Menüs nach einer Monitoränderung auf dem falschen Bildschirm, Noctalia neu starten.
- **Rückweg:** `mv ~/.config/sway/outputs.conf.bak-2026-12-16 ~/.config/sway/config.d/outputs.conf; swaymsg reload`
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-16 – Zweiter Monitor über dem Laptop (kanshi-Profil `schreibtisch`)

- **Anlass:** Externer Monitor ASUS MX299 (2560×1080, über USB-C als `DP-1`) angeschlossen, physisch über dem Laptop. Die Anzeige soll erweitert werden. Gleichzeitig öffneten alle Noctalia-Menüs nur eine schwarze Fläche.
- **Befund:** `swaymsg -t get_outputs` zeigte beide Ausgaben auf Position `0,0`, sie überlappten sich. Ablauf laut Journal: Beim Start wendet kanshi `mobil` an und setzt `eDP-1` auf `0,0`. Beim Einstecken des Monitors passt `dock` (das Profil nennt `eDP-1` und `DP-1`, `disable` gilt trotzdem als Treffer), scheitert aber mit `output 'DP-1' doesn't support mode '2560x1440…'`. Danach setzt kanshi nichts mehr, und Sway übernimmt für `DP-1` die Position `0,0` aus `~/.config/sway/config.d/outputs.conf`. So kommt die Überlappung zustande. Vermutete Ursache der schwarzen Menüs: die Überlappung.
- **Änderung:** Neues Profil in `~/.config/kanshi/config` (vom Agenten eingetragen), danach `kanshictl reload`:
  ```
  profile schreibtisch {
      output "Ancor Communications Inc ASUS MX299 *" enable mode 2560x1080 position 0,0 scale 1
      output eDP-1 enable position 640,1080 scale 1.5
  }
  ```
  Der Monitor wird über die Beschreibung mit Platzhalter erkannt (unabhängig vom Anschlussnamen; die Seriennummer steht so nicht in der Datei). `eDP-1` ist logisch 1280 px breit und sitzt mittig darunter: (2560 − 1280) / 2 = 640.
- **Ergebnis:** `DP-1` auf `0,0` (2560×1080, Skalierung 1), `eDP-1` auf `640,1080` (logisch 1280×720, Skalierung 1.5), keine Überlappung. Die Noctalia-Menüs zeigen danach wieder Inhalt (vom Nutzer bestätigt). Damit ist die Überlappung als Ursache der schwarzen Menüs belegt.
- **Rückweg:** Block `profile schreibtisch` aus `~/.config/kanshi/config` löschen, dann `kanshictl reload`.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-14 – Homebrew-Programme in der Toolbox `codekasten` verfügbar

- **Anlass:** `zoxide` fehlte in der Toolbox. Ursache: Toolbx bindet nur `/var/home/<user>` ein, nicht `/var/home/linuxbrew`. Der PATH aus dem Home verweist trotzdem dorthin. Der direkte Aufruf über `/run/host/…` scheitert ebenfalls, weil die Programme ihren Lader unter `/home/linuxbrew/.linuxbrew/lib/ld.so` erwarten. Betroffen sind alle Homebrew-Programme, auch `hx` (`$EDITOR`) und `yazi`.
- **Änderung:** Symlink im Container angelegt (vom Agenten ausgeführt), der Host ist unverändert:
  ```bash
  toolbox run -c codekasten sudo ln -sT /run/host/var/home/linuxbrew /home/linuxbrew
  ```
- **Ergebnis:** Im Container starten `zoxide` 0.11.0, `hx` 25.07.1 und `yazi`. `z` springt in Nushell in das erwartete Verzeichnis (geprüft mit einer Testdatenbank). Der Symlink gilt nur für diesen Container und muss nach dem Neuanlegen wiederholt werden. Homebrew steht im PATH vor `/usr/bin` und verdeckt gleichnamige Programme der Toolbox; für Build-Container wie `tauri-dev` und `rio-build` ist deshalb `sudo dnf install zoxide` im Container die bessere Wahl (dort nicht ausgeführt).
- **Rückweg:** `toolbox run -c codekasten sudo rm /home/linuxbrew`
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-13 – Flatpak-Timer: erster Lauf nach dem Start nachgeholt

- **Anlass:** Beim Einrichten am 2026-12-12 war offen, ob der Timer verpasste Läufe nachholt und ob er sie ohne Netz wiederholt.
- **Änderung:** keine, nur lesend: `systemctl list-timers flatpak-auto-update.timer`, `journalctl -u flatpak-auto-update.service`.
- **Ergebnis:**
  - Nachholen bestätigt: Das Gerät war um Mitternacht aus. Nach dem Start um 20:20:40 lief der Dienst um 20:29:26 und endete nach 21 s erfolgreich. Aktualisiert wurden Bazaar und die GNOME-51-Runtime samt Sprachpaketen. Der nächste Lauf ist für 2026-12-14 kurz nach Mitternacht geplant.
  - Wiederholung ohne Netz weiterhin _unbestätigt_: Das WLAN war beim Start aus, wurde aber um 20:21:49 eingeschaltet, also vor dem Lauf. Zum Prüfen müsste es nach dem Start mindestens zehn Minuten ausgeschaltet bleiben (`RandomizedDelaySec=10min`).
- **Rückweg:** entfällt.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-13 – WLAN-Test beim Shutdown, Lauf 3: sauber ausgeschaltet

- **Anlass:** Dritter Lauf des WLAN-Tests (siehe Lauf 1 vom 2026-12-11 und Lauf 2 vom 2026-12-12).
- **Änderung:** WLAN ausgeschaltet und heruntergefahren. Im Journal belegt: 2026-12-12 08:03:18 `radio-control … wireless-enabled:off`, danach Poweroff; Journal endet um 08:03:22 wie bisher bei `systemd-journald: Journal stopped`.
- **Ergebnis:** Akku zuletzt 65 % (2026-12-12 08:00, `discharging`, ohne Ladegerät), beim Start am 2026-12-13 20:20 nach rund 36 Stunden 64 %, weiterhin ohne Ladegerät. Das Gerät war also aus. Damit 3 Läufe, 0 Hänger. Das stützt den Verdacht gegen die WLAN-Firmware, beweist ihn aber nicht: Der Fehler trat auch mit eingeschaltetem WLAN nur manchmal auf. WLAN nach dem Start um 20:21 wieder eingeschaltet.
- **Rückweg:** `nmcli radio wifi on`
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Homebrew aktualisiert, Mermaid repariert

- **Anlass:** 46 von 80 Homebrew-Paketen waren veraltet (Befund 1 im Eintrag zu Homebrew).
- **Änderung:**
  - `brew upgrade` (vom Nutzer ausgeführt).
  - Danach scheiterte `mmdc` mit `Could not find chrome-headless-shell (ver. 156.0.8078.47)`: Das neue `mermaid-cli` 12.2.0 braucht eine neuere Version des eingebetteten Browsers, im Cache lag nur 154. Passende Version nachgeladen (vom Agenten ausgeführt):
    ```bash
    cd "$(brew --prefix mermaid-cli)/libexec/lib/node_modules/@mermaid-js/mermaid-cli/node_modules"
    node .bin/browsers install chrome-headless-shell@156.0.8078.47 --path ~/.cache/puppeteer
    ```
- **Ergebnis:** Keine veralteten Pakete, 81 Pakete insgesamt, die 19 bewusst installierten unverändert und alle starten. `mmdc` rendert ein Testdiagramm, `ofm-preview` funktioniert. Das kann nach jedem größeren Update von `mermaid-cli` wieder nötig sein; die passende Version nennt die Fehlermeldung.
- **Rückweg:** Für Homebrew keiner, der einfach wäre. Browser: `~/.cache/puppeteer/chrome-headless-shell/linux-156.0.8078.47` löschen. Die alte Version 154 (263 MB) hat der Nutzer gelöscht, `mmdc` rendert danach weiterhin.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Toolbx-Container und Herkunft der lokalen Programme erfasst

- **Anlass:** Im Steckbrief fehlten Zweck und Inhalt der Container und die Herkunft mehrerer Programme im Home-Verzeichnis.
- **Änderung:** keine am System, die Container wurden nur zum Auslesen kurz gestartet. Neu: `scripts/build-rio.sh` legt den Container `rio-build` an, installiert die Abhängigkeiten und baut Rio mit derselben cargo-Zeile wie bisher (nur Wayland).
- **Ergebnis:**
  - Sechs Container statt der bisher notierten fünf, `hwtools` kam am 2026-12-11 dazu. Laut Nutzer müssen die Container bleiben, sie dienen lokalen Entwicklungen außerhalb dieses Repositorys.
  - Claude Code und opencode sind laut Nutzer per Shellskript installiert. Der Shell-Verlauf bestätigt das und nennt die Quellen für Nushell, Starship und Go.
  - `build-rio.sh`: `shellcheck` ohne Befund. Lauf auf diesem Rechner erkennt die vorhandene Version und ändert nichts. Ein vollständiger Bau aus dem Nichts ist _unbestätigt_.
  - Der Ordner `~/.cache/rio-build` (1,2 GB) enthält nur Zwischenergebnisse und darf gelöscht werden.
- **Rückweg:** entfällt.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Nushell- und Starship-Konfiguration gesichert

- **Anlass:** Die Shell-Konfiguration soll auf anderen Rechnern wiederverwendbar sein.
- **Änderung:** keine am System. `env.nu`, `config.nu` und `starship.toml` nach `config/nushell/` kopiert, mit Anleitung. Weggelassen: Befehlsverlauf und Verweise auf private Projekte.
- **Ergebnis:** Die Fassung aus dem Repository lädt auf diesem Rechner ohne Fehler. `config.nu` setzt das `noctarow`-Modul und Rust voraus, fehlt eines davon, scheitert das Laden (steht in der Anleitung). Einrichten auf einem frischen Rechner _unbestätigt_.
- **Rückweg:** entfällt.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Yazi-Konfiguration und Skripte gesichert

- **Anlass:** `mermaid-view` und `ofm-preview` lagen nur in `~/.local/bin/` (Befund 3 im Eintrag zu Homebrew).
- **Änderung:** keine am System. Skripte, Yazi-Konfiguration, Farbschema und die Stile für `glow` und Mermaid nach `config/yazi/` kopiert, mit Anleitung. Die Plugins sind nicht kopiert, `package.toml` nennt ihre festen Versionen.
- **Ergebnis:** Keine privaten Daten enthalten. `ofm-preview` aus dem Repository rendert eine Testnotiz, `mermaid-view` besteht `nu-check`. Einrichten auf einem frischen Rechner _unbestätigt_.
- **Rückweg:** entfällt.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Antigravity CLI (`agy`) entfernt

- **Anlass:** Für agentisches Programmieren sind Claude Code und opencode gesetzt, ein dritter KI-Agent wird nicht gebraucht.
- **Änderung:** `rm ~/.local/bin/agy` (Version 1.1.19, rund 200 MB, vom Nutzer ausgeführt).
- **Ergebnis:** Programm ist weg. Die Daten in `~/.gemini/` sind noch vorhanden.
- **Rückweg:** Antigravity CLI neu installieren.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Rio als Standardterminal

- **Anlass:** Rio soll auf dem Yoga `foot` als Standardterminal ablösen (Entscheidung des Nutzers).
- **Änderung:**
  - Sway: `~/.config/sway/config.d/60-terminal.conf` neu. `$mod+Return` startet Rio, `$mod+Shift+Return` startet `foot` als Reserve. Die Tastenbelegung wird neu gesetzt, weil `/etc/sway/config` sie vor den Drop-ins schon an `foot` bindet; `$term` allein zu ändern reicht nicht.
  - Noctalia: `terminalCommand` auf `/home/<user>/.cargo/bin/rio -e`.
  - Thunar („Terminal hier öffnen“): `~/.config/xfce4/helpers.rc` und `~/.local/share/xfce4/helpers/rio.desktop` neu. Vorher war kein Terminal hinterlegt.
  - `scripts/collect-desktop-config.sh` erfasst jetzt auch die Rio-Dateien.
- **Ergebnis:** `sway -C` ohne Fehler, neu geladen, Skalierung weiterhin 1.5. Sway startet Rio mit dem Befehl aus dem Drop-in; `exo-open` (Thunar) öffnet Rio im übergebenen Ordner. Beide Tastenkürzel vom Nutzer bestätigt. Terminal-Programme aus Noctalia mit Rio noch _unbestätigt_.
- **Rückweg:** `rm ~/.config/sway/config.d/60-terminal.conf ~/.config/xfce4/helpers.rc ~/.local/share/xfce4/helpers/rio.desktop`, `terminalCommand` wieder auf `foot -e`, dann `swaymsg reload`
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Rio: Schrift, Schriftgröße und Symbol

- **Anlass:** Rio war auf `JetBrainsMono Nerd Font` eingestellt, die Schrift fehlte aber. Die Schriftgröße soll zu foot passen, der Starter brauchte ein eigenes Symbol.
- **Änderung:**
  - `brew install --cask font-jetbrains-mono-nerd-font` (Stufe 3, kein Layering). Kandidat fürs eigene Image.
  - `~/.config/rio/config.toml`: `size` von 12 auf 18.67 (Sicherung `config.toml.bak-2026-12-12`). foot rechnet in Punkt, Rio in Pixeln: 14 pt × 96/72 = 18,67.
  - Logo aus dem Rio-Repository (`misc/logo-2024.svg`, Lizenz MIT) als `rio.svg` und `rio.png` unter `~/.local/share/icons/hicolor/`, Starter auf `Icon=rio` und `StartupWMClass=rio` gesetzt.
- **Ergebnis:** In gleich großen Fenstern gemessen: foot 17 Pixel pro Zeichen (37 Spalten), Rio bei 18.67 rund 17 Pixel (36 Spalten, etwas mehr Rand), bei 12 vorher 56 Spalten. `fc-match` findet die Schrift. Schriftgröße vom Nutzer bestätigt, die Schriftwarnung in Rio ist weg. Das laufende Noctalia fand das Symbol zunächst nicht (`Could not load icon "rio…"` im Journal), ein frisch gestarteter Quickshell-Prozess findet es. Noctalia muss nach neuen Symbolen also neu gestartet werden. Nach dem Neustart von Noctalia vom Nutzer bestätigt. foot benutzt weiterhin `monospace` (Noto Sans Mono).
- **Rückweg:** `brew uninstall --cask font-jetbrains-mono-nerd-font`; `mv ~/.config/rio/config.toml.bak-2026-12-12 ~/.config/rio/config.toml`; `rm ~/.local/share/icons/hicolor/scalable/apps/rio.svg ~/.local/share/icons/hicolor/256x256/apps/rio.png`
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Starter für Rio angelegt

- **Anlass:** Der angeheftete Eintrag `com.rioterm.Rio` in Noctalia hatte keine `.desktop`-Datei (Befund 2 im Eintrag darunter). Rio soll langfristig das Standardterminal werden.
- **Änderung:** `~/.local/share/applications/com.rioterm.Rio.desktop` angelegt, startet `~/.cargo/bin/rio`, Symbol `utilities-terminal`.
- **Ergebnis:** `desktop-file-validate` ohne Fehler. Start aus Noctalia noch _unbestätigt_. Sway (`$term`) und Noctalia (`terminalCommand`) benutzen weiterhin `foot`.
- **Rückweg:** `rm ~/.local/share/applications/com.rioterm.Rio.desktop`
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Homebrew und Programme im Home-Verzeichnis erfasst

- **Anlass:** Bisher waren nur Flatpaks und Container erfasst.
- **Änderung:** keine am System, nur lesend. Neu: `config/brew/lenovo-yoga-920-13ikb.Brewfile` (aus `brew bundle dump`, nur Homebrew-Pakete) und zwei Abschnitte im Steckbrief.
- **Ergebnis:** 19 bewusst installierte Homebrew-Programme, 80 Pakete insgesamt. Befunde, noch nicht behoben:
  1. Homebrew ist teilweise veraltet: 46 von 80 Paketen, darunter `gh`, `git`, `node`, `openssl`. Es gibt keinen Timer.
  2. Der angeheftete Rio-Eintrag in Noctalia (`com.rioterm.Rio`) läuft ins Leere: Rio ist über cargo installiert, eine `.desktop`-Datei dazu wurde nicht gefunden.
  3. `mermaid-view` und `ofm-preview` sind selbst geschriebene Skripte und nirgends in diesem Repository gesichert.
- **Rückweg:** entfällt.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Timer für Flatpak-Updates eingerichtet

- **Anlass:** Flatpaks wurden monatelang nicht aktualisiert, weil es keinen Timer gab (siehe Eintrag zum Aufräumen vom selben Tag).
- **Änderung:** `flatpak-auto-update.service` und `flatpak-auto-update.timer` aus `config/systemd/system/` nach `/etc/systemd/system/` kopiert und den Timer eingeschaltet (vom Nutzer mit `sudo` ausgeführt). Läuft täglich und holt verpasste Läufe nach dem Start nach (`Persistent=true`). Ohne Netz neuer Versuch alle 10 min, höchstens sechs Versuche.
- **Ergebnis:** Dateien in `/etc` stimmen mit dem Repository überein, Timer `enabled` und `active`. Probelauf um 07:13 erfolgreich (`Result=success`, 6 s), keine ausstehenden Updates. Nachholen nach dem Start und Wiederholung ohne Netz sind noch _unbestätigt_.
  - Nebenbefund: Der Probelauf hat `org.freedesktop.Platform.codecs-extra` 25.08-extra wieder installiert, das `flatpak uninstall --unused` kurz vorher entfernt hatte. Jetzt 20 statt 19 Runtimes. Harmlos.
- **Rückweg:**
  ```bash
  sudo systemctl disable --now flatpak-auto-update.timer
  sudo rm /etc/systemd/system/flatpak-auto-update.service /etc/systemd/system/flatpak-auto-update.timer
  sudo systemctl daemon-reload
  ```
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Flatpak-Override und Standardprogramme erfasst

- **Anlass:** Lokale Anpassungen der Flatpaks waren nur teilweise im Repository (Sway-Regel für Obsidian und Noctalia-Starter ja, Override und Standardprogramme nein).
- **Änderung:** Keine am System. `scripts/collect-desktop-config.sh` sammelt jetzt auch `~/.config/mimeapps.list` und Flatpak-Overrides (systemweit und pro Benutzer). Umgebungsvariablen in Overrides, die nach Geheimnissen aussehen, werden geschwärzt. `flatpak permissions` bleibt bewusst außen vor, weil die Ausgabe private Dateipfade enthält.
- **Ergebnis:**
  - Ein Override: `md.obsidian.Obsidian` mit `sockets=wayland` (Datei vom 2026-08-13). Der Grund ist nicht festgehalten. Er ist derzeit wirkungslos: Das Manifest der installierten Obsidian-Version erlaubt `wayland` bereits selbst, die wirksamen Rechte sind mit und ohne Override gleich. Nicht entfernt.
  - Standardprogramme: Markdown öffnet Obsidian. Firefox ist für PDF als Zuordnung eingetragen, aber nicht ausdrücklich als Standard gesetzt; tatsächlich öffnet Chrome die PDFs (`xdg-mime query default application/pdf`).
  - Keine systemweiten Overrides, keine Flag-Dateien, keine angepassten Starter für Flatpaks.
  - `shellcheck` ohne Befund, Skript auf diesem Rechner gelaufen.
- **Rückweg:** entfällt. Den Override selbst entfernt `flatpak override --user --reset md.obsidian.Obsidian`.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Noctalia: Terminal auf foot umgestellt

- **Anlass:** Noctalia rief für Terminal-Programme `alacritty -e` auf (Standardwert von Noctalia). Alacritty ist nicht installiert, das Image bringt `foot` mit.
- **Änderung:** In `~/.config/noctalia/settings.json` `appLauncher.terminalCommand` auf `foot -e` gesetzt (Sicherung `settings.json.bak-2026-12-12`). `foot` nimmt `-e` aus Kompatibilitätsgründen an und ignoriert es.
- **Ergebnis:** Wert bleibt in der Datei erhalten, gültiges JSON. Laut Nutzer startet `foot` aus Noctalia. `config/desktop/lenovo-yoga-920-13ikb/` neu erzeugt.
- **Rückweg:** `terminalCommand` wieder auf `alacritty -e` setzen.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – Flatpaks aktualisiert und aufgeräumt

- **Anlass:** Durchsicht der 20 Flatpaks. 28 Updates standen aus, die meisten Apps waren auf dem Stand von Juli 2026. Es gibt keinen Timer für Flatpak-Updates.
- **Änderung:**
  - Alle Flatpaks aktualisiert (vom Nutzer ausgeführt).
  - Entfernt: `app.devsuite.Ptyxis` (Sway benutzt `foot`), `com.github.Murmele.Gittyup` (nicht mehr gebraucht), `io.github.flattool.Warehouse` (Bazaar und die Kommandozeile reichen, hielt als einzige App GNOME 49 fest).
  - Danach `flatpak uninstall --unused`: unter anderem KDE 6.10 entfernt. GNOME 49 verschwand schon mit Warehouse.
  - Der erste Versuch des Nutzers hatte nicht gegriffen, die Apps waren danach noch installiert (Ursache unbekannt). Der Agent hat die Befehle deshalb selbst ausgeführt.
- **Ergebnis:** 17 Apps, 19 Runtimes (vorher 25), keine ausstehenden Updates. `config/flatpak/lenovo-yoga-920-13ikb.list` stimmt mit `flatpak list` überein.
- **Rückweg:** `flatpak install flathub <app-id>`. Die App-Daten unter `~/.var/app/` wurden nicht gelöscht.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-12 – WLAN-Test beim Shutdown, Lauf 2: sauber ausgeschaltet

- **Anlass:** Zweiter Lauf des WLAN-Tests (siehe Lauf 1 vom 2026-12-11).
- **Änderung:** Heruntergefahren mit `nmcli radio wifi off; systemctl poweroff`. Im Journal belegt: 2026-12-11 08:09:40 `radio-control … wireless-enabled:off`, danach Poweroff; Journal endet wie bisher bei `systemd-journald: Journal stopped`. Anders als im HANDOFF geplant geschah das am Morgen, nicht am Abend.
- **Ergebnis:** Akku zuletzt 80 % (2026-12-11 08:07, `discharging`, ohne Ladegerät), beim Start am 2026-12-12 06:36 nach rund 22,5 Stunden 79 %, Ladegerät weiterhin nicht angeschlossen. Laut Nutzer war das Gerät komplett aus. Damit 2 Läufe, 0 Hänger. Der Akkustand ohne Ladegerät belegt diesmal eindeutig, dass das Gerät aus war. WLAN beim Start aus (Zustand bleibt erhalten), vom Nutzer um 06:37 wieder eingeschaltet.
- **Rückweg:** `nmcli radio wifi on`
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-11 – Noctalia: Wetter abgeschaltet

- **Anlass:** Nebenbefund vom selben Tag: Noctalia schrieb alle 20 s `Location Cannot fetch weather without coordinates` ins Journal, weil kein Ort eingetragen ist (`location.name` leer, `autoLocate: false`). Der Nutzer braucht das Wetter nicht.
- **Änderung:** In `~/.config/noctalia/settings.json` `location.weatherEnabled` von `true` auf `false` gesetzt. Laut Quellcode (`LocationService.qml`) läuft der Abruf-Timer dann nicht mehr, solange `colorSchemes.schedulingMode` nicht `location` ist (hier `off`). Wetterkarte, Wetter im Kalender und auf dem Sperrbildschirm richten sich nach demselben Schalter.
- **Ergebnis:** Wert bleibt nach dem Neuladen `false`. In den 45 s danach keine Meldung `Cannot fetch weather` mehr im Journal. `config/desktop/lenovo-yoga-920-13ikb/` neu erzeugt.
- **Rückweg:** `weatherEnabled` wieder auf `true` setzen (Oberfläche oder Datei); für echte Wetterdaten zusätzlich einen Ort eintragen.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-11 – Noctalia-Telemetrie aus, alte Sway-Sicherung gelöscht (Befunde 6 und 7)

- **Anlass:** Befunde 6 und 7 der Desktop-Erfassung.
- **Änderung:**
  - Befund 6: In `~/.config/noctalia/settings.json` `telemetryEnabled` von `true` auf `false` gesetzt (Standard von Noctalia). Noctalia lädt die Datei selbst neu.
  - Befund 7: Ordner `~/.config/sway/config.d.bak-20260716/` gelöscht. Er enthielt nur `30-borders.conf`, laut `diff` inhaltsgleich mit `/usr/share/sway/config.d/30-borders.conf` aus dem Image.
- **Ergebnis:** `telemetryEnabled: false` bleibt nach dem Neuladen bestehen, die Datei ist gültiges JSON. In `~/.config/sway/` liegen nur noch `config`, `config.bak-2026-12-11` und `config.d/`. `config/desktop/lenovo-yoga-920-13ikb/` neu erzeugt.
  - Nebenbefund: Noctalia meldet alle 20 s `Location Cannot fetch weather without coordinates` im Journal. Harmlos, aber Lärm. Abhilfe wäre, einen Ort einzutragen oder das Wetter abzuschalten. Nicht geändert.
- **Rückweg:** Telemetrie: `telemetryEnabled` wieder auf `true` setzen (in der Oberfläche oder in der Datei). Sicherung: nicht nötig, der Inhalt liegt unverändert im Image (`/usr/share/sway/config.d/30-borders.conf`).
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-11 – Bildschirmsperre bei Inaktivität über Noctalia (Befund 5)

- **Anlass:** Befund 5 der Desktop-Erfassung: keine Sperre bei Inaktivität. Das Image verdrängt das Fedora-`90-swayidle.conf` mit einem leeren Slot (Vermerk dort: prüfen, ob Noctalia Idle/Lock übernimmt), und die Leerlaufsteuerung von Noctalia war aus (`idle.enabled: false`).
- **Änderung:**
  - Entscheidung: Die Leerlaufsteuerung von Noctalia benutzen, kein zusätzliches `swayidle`, damit nur ein Programm den Leerlauf steuert.
  - Wünsche des Nutzers: Sperre nach 5 min, Suspend nur im Akkubetrieb.
  - Noctalia kennt keinen Unterschied zwischen Akku und Netzteil (Quellcode `Services/Power/IdleService.qml` geprüft). Deshalb ist der eingebaute Suspend abgeschaltet, stattdessen gibt es einen eigenen Leerlauf-Befehl, der nur schlafen legt, wenn kein Netzteil steckt (`/sys/class/power_supply/ADP1/online` = 0).
  - Der Nutzer hat die Leerlaufsteuerung in der Oberfläche eingeschaltet. Die Zeiten wurden über die Regler nicht übernommen, nur „Bildschirm aus“ änderte sich. Deshalb hat der Agent den Abschnitt `idle` in `~/.config/noctalia/settings.json` direkt gesetzt (Sicherung `settings.json.bak-2026-12-11`). Noctalia lädt die Datei bei Änderungen selbst neu.
  - Werte: `enabled: true`, `lockTimeout: 300`, `screenOffTimeout: 360`, `suspendTimeout: 0`, `customCommands` mit einem Eintrag: Zeit 1800 s, Befehl `[ "$(cat /sys/class/power_supply/ADP1/online)" = 0 ] && systemctl suspend`.
- **Ergebnis:** Laut Journal (`qs`, IdleService) neu angelegt: `lock monitor … 300 s`, `screenOff monitor … 360 s`, `Custom monitor 0 … 1800 s`; kein Suspend-Monitor mehr. Außer dem Abschnitt `idle` änderte sich in der Datei nur die Schreibweise leerer Listen. Wirkung im Betrieb (Sperre nach 5 min, Suspend auf Akku nach 30 min, kein Suspend am Netzteil) ist _unbestätigt_. Die Sperre nach 5 min greift lange vor dem Suspend, beim Einschlafen ist der Rechner also schon gesperrt.
- **Rückweg:** `mv ~/.config/noctalia/settings.json.bak-2026-12-11 ~/.config/noctalia/settings.json` (Noctalia lädt neu) oder in der Oberfläche die Leerlaufsteuerung ausschalten.
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-11 – Sway: überflüssige include-Zeile entfernt (Befund 3 korrigiert)

- **Anlass:** Befund 3 der Desktop-Erfassung: `~/.config/sway/config` bindet `/etc/sway/config` ein, das über `layered-include` bereits `~/.config/sway/config.d/*.conf` lädt, und danach noch einmal `include ~/.config/sway/config.d/*`.
- **Änderung:** Zuerst nur lesend geprüft mit `sway -d -C -c ~/.config/sway/config`. Die Annahme im Befund war falsch: Sway lädt keine Datei doppelt, beim zweiten Include meldet es `already included once, won't be included again.` Die zweite Zeile ist also wirkungslos, aber irreführend. Sie wurde entfernt (Sicherung `~/.config/sway/config.bak-2026-12-11`), die Datei enthält jetzt nur noch `include /etc/sway/config`.
- **Ergebnis:** Neuer Lauf von `sway -d -C`: beide eigenen Drop-ins (`50-obsidian-floating.conf`, `outputs.conf`) werden genau einmal geladen, keine Fehler. Am Verhalten ändert sich nichts, deshalb kein `swaymsg reload` nötig. `config/desktop/lenovo-yoga-920-13ikb/` neu erzeugt.
- **Rückweg:** `mv ~/.config/sway/config.bak-2026-12-11 ~/.config/sway/config`
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-11 – Neustart-Test: Display und Tastenwiederholung bleiben

- **Anlass:** Prüfen, ob die beiden Änderungen von heute (Display, Tastenwiederholung) einen echten Boot überstehen.
- **Änderung:** keine am System. Normaler Neustart um 07:42, WLAN dabei eingeschaltet. Zählt nicht als Lauf des WLAN-Tests: Ein Neustart ist kein Poweroff.
- **Ergebnis:**
  - `swaymsg -t get_outputs`: eDP-1 1920×1080, Skalierung 1.5, logisch 1280×720.
  - `swaymsg -t get_inputs`: alle Tastaturen mit `repeat_delay 300`, `repeat_rate 30`.
  - kanshi: `configuration for profile 'mobil' applied`, keine Fehlermeldung im Journal des Boots.
  - Journal des vorherigen Boots endet wie gewohnt bei `systemd-shutdown … Journal stopped`; der Neustart lief ohne Auffälligkeiten.
- **Rückweg:** –
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-11 – Tastenwiederholung wie im Image

- **Anlass:** Befund 2 der Desktop-Erfassung: `/etc/sway/config.d/50-keyboard.conf` ersetzt die Image-Datei, ohne `repeat_delay 300` und `repeat_rate 30` zu übernehmen. Dadurch galten die Sway-Standardwerte (600 ms, 25/s).
- **Änderung:** Zuerst ohne Dateiänderung getestet mit `swaymsg 'input type:keyboard repeat_delay 300'` und `swaymsg 'input type:keyboard repeat_rate 30'`; der Nutzer fand die Werte passend. Danach beide Zeilen in `/etc/sway/config.d/50-keyboard.conf` ergänzt (Sicherung `50-keyboard.conf.bak-2026-12-11` im selben Ordner) und den falschen Kommentar „Identisch zum Image-Default … Kann geloescht werden“ korrigiert: Die Datei enthält auch die Touchpad-Einstellung und darf nicht gelöscht werden. Vom Nutzer mit `sudo install` eingesetzt, danach `swaymsg reload`.
- **Ergebnis:** Nach dem Neuladen laut `swaymsg -t get_inputs` alle Tastaturen bei 300 ms / 30 pro Sekunde; Touchpad weiterhin mit Tippen und natürlichem Scrollen. `config/desktop/lenovo-yoga-920-13ikb/` neu erzeugt.
- **Rückweg:** `sudo mv /etc/sway/config.d/50-keyboard.conf.bak-2026-12-11 /etc/sway/config.d/50-keyboard.conf && swaymsg reload`
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-11 – Display: 4K-Annahme entfernt, Skalierung 1.5 beibehalten

- **Anlass:** Befund 1 der Desktop-Erfassung (Eintrag weiter unten): Das Panel kann nur 1920×1080, die Konfiguration forderte `mode 3840x2160` an, kanshi meldete bei jedem Start einen Fehler.
- **Änderung:**
  - `~/.config/kanshi/config` (Sicherung `config.bak-2026-12-11`): in den Profilen `mobil` und `beamer` `mode 3840x2160` entfernt. Im Profil `beamer` HDMI-A-1 von x=1920 auf x=1280 verschoben, direkt rechts neben eDP-1 (1920 / 1.5 = 1280 logische Pixel). Angewendet mit `kanshictl reload`.
  - `/etc/sway/config.d/70-output.conf` (Sicherung `70-output.conf.bak-2026-12-11` im selben Ordner): `mode 3840x2160@60Hz` entfernt, Kommentar auf Full HD korrigiert. Vom Nutzer mit `sudo install` eingesetzt, danach `swaymsg reload`.
  - Skalierung 1.25 (1536×864 logisch) zwischendurch getestet: dem Nutzer zu klein. Es bleibt bei `scale 1.5`.
- **Ergebnis:** `swaymsg -t get_outputs`: eDP-1 1920×1080, Skalierung 1.5, logisch 1280×720 an Position 0,0. kanshi meldet `configuration for profile 'mobil' applied`, keinen Fehler mehr. `config/desktop/lenovo-yoga-920-13ikb/` neu erzeugt. Das Profil `beamer` ist mit angeschlossenem Beamer noch nicht getestet.
- **Rückweg:**
  ```bash
  sudo mv /etc/sway/config.d/70-output.conf.bak-2026-12-11 /etc/sway/config.d/70-output.conf
  mv ~/.config/kanshi/config.bak-2026-12-11 ~/.config/kanshi/config
  swaymsg reload
  ```
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-11 – shellcheck über Homebrew installiert

- **Anlass:** AGENTS.md verlangt `shellcheck scripts/*.sh` vor jedem Commit; das Werkzeug fehlte auf dem Rechner (weder im System noch in Homebrew oder den Toolbx-Containern).
- **Änderung:** `brew install shellcheck` (Version 0.12.0). Stufe 3 der Installationsreihenfolge, kein Layering.
- **Ergebnis:** `shellcheck scripts/*.sh` läuft ohne Befund (nach Korrektur von `cp -r` zu `cp -R` im neuen Skript).
- **Rückweg:** `brew uninstall shellcheck`
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-11 – Desktop-Konfiguration erfasst (Sway, kanshi, Noctalia)

- **Anlass:** Ist-Zustand der Desktop-Einrichtung festhalten, als Vergleichsbasis für die übrigen Rechner.
- **Änderung:** keine am System. Neues Skript `scripts/collect-desktop-config.sh` ausgeführt, Ergebnis in `config/desktop/lenovo-yoga-920-13ikb/`. Zusätzlich gelesen: `swaymsg -t get_outputs`, `journalctl --user -b` (kanshi), `pgrep swayidle`.
- **Ergebnis:** Sway 1.11, kanshi 1.9.0, noctalia-shell 4.7.7. Auffälligkeiten (nichts davon geändert):
  1. **Display ist Full HD, nicht 4K.** Das Panel (AU Optronics 0x303D) bietet nur 1920×1080. `/etc/sway/config.d/70-output.conf` und das kanshi-Profil `mobil` setzen aber `mode 3840x2160` und `scale 1.5`. kanshi meldet beim Start `output 'eDP-1' doesn't support mode '3840x2160'`. Tatsächlich läuft eDP-1 mit 1920×1080 und Skalierung 1.5, also mit nur 1280×720 logischen Pixeln.
  2. **`/etc/sway/config.d/50-keyboard.conf` ist nicht identisch mit dem Image-Default**, obwohl der Kommentar das sagt. Es fehlen `repeat_delay 300` und `repeat_rate 30`. Weil die Datei die Image-Datei ersetzt, gelten die Sway-Standardwerte für die Tastenwiederholung.
  3. **Eigene Sway-Drop-ins werden doppelt geladen.** `~/.config/sway/config` bindet `/etc/sway/config` ein (das lädt bereits alle drei Schichten) und danach noch einmal `~/.config/sway/config.d/*`.
  4. **Bildschirme an drei Stellen konfiguriert:** `/etc/sway/config.d/70-output.conf`, `~/.config/sway/config.d/outputs.conf` (DP-1 auf 0,0, eDP-1 auf 640,1080) und kanshi. Die Angaben widersprechen sich: Im kanshi-Profil `dock` hat DP-1 2560×1440, die Position in `outputs.conf` passt zu 1920×1080. Im Profil `beamer` liegt HDMI-A-1 bei x=1920, obwohl eDP-1 bei Skalierung 1.5 logisch 2560 (bei 4K) bzw. 1280 (bei Full HD) breit ist. Welche Monitore tatsächlich angeschlossen werden, ist _unbestätigt_.
  5. **Keine Bildschirmsperre bei Inaktivität:** Der swayidle-Slot im Image ist leer (`90-swayidle.conf`), swayidle läuft nicht, und in Noctalia ist `idle.enabled` auf `false`. Gesperrt wird nur beim Suspend (`lockOnSuspend: true`).
  6. Noctalia-Telemetrie ist eingeschaltet (`telemetryEnabled: true`, Standard `false`).
  7. Veraltete Sicherung `~/.config/sway/config.d.bak-20260716/30-borders.conf`, inhaltsgleich mit der Datei im Image.
- **Rückweg:** –
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-11 – WLAN-Test beim Shutdown, Lauf 1: sauber ausgeschaltet

- **Anlass:** Den Verdacht prüfen, dass die WLAN-Firmware (`ath10k`) das Ausschalten blockiert (siehe Eintrag vom 2026-12-10).
- **Änderung:** Heruntergefahren mit `nmcli radio wifi off && systemctl poweroff`. Im Journal belegt: 2026-12-10 08:41:59 `radio-control … wireless-enabled:off`, danach Poweroff; Journal endet wie bisher bei `systemd-shutdown: Sending SIGTERM to remaining processes...`.
- **Ergebnis:** Akku beim Herunterfahren 94 % (Ladegerät angeschlossen, Status `charging`), beim Start am 2026-12-11 06:48 nach rund 22 Stunden 91 %. Laut Nutzer war das Gerät am Morgen kalt. Es war also wirklich ausgeschaltet; bei den Hängern wurde es warm. Ob das Ladegerät über Nacht angeschlossen blieb, ist _unbestätigt_, für dieses Ergebnis aber unerheblich, weil das kalte Gerät den Ausschluss belegt. Ein Lauf allein belegt den Verdacht nicht, der Fehler trat auch vorher nur manchmal auf.
- **Rückweg:** `nmcli radio wifi on` (der Zustand bleibt über den Neustart erhalten, siehe Lauf 2).
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-10 – Diagnose: Gerät schaltet sich nach dem Herunterfahren nicht aus

- **Anlass:** Der Rechner fährt manchmal nicht richtig herunter, läuft die Nacht durch, bis der Akku leer ist, und wird dabei merklich warm.
- **Änderung:** keine, nur lesende Prüfungen: `journalctl --list-boots`, Ende des Journals jedes Boots, `/var/lib/upower/history-charge-*.dat`, `lspci -k`, Kernel-Fehler pro Boot.
- **Ergebnis:**
  - Alle 25 Boots seit 2026-10-17 enden im Journal sauber: `Reached target poweroff.target`, dann `systemd-shutdown: Sending SIGTERM to remaining processes...` und `Journal stopped`. Danach ist nichts mehr protokolliert.
  - Die Akku-Historie zeigt, dass das Gerät trotzdem weitergelaufen ist:
    - 2026-12-09 21:55 heruntergefahren bei 77 %, am 2026-12-10 07:17 gestartet bei 6 %. Das sind 71 % in 9,4 Stunden, also deutlich mehr als im ausgeschalteten Zustand.
    - 2026-12-04 18:24 heruntergefahren bei 92 %, am 2026-12-06 21:09 mit leerem Akku gestartet. Wahrscheinlich derselbe Fehler, _unbestätigt_.
  - Der Hänger liegt also in der späten Shutdown-Phase: nach `systemd-shutdown` (Prozesse beenden, Dateisysteme aushängen) oder beim Poweroff durch Kernel bzw. Firmware.
  - Verdacht (_unbestätigt_): WLAN-Firmware. Der `ath10k_pci`-Treiber (QCA6174) meldet in fast jedem Boot einen Timeout (`failed to remove key … (-110)`), auch in den beiden betroffenen Boots. Eine hängende WLAN-Firmware kann das Ausschalten blockieren.
  - Suspend über den Deckel (`s2idle`) funktionierte am 2026-12-09 zweimal ohne Fehler. Er ist nicht die Ursache für die leeren Nächte.
- **Rückweg:** –
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-10 – Bestandsaufnahme ergänzt

- **Anlass:** Ist-Zustand vollständig erfassen.
- **Änderung:** keine, nur lesend: `rpm-ostree status`, `rpm-ostree kargs`, `flatpak list --app`, `toolbox list`, `distrobox list`, `command -v brew`.
- **Ergebnis:** Steckbrief ergänzt um Rollback-Deployment (Fedora Sway Atomic 44.20260724.0, Standard-Image), Kernel-Argumente (keine eigenen), 20 Flatpaks (`config/flatpak/lenovo-yoga-920-13ikb.list`), 5 Toolbx-Container, Homebrew vorhanden, Distrobox nicht installiert.
- **Rückweg:** –
- **Image-Stand:** `quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0

### 2026-12-10 – Erfassung

- **Anlass:** Rechner ins Repository aufgenommen
- **Änderung:** keine, nur Bestandsaufnahme mit `hostnamectl | grep -iE "hardware (vendor|model)|operating system|kernel"` und `rpm-ostree status --booted`
- **Ergebnis:** Steckbrief angelegt. Rolle: Linux-Entwicklungssystem. Hardware: Lenovo YOGA 920-13IKB; OS: Fedora Linux 44.20260714.0 (Sway Atomic); Kernel: 7.1.3-200.fc44.x86_64. Läuft auf dem eigenen Image `noctarow` aus dem lokalen Podman-Speicher, ohne Signaturprüfung. Keine gelayerten Pakete.
- **Rückweg:** –
- **Image-Stand:** `ostree-unverified-image:containers-storage:quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0 (2026-08-14T17:33:07Z)
