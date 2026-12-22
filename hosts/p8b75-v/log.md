# Logbuch: p8b75-v

Neueste Einträge oben. Format siehe [AGENTS.md, Abschnitt 7](../../AGENTS.md#7-logbuch-format).

### 2026-12-22 – NoctaRow-Image mit Noctalia-Greeter aktiviert

- **Anlass:** Der Greeter war nur zum Test gelayert und soll fest ins Image.
- **Änderung:** in NoctaRow (vom Agenten, Commit `31b09d2`): `greetd` und `noctalia-greeter` im Basis-Image, `greetd` statt SDDM eingeschaltet, `greeter.toml` als Vorgabe und je Rechner, `PATH` über `/usr/lib/environment.d/10-path.conf`. SDDM bleibt als Rückweg installiert. `localhost/noctarow:45` und `localhost/noctarow-displaylink:45` neu gebaut. Vom Nutzer aktiviert: altes Deployment gepinnt, `noctarow to-root --image noctarow-displaylink`, `greeter.toml` nach `/etc/noctalia-greeter/`, `sudo rpm-ostree upgrade --uninstall=greetd --uninstall=noctalia-greeter --uninstall=terra-release`, Neustart. Aussehen mit `noctalia msg greeter-sync` übernommen.
- **Befund:** Ein im Build angelegter Benutzer landet in `/etc/passwd`. Auf Rechnern mit lokal geänderter Datei käme er womöglich nicht an. Er wird deshalb nach `/usr/lib/passwd` verschoben, wie `sddm`.
- **Ergebnis:** Im Container geprüft: Benutzer, tmpfiles (auch mit vorhandenen Dateien und anderer UID), Presets, `PATH`, evdi-Modul, `oo7-daemon`. Nach dem Neustart: keine `LayeredPackages`, Anmeldung und `PATH` in Ordnung, Monitore im Greeter laut Journal wie unter Sway angeordnet (Skalierung 1,5), Synchronisierung vom Nutzer bestätigt.
- **Offen:** Die Gruppe „Greeter“ fehlt in den Noctalia-Einstellungen, Ursache _unbestätigt_. „Device or resource busy“ steht weiter im Journal. `user@961.service` (Greeter-Benutzer) und `systemd-remount-fs.service` schlagen fehl, beide auch schon vor diesem Image.
- **Aufgeräumt:** Reste vom Test am 2026-12-22 vom Nutzer gelöscht und geprüft: `/etc/tmpfiles.d/noctalia-greeter.conf` (das Paket bringt dieselbe Regel mit) und `/etc/yum.repos.d/terra.repo`.
- **Rückweg:** `rpm-ostree rollback` und Neustart, oder das gepinnte Deployment mit gelayertem Greeter im GRUB-Menü wählen.
- **Image-Stand:** `localhost/noctarow-displaylink:45`, Version 45.20261221.0, gebaut 2026-12-22

### 2026-12-22 – Nach Wechsel auf den Noctalia-Greeter: `zoxide` nicht gefunden

- **Anlass:** Der Nutzer hat den Anmeldebildschirm von SDDM auf `noctalia-greeter` (über `greetd`) umgestellt. Seitdem meldet Nushell bei jedem Verzeichniswechsel „Command `zoxide` not found“.
- **Vorgefundener Zustand:** `greetd`, `noctalia-greeter` und `terra-release` sind gelayert, `greetd.service` ist eingeschaltet, `sddm.service` ausgeschaltet. In `/etc/greetd/config.toml` steht `command = "/usr/bin/noctalia-greeter-session"`. Grund laut Nutzer: Nach dem Wechsel auf Noctalia 5 soll auch der Greeter von Noctalia kommen. Das Layering ist nur ein Test; der Greeter soll mit fester Konfiguration ins NoctaRow-Image.
- **Ursache:** Die Pfade zu `~/.local/bin` und Homebrew stehen nur in `~/.bash_profile` und `~/.bashrc`. `greetd` liest beim Sitzungsstart `/etc/profile` und `~/.profile` (gibt es hier nicht), aber nicht `~/.bash_profile`. Sway, foot und Nushell liefen deshalb mit `PATH=/usr/local/bin:/usr/bin:/usr/local/sbin`.
- **Änderung:** `~/.config/environment.d/10-path.conf` (vorhanden seit 08:33, nach der letzten Anmeldung, nur mit `~/.local/bin`) vom Agenten um Homebrew ergänzt. Homebrew steht hinten, damit es Systemprogramme nicht verdeckt. `start-sway` liest environment.d. Kopie unter `config/desktop/p8b75-v/`.
- **Ergebnis:** Simuliert mit dem Generator, den `start-sway` aufruft, und Nushell in leerer Umgebung: `zoxide` startet. Nach der Neuanmeldung um 10:45 vom Nutzer bestätigt; `~/.local/bin` und Homebrew stehen im `PATH` der Sitzung. Der Schlüsselbund wird auch über `greetd` entsperrt (Journal: „Successfully sent secret to oo7 daemon“).
- **Befund Greeter:** Er ordnet die Monitore nach Anschlussnamen an (`DVI-I-1`, `HDMI-A-1`, `VGA-1`, Skalierung 1). Sway nutzt `VGA-1`, `HDMI-A-1`, `DVI-I-1` mit Skalierung 1,5. Im Journal stehen dazu Meldungen „Atomic commit failed: Device or resource busy“ für `HDMI-A-1` und `VGA-1`; die Anmeldung klappt trotzdem, die Ursache ist _unbestätigt_.
- **Rückweg:** In `10-path.conf` nur `PATH=$HOME/.local/bin:$PATH` stehen lassen, neu anmelden. Zurück zu SDDM: `sudo systemctl disable greetd.service`, `sudo systemctl enable sddm.service`, Neustart.
- **Image-Stand:** `localhost/noctarow-displaylink:45`, Version 45.20261221.0

### 2026-12-22 – Noctalia 5: Uhr mit Datum, foot als Standard-Terminal

- **Anlass:** Wunsch des Nutzers: In der Mitte der Leiste sollen Uhrzeit, Wochentag und Datum stehen, und das Standard-Terminal soll wieder foot sein.
- **Befund Terminal:** In v4 stand in Noctalia `terminalCommand = "alacritty -e"` (alacritty ist nicht installiert). Noctalia 5 hat dafür keine Einstellung mehr. Es nimmt `$TERMINAL`, sonst das erste vorhandene Programm aus x-terminal-emulator, ghostty, kitty, alacritty, wezterm und foot. `$TERMINAL` war nicht gesetzt. Sway startet mit `Mod+Return` schon foot (`/etc/sway/config`). In gsettings steht `xdg-terminal-exec`, das Programm ist aber nicht installiert.
- **Änderung:** vom Agenten ausgeführt:
  - `~/.config/noctalia/config.toml`: `[widget.clock]` mit `format = "{:L%H:%M  ·  %A, %d.%m.%Y}"` (`L` für deutsche Wochentage).
  - `~/.config/environment.d/90-terminal.conf` neu: `TERMINAL=foot`. `start-sway` liest environment.d, deshalb gilt die Variable für Sway und alles, was Sway startet.
  - `~/.config/xdg-terminals.list` neu: `foot.desktop` (für Programme, die die xdg-terminal-exec-Vorgabe lesen).
  - Kopien unter `config/desktop/p8b75-v/home/.config/`, die `config.toml` auch in NoctaRow `hosts/dozenten-pc/noctalia.toml`.
- **Ergebnis:** Screenshot der Leiste: „07:39 · Dienstag, 22.12.2026“. `TERMINAL` wirkt erst nach der nächsten Anmeldung. _Unbestätigt:_ welches Terminal Noctalia beim Start von Terminal-Programmen danach nimmt; ebenso, was Thunar bei „Terminal hier öffnen“ startet (exo hat keine Helfer-Definitionen installiert).
- **Rückweg:** `[widget.clock]` aus der `config.toml` löschen; `rm ~/.config/environment.d/90-terminal.conf ~/.config/xdg-terminals.list`, danach neu anmelden.
- **Image-Stand:** `localhost/noctarow-displaylink:45`, Version 45.20261221.0

### 2026-12-22 – Noctalia 5: Kontrollzentrum rechts und schmaler

- **Anlass:** Wunsch des Nutzers: Das Menü der Eule (Kontrollzentrum) soll rechts und etwas kleiner erscheinen. Bisher war es an die Leiste angedockt und erschien mittig.
- **Änderung:** vom Agenten ausgeführt, in `~/.config/noctalia/config.toml`: `[shell.panel]` `control_center_placement = "floating"`, `control_center_position = "top_right"`; `[control_center]` `width = 560` (Standard 700). Auch nach `config/desktop/p8b75-v/` und NoctaRow `hosts/dozenten-pc/noctalia.toml` kopiert.
- **Ergebnis:** Nach `noctalia msg panel-open control-center` zeigt der Screenshot das Menü oben rechts unter der Leiste und schmaler. `noctalia config validate` prüft die Werte für die Position nicht (auch `bogus` gilt als gültig); `top_right` wirkt aber, wie der Screenshot zeigt.
- **Rückweg:** Abschnitte `[shell.panel]` und `[control_center]` aus der `config.toml` löschen.
- **Image-Stand:** `localhost/noctarow-displaylink:45`, Version 45.20261221.0

### 2026-12-22 – Noctalia 5: Leiste und Dock wie unter v4

- **Anlass:** Nach dem Wechsel auf Noctalia 5 sah die Oberfläche anders aus als unter v4. Wunsch des Nutzers: obere Leiste über die ganze Breite und etwas schmaler, links die Rakete statt der Lupe, rechts nur die Eule (Kontrollzentrum), Dock etwas kleiner und nur mit laufenden Programmen des jeweiligen Monitors.
- **Änderung:** vom Agenten ausgeführt, in `~/.config/noctalia/config.toml` (Sicherung `config.toml.bak-2026-12-22`):
  - `[bar.default]`: `thickness = 28` (Standard 34), `margin_ends = 0`, alle `radius*` auf 0, `end = ["control-center"]`. Die Uhr in der Mitte bleibt.
  - `[widget.launcher]`: `glyph = "rocket"`.
  - `[dock]`: `icon_size = 40` (Standard 48), `pinned = []`, `show_running = true`, `active_monitor_only = true`.
  - Gleiche Datei nach `config/desktop/p8b75-v/` und NoctaRow `hosts/dozenten-pc/noctalia.toml` kopiert (dort nicht committet).
- **Ergebnis:** `noctalia config validate` meldet keine Fehler, Noctalia lädt die Datei ohne Neustart. Screenshots mit `grim`: Leiste über die ganze Breite, links Rakete, Mitte Uhr, rechts Eule. Das Dock zeigt auf dem Monitor mit dem Terminal nur das Terminal, auf einem Monitor ohne Fenster bleibt es leer. _Unbestätigt:_ ob `active_monitor_only` nach dem Monitor des Docks filtert oder nach dem Monitor mit dem Fokus. Ein Fenster auf einem anderen Monitor als dem mit dem Fokus wurde nicht geprüft.
- **Rückweg:** `cp ~/.config/noctalia/config.toml.bak-2026-12-22 ~/.config/noctalia/config.toml` (Noctalia lädt sie automatisch neu).
- **Image-Stand:** `localhost/noctarow-displaylink:45`, Version 45.20261221.0

### 2026-12-21 – Schlüsselbund unter Fedora 45 eingeschaltet (`oo7-daemon`)

- **Anlass:** `git push` scheiterte, `gh auth status` meldet „Bad credentials“. Die GitHub-Anmeldung liegt im Schlüsselbund, nicht in `~/.config/gh/hosts.yml`.
- **Ursache:** Fedora 45 liefert statt `gnome-keyring` den Nachfolger `oo7-daemon`. PAM übergibt das Passwort bei der Anmeldung richtig, aber `oo7-daemon.service` ist nicht eingeschaltet (`disabled; preset: disabled`). Journal: „Timed out after 120s, no daemon connected“. Betroffen sind alle Programme, die den Schlüsselbund nutzen.
- **Änderung:** vom Nutzer ausgeführt: `~/.local/share/keyrings/` nach `~/.local/share/keyrings.bak-2026-12-21` gesichert, `systemctl --user enable oo7-daemon.service`, neue Anmeldung mit `gh auth login`.
- **Ergebnis:** Seit der Neuanmeldung am Desktop um 15:03 läuft `oo7-daemon` und hat den alten Schlüsselbund übernommen (`keyrings/v1/login.keyring`, dazu `login.keyring.migrated`; das alte `login.keyring` ist noch da). `gh` liest eine alte Anmeldung wieder aus dem Schlüsselbund und meldet sie als gültig.
- **Nebenwirkung:** Vor der Neuanmeldung hatte `gh auth login` ein Token unverschlüsselt in `~/.config/gh/hosts.yml` abgelegt. Das Konto muss deshalb mit `gh auth logout --no-revoke` und `gh auth login` neu angemeldet werden; danach darf in der Datei kein `access_token` mehr stehen.
- **Rückweg:** `systemctl --user disable oo7-daemon.service`, Sicherung `~/.local/share/keyrings.bak-2026-12-21` zurückkopieren.
- **Image-Stand:** `localhost/noctarow-displaylink:45`, Version 45.20261221.0

### 2026-12-21 – DisplayLink-Monitor bleibt nach dem Aufwecken dunkel

- **Anlass:** Nach dem ersten Ruhezustand unter Fedora 45 blieb der rechte Monitor (`DVI-I-1`) aus. Unter Fedora 44 kam er nach dem Aufwachen von selbst zurück (Journal, vier Fälle).
- **Ursache:** Schaltet Sway 1.12 alle Ausgaben zusammen ein, scheitert DisplayLink mit „Backend commit failed“. Das passiert auch ohne Ruhezustand und ohne Noctalia (`swaymsg 'output * power off'`, dann `power on`). Ein zweites `power on` klappt. Warum der erste Versuch scheitert, ist _unbestätigt_.
- **Änderung:** vom Agenten ausgeführt:
  - `~/.config/sway/scripts/displays-on.sh` neu: wartet nach dem Aufwecken und wiederholt `power on`, bis alle Ausgaben an sind (höchstens 20 Versuche im Sekundenabstand).
  - `~/.config/noctalia/config.toml`: `resume_command` in `[idle.behavior.screen-off]` ruft das Skript auf.
  - Die sechs angepinnten Programme aus v4 in `[shell.launcher]` der `config.toml` übernommen.
  - Beides auch in NoctaRow (`hosts/dozenten-pc/`). `scripts/collect-desktop-config.sh` kennt jetzt Noctalia 5, Konfiguration neu gesammelt.
- **Ergebnis:** Mit kurz auf 6 s gesetzter Abschaltzeit getestet: Alle drei Monitore gingen aus und nach einer Mausbewegung wieder an. Der Nutzer hat danach den Ruhezustand von Hand eingeleitet (14:44): Alle Monitore kamen beim Aufwachen zurück, laut Journal ging DisplayLink eine Sekunde später an. Der Ablauf Leerlauf, dann automatischer Ruhezustand wurde nicht noch einmal abgewartet. Wer die Monitore ohne Leerlauf abschaltet, muss das Skript selbst aufrufen.
- **Rückweg:** Zeile `resume_command` aus der `config.toml` löschen und das Skript entfernen.
- **Image-Stand:** `localhost/noctarow-displaylink:45`, Version 45.20261221.0

### 2026-12-21 – Wechsel auf Fedora 45

- **Anlass:** Auftrag des Nutzers, Vorbereitung siehe Eintrag darunter.
- **Änderung:** vom Nutzer ausgeführt: altes Deployment gepinnt, Image mit `noctarow to-root` in den Root-Speicher kopiert, `sudo bootc switch --transport containers-storage localhost/noctarow-displaylink:45`, Neustart um 13:40.
- **Ergebnis:** Fedora 45.20261221.0 mit Kernel 7.3.9 gebootet, Sway 1.12 und Noctalia 5.8.0 laufen, `displaylink-driver.service` ist aktiv, nach dem Start drei Monitore. `systemd-remount-fs.service` schlägt fehl, das war unter Fedora 44 schon so.
- **Rückweg:** im GRUB-Menü das gepinnte Deployment 44.20260908.0 wählen oder `sudo bootc rollback` und neu starten.
- **Image-Stand:** `localhost/noctarow-displaylink:45`, Version 45.20261221.0

### 2026-12-21 – Image für Fedora 45 mit Noctalia 5 gebaut

- **Anlass:** Der Nutzer möchte diesen Rechner vor der Rückgabe auf Fedora 45 bringen. Das ersetzt die Entscheidung vom 2026-12-15, das Image nicht mehr zu aktualisieren.
- **Entscheidung (Nutzer):** Noctalia 5 statt v4. Version 5.8.0 liegt inzwischen regulär in den Fedora-45-Updates. `noctalia-legacy` (v4) gibt es in Terra 45 nicht, und das alte `noctalia-qs` ist an Qt 6.11 gebunden (Fedora 45: 6.12).
- **Änderung:** vom Agenten ausgeführt, das laufende Deployment ist unverändert:
  - Projekt NoctaRow, lokaler Branch `fedora-45` (nicht committet): Basis `sway-atomic:45`, `noctalia` aus Fedora statt Terra, Autostart `exec noctalia`, `evdi`-Version aus dem Paket abgeleitet, Copr-Schlüssel wird importiert.
  - Gebaut mit `podman build` (ohne Root): `localhost/noctarow:45` und `localhost/noctarow-displaylink:45`.
  - `~/.config/noctalia/config.toml` neu angelegt, von Hand aus den v4-Einstellungen übertragen (Catppuccin dunkel, Leiste, Sperre und Bildschirm aus nach 5 min, Ruhezustand nach 30 min). Nicht übertragen: Details einzelner Leistenelemente; die angepinnten Programme im Starter folgten im Eintrag darüber. v4 liest weiter `settings.json`.
- **Ergebnis:** Image 45.20261221.0, Kernel 7.3.9-300.fc45, Sway 1.12, Noctalia 5.8.0, `displaylink` 1.15.1; `evdi` passt laut `modinfo` zum Kernel, `DisplayLinkManager` hat alle Bibliotheken, `bootc container lint` meldet zwei Warnungen, keine Fehler. Sway und Noctalia starten im Container (headless), Leiste und Starter per Screenshot geprüft. _Unbestätigt_ bis zum Neustart: dritter Monitor, Anmeldung, Sperrbildschirm.
- **Gescheitert:** Der erste Build brach bei `rpm -i displaylink` ab („does not verify … NOKEY“). Ab Fedora 45 lehnt `rpm` Pakete mit unbekanntem Schlüssel ab. Lösung: `rpm --import` des Copr-Schlüssels, Prüfung bleibt an.
- **Rückweg:** Images: `podman rmi localhost/noctarow-displaylink:45 localhost/noctarow:45`; Konfiguration: `rm ~/.config/noctalia/config.toml`. Nach dem Wechsel: `sudo bootc rollback` und neu starten, oder im GRUB-Menü das alte Deployment wählen.
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, keine gelayerten Pakete

### 2026-12-15 – Image-Update bewusst ausgesetzt

- **Anlass:** Befund 2 der Erfassung (Image seit 2026-09-08 nicht aktualisiert). Im Eintrag „Befunde der Erfassung mit dem Nutzer geklärt“ stand dazu „hängt noch, Ursache offen“.
- **Änderung:** keine. Klarstellung des Nutzers: Es gibt kein technisches Problem. Er hat das Image nur nicht weiter aktualisiert, weil auf diesem System alles läuft. Der Rechner wird Ende Dezember 2026 zurückgegeben.
- **Ergebnis:** Befund 2 ist erledigt. Bis zur Rückgabe wird das Image nicht aktualisiert.
- **Rückweg:** entfällt.
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, keine gelayerten Pakete

### 2026-12-15 – `agy` und doppelte Bazaar-Installation entfernt

- **Anlass:** Befunde 4 und 5 der Erfassung. Ein dritter KI-Agent neben Claude Code und opencode wird nicht gebraucht (wie auf dem Yoga am 2026-12-12). Bazaar war systemweit und für den Benutzer installiert, beide in Version 0.9.7.
- **Änderung:** vom Agenten ausgeführt:
  ```bash
  rm ~/.local/bin/agy                    # Antigravity CLI 1.1.14, 198 MB
  rmdir ~/.cache/antigravity             # leerer Cache-Ordner
  flatpak uninstall --user -y io.github.kolunmi.Bazaar
  ```
  Die systemweite Installation von Bazaar bleibt (wie auf dem Yoga). `~/.gemini/` (18 MB) bleibt ebenfalls, wie auf dem Yoga.
- **Ergebnis:** `~/.local/bin/agy` und `~/.cache/antigravity` gibt es nicht mehr. `flatpak list --app` zeigt Bazaar nur noch als `system`. Die Daten in `~/.var/app/io.github.kolunmi.Bazaar/` sind unverändert, weil beide Installationen sie gemeinsam nutzen.
- **Rückweg:** `flatpak install --user flathub io.github.kolunmi.Bazaar`; Antigravity CLI neu installieren.
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, keine gelayerten Pakete

### 2026-12-15 – Reste von `wezterm` entfernt

- **Anlass:** Nach dem Entfernen von `wezterm` waren die Copr-Paketquelle und die Konfiguration übrig. Der Nutzer wollte beides weg haben.
- **Änderung:**
  - `~/.config/wezterm/` (nur `wezterm.lua`, 11 Zeilen: ohne Fensterrahmen und Tableiste, Farbschema Solarized Light, Nushell als Shell) mit `gio trash ~/.config/wezterm` in den Papierkorb verschoben (vom Agenten ausgeführt).
  - `/etc/yum.repos.d/_copr:copr.fedorainfracloud.org:wezfurlong:wezterm-nightly.repo` mit `sudo rm` gelöscht (vom Nutzer ausgeführt). Die Datei gehörte zu keinem Paket (`rpm -qf`) und lag nicht im Image, war also am 2026-10-06 von Hand angelegt worden. Die vorgeschlagene Sicherung nach `~/wezterm-nightly.repo.bak` existiert nicht.
- **Ergebnis:** In `/etc/yum.repos.d/` und `~/.config/` gibt es keinen Eintrag mit `wezterm` mehr. Der Ordner liegt in `~/.local/share/Trash/files/wezterm`.
- **Rückweg:**
  - Konfiguration: `mv ~/.local/share/Trash/files/wezterm ~/.config/wezterm` (solange der Papierkorb nicht geleert ist).
  - Paketquelle: neu von Copr laden (_unbestätigt_, ob der Inhalt genau der alten Datei entspricht):
    ```bash
    sudo curl -o "/etc/yum.repos.d/_copr:copr.fedorainfracloud.org:wezfurlong:wezterm-nightly.repo" \
      https://copr.fedorainfracloud.org/coprs/wezfurlong/wezterm-nightly/repo/fedora-44/wezfurlong-wezterm-nightly-fedora-44.repo
    ```
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, keine gelayerten Pakete

### 2026-12-15 – `wezterm` entfernt, `shellcheck` installiert

- **Anlass:** Befund 1 der Erfassung: `wezterm` war gelayert und wird nicht mehr gebraucht (Rio ist vorhanden). `shellcheck` fehlte für die Prüfung vor dem Commit (AGENTS.md, Abschnitt 10).
- **Änderung:** vom Nutzer in einem eigenen Terminal ausgeführt:
  ```bash
  rpm-ostree uninstall wezterm
  systemctl reboot
  brew install shellcheck
  ```
  Laut Journal lief die Transaktion `PkgChange` von 08:00:47 bis 08:01:20 erfolgreich, Neustart um 08:06.
- **Ergebnis:** `rpm-ostree status`: Das gebootete Deployment hat keine `LayeredPackages` mehr, das Rollback-Deployment enthält noch `wezterm`. `rpm -q wezterm` meldet „nicht installiert“. `shellcheck` 0.12.0 läuft, `shellcheck scripts/*.sh` ohne Befund. Übrig bleiben die Copr-Datei `wezterm-nightly` in `/etc/yum.repos.d/` und `~/.config/wezterm/`.
- **Rückweg:** `rpm-ostree rollback` und neu starten (bringt `wezterm` zurück); `brew uninstall shellcheck`.
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, keine gelayerten Pakete

### 2026-12-15 – Befunde der Erfassung mit dem Nutzer geklärt

- **Anlass:** Fragen aus der Erfassung (Eintrag darunter).
- **Änderung:** nur Dokumentation und Repository, am Rechner nichts:
  - **Rolle:** Dozentendesktop. Von Interesse ist vor allem der Anschluss des dritten Monitors. Dazu lesend ausgewertet: `systemctl status displaylink-driver.service`, `lsusb -t`, `lsusb -v`, `modinfo evdi`, `rpm -qi displaylink`, `journalctl -b`. Ergebnis im Steckbrief unter „Dritter Monitor über DisplayLink“.
  - **`wezterm`:** wird nicht mehr gebraucht und soll entfernt werden (Befund 1). Der Befehl liegt beim Nutzer, Eintrag folgt.
  - **Image-Update:** hängt noch, Ursache offen (Befund 2).
  - **Erste SSD (`sda`):** enthält das System, mit dem der Rechner übergeben wird. Die zweite SSD (`sdb`, Fedora Sway Atomic) baut der Nutzer bei der Rückgabe aus.
  - **Sammelskript (Befund 6) behoben:** `scripts/collect-desktop-config.sh` erkennt jetzt auch das Paket `noctalia-legacy` (`versions.txt`, Zeile `noctalia:` statt `noctalia-shell:`) und kopiert `~/.config/sway/scripts/`. Danach neu gesammelt, `collabora-start.nu` liegt jetzt in `config/desktop/p8b75-v/`.
- **Ergebnis:** `versions.txt` zeigt `noctalia-legacy-4.7.7-3.fc44.x86_64`; `sway-user-extra-entries.txt` entfällt, weil `scripts` jetzt mitkopiert wird.
- **Rückweg:** `git revert` des Commits.
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, `LayeredPackages: wezterm`

### 2026-12-15 – Erfassung

- **Anlass:** Rechner ins Repository aufgenommen. Der Agent lief direkt auf diesem Rechner und hat die lesenden Befehle selbst ausgeführt.
- **Änderung:** keine am Rechner, nur Bestandsaufnahme:
  `hostnamectl`, `rpm-ostree status -v`, `rpm-ostree kargs`, `lspci`, `lsusb`, `lsblk`, `lscpu`, `free`, `mokutil --sb-state`, `flatpak list --app`, `toolbox list`, `podman images`, `brew bundle dump`, `swaymsg -t get_outputs`, `rpm -qi wezterm`, `systemctl list-timers`.
  Danach `scripts/collect-desktop-config.sh` → `config/desktop/p8b75-v/`; Flatpak-Liste und Brewfile nach `config/`.
- **Ergebnis:** Steckbrief angelegt. Befunde:
  1. **Gelayertes Paket `wezterm`** (Nightly aus Copr, seit 2026-10-06), Grund _unbestätigt_. Widerspricht der Reihenfolge in AGENTS.md, Abschnitt 5, solange keine Begründung vorliegt.
  2. **Image seit 2026-09-08 nicht aktualisiert**, Name `localhost/noctarow-displaylink:44`. Kein Update-Timer für Image oder Flatpaks.
  3. **Rollback-Deployment** ist dasselbe Image ohne `wezterm`, kein Fedora-Standard-Image als Rückweg.
  4. **Bazaar doppelt** installiert (System und Benutzer).
  5. **`agy`** liegt noch in `~/.local/bin/` (auf dem Yoga entfernt), `zoxide` doppelt (0.10.0 in `~/.local/bin/` und über Homebrew).
  6. **Sammelskript:** `versions.txt` meldet Noctalia als „nicht installiert“, weil das Paket hier `noctalia-legacy` heißt; `~/.config/sway/scripts/` wird nicht mitkopiert.
  7. **kanshi** installiert, aber ohne Konfiguration; die Monitoranordnung steht fest in `~/.config/sway/config.d/outputs.conf`.
- **Rückweg:** entfällt.
- **Image-Stand:** `localhost/noctarow-displaylink:44`, Version 44.20260908.0, `LayeredPackages: wezterm`
