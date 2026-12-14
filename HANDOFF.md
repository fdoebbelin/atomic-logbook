# HANDOFF

Übergabe zwischen Sitzungen. Wird **am Ende jeder Sitzung** aktualisiert: „Aktueller Stand“ und „Nächste Schritte“ werden überschrieben, der „Verlauf“ bekommt oben eine Zeile dazu.

**Letzte Aktualisierung:** 2026-12-14

## Aktueller Stand

- **Repository:** Grundgerüst steht (`README.md`/`README.de.md`, `AGENTS.md`, `CLAUDE.md`, `HANDOFF.md`, `scripts/machine-id.sh`, `hosts/_template/`). Liegt öffentlich auf GitHub: https://github.com/fdoebbelin/atomic-logbook, Beschreibung und Topics gesetzt. Arbeitsbaum sauber, `main` = `origin/main`.
- **Erfasst (1 von 4): `lenovo-yoga-920-13ikb`** – Linux-Entwicklungssystem.
  - Fedora Sway Atomic auf dem eigenen Image `quay.io/metarow/noctarow:44-amd64` (Version 44.20260714.0), geladen aus `containers-storage` ohne Signaturprüfung. `noctarow` ist ein eigenes Projekt des Nutzers (Firmen-Account `metarow`). Rollback-Deployment: Fedora-Standard-Image `sway-atomic:44` (44.20260724.0).
  - Desktop-Konfiguration (Sway, kanshi, Noctalia, Flatpak-Overrides, Standardprogramme) erfasst in `config/desktop/lenovo-yoga-920-13ikb/`, mit sieben Befunden im Logbuch vom 2026-12-11. Befund 1 (Display Full HD statt 4K, Skalierung bleibt 1.5) und Befund 2 (Tastenwiederholung) sind behoben und nach einem Neustart bestätigt. Befund 3 war ein Fehlalarm (Sway lädt nichts doppelt), die überflüssige Zeile ist entfernt. Befund 5 (Bildschirmsperre) ist über Noctalia eingerichtet, Wirkung im Betrieb noch _unbestätigt_. Befund 4 ist zurückgestellt, bis der Nutzer im Büro ist (Monitore dort auslesen). Befunde 6 (Telemetrie aus) und 7 (alte Sicherung gelöscht) erledigt. Offen nur noch 4.
  - Keine gelayerten Pakete, keine eigenen Kernel-Argumente, 17 Flatpaks (`config/flatpak/lenovo-yoga-920-13ikb.list`), 7 Toolbx-Container (Pakete im Steckbrief; Zweck von `codekasten` noch _unbestätigt_, die übrigen sechs bleiben), 19 Homebrew-Programme (`config/brew/lenovo-yoga-920-13ikb.Brewfile`), weitere Programme im Home-Verzeichnis (Tabelle im Steckbrief).
  - **Offenes Problem:** schaltet sich nach dem Shutdown manchmal nicht aus (siehe Bekannte Probleme). WLAN-Test läuft: Lauf 1 (2026-12-10 → 2026-12-11, 94 % → 91 %, Gerät kalt), Lauf 2 (2026-12-11 → 2026-12-12, ohne Ladegerät 80 % → 79 %) und Lauf 3 (2026-12-12 → 2026-12-13, ohne Ladegerät 65 % → 64 % in 36 Stunden) sauber ausgeschaltet. 3 Läufe, 0 Hänger, noch nicht aussagekräftig.
- **Noch nicht erfasst (3):** zwei Dozentenrechner (Nutzung endet Ende Dezember 2026) und ein KI-PC mit NVIDIA-Grafikkarte. Basis jeweils Fedora Sway Atomic oder Bluefin, _unbestätigt_ welche.
- **Chatprotokolle:** `2026-12-10 Atomic-Logbook Yoga 920 erfasst.md` und `2026-12-12 Atomic-Logbook Yoga 920 Software erfasst.md` sind ausgewertet und liegen im Archiv der Poststelle (`../00-Poststelle/archiv/chat-protokolle/`). Chatprotokolle können persönliche Angaben enthalten und gehören deshalb nicht in dieses öffentliche Repository. Erkenntnisse daraus stehen als Zettel ohne persönliche Angaben in `knowledge`.
- **Hinweis für Agenten: Befehle für den Nutzer in nushell-Syntax** (seit 2026-12-11), nicht in Bash: keine `&&`, keine Heredocs, `$env.HOME` statt `$HOME`. Skripte in `scripts/` bleiben Bash. `sudo` braucht ein eigenes Terminal, über das `!`-Präfix von Claude Code funktioniert es nicht.
- **Hinweis für Agenten:** Der Agent lief in dieser Sitzung direkt auf `lenovo-yoga-920-13ikb` und hat lesende Befehle selbst ausgeführt. Vorher mit `hostnamectl` prüfen, ob das noch zutrifft. Auf anderen Rechnern gibt der Nutzer die Ausgaben weiter.

## Nächste Schritte

0. **Yoga: Flatpak-Timer ohne Netz prüfen (nebenbei).** Das Nachholen nach dem Start ist bestätigt (2026-12-13). Noch offen: Wiederholt er den Lauf, solange das WLAN aus ist? Dazu nach dem ersten Start eines Tages das WLAN mindestens zehn Minuten aus lassen, dann lesen mit `journalctl -b -u flatpak-auto-update.service`.
0. **Desktop-Befunde am Yoga beheben:** mit dem Nutzer einzeln durchgehen (Logbuch 2026-12-11), Befunde 1–3 und 5–7 sind erledigt. Befund 4 (Bildschirme an drei Stellen konfiguriert) erst im Büro: dort mit angeschlossenen Monitoren `swaymsg -t get_outputs` auslesen und alles in kanshi zusammenführen. Befund 5 im Betrieb prüfen: sperrt nach 5 min, schläft auf Akku nach 30 min, am Netzteil nicht. Jede Änderung mit Rückweg ins Logbuch, danach `scripts/collect-desktop-config.sh` erneut ausführen. `shellcheck` ist jetzt über Homebrew installiert.
1. **`lenovo-yoga-920-13ikb`: WLAN-Verdacht beim Shutdown-Hänger testen.** Der Nutzer fährt über einige Abende so herunter:

   ```bash
   nmcli radio wifi off && systemctl poweroff
   ```

   Bisher: 3 Läufe ausgewertet, 0 Hänger. Achtung: Das Ausschalten des WLANs bleibt über den Neustart erhalten, nach dem Start `nmcli radio wifi on`. Befehl in nushell: `nmcli radio wifi off; systemctl poweroff`. Am besten ohne Ladegerät, sonst ist ein Hänger am Akkustand nicht erkennbar (Wärme ist dann das einzige Zeichen).
   Beim Plymouth-Logo `Esc` drücken, um die Textausgabe zu sehen. Hängt er, ein Foto der letzten Zeilen machen. Rückweg: `nmcli radio wifi on`.
   Auswerten: Akkustand vor dem Shutdown und beim nächsten Start aus `/var/lib/upower/history-charge-*.dat` lesen (Spalte 1 Unix-Zeit, Spalte 2 Prozent; die Zeile `0 unknown` beim Boot ignorieren). Ergebnis jeder Nacht ins Logbuch eintragen, auch wenn nichts auffällt.
   Hält der Verdacht, sind weitere Ideen (alle _unbestätigt_): `ath10k_pci` per systemd-Unit vor dem Shutdown entladen; Vergleich mit dem Rollback-Deployment (Standard-Image, im GRUB wählbar).
2. **Die beiden Dozentenrechner erfassen**, solange sie noch verfügbar sind. Auf jedem Rechner:

   ```bash
   hostnamectl | grep -iE "hardware (vendor|model)|operating system|kernel"
   ```

   ```bash
   rpm-ostree status --booted
   ```

   Daraus `hosts/<id>/README.md` und `hosts/<id>/log.md` aus den Vorlagen anlegen und den Rechner in die Tabellen beider READMEs eintragen. Danach Repository klonen und `scripts/collect-desktop-config.sh` ausführen, Ergebnis mit `diff -r config/desktop/lenovo-yoga-920-13ikb config/desktop/<id>` vergleichen.
3. **KI-PC erfassen** (gleiche Befehle).
4. **`lenovo-yoga-920-13ikb` vervollständigen:** wie wird `noctarow` aktualisiert (`podman pull` + `rpm-ostree upgrade`?)?
5. **Lizenz festlegen** (Vorschlag: MIT für Skripte und Image, CC BY 4.0 für Dokumentation).
6. Erste Runbooks unter `docs/runbooks/` schreiben: Update, Rollback, Pinning.

## Entscheidungen des Nutzers

- **Terminal (2026-12-12):** Rio soll langfristig auf allen Plattformen das Standardterminal werden. Auf dem Yoga seit 2026-12-12 umgestellt (`$mod+Shift+Return` öffnet weiterhin `foot`). Offen: Verteilung (eigenes Image, Flatpak oder cargo) und gemeinsame Konfiguration.
- **KI-Agenten (2026-12-12):** opencode wird neben Claude Code für agentisches Programmieren benutzt. `AGENTS.md` gilt für beide.

## Offene Entscheidungen

- **Image-Build:** einfaches Containerfile mit eigenem Workflow oder BlueBuild-Rezept?
- **Anzahl Images:** je ein eigenes Image für Sway Atomic und Bluefin, oder alle Rechner auf eine Basis bringen?
- **Dotfiles-Verwaltung:** chezmoi, GNU Stow oder als Teil des Images (`/etc/skel`, `/usr/share`)?
- **Lizenz:** siehe Nächste Schritte.
- **`noctarow` und das eigene Image:** Ist `noctarow` das geplante eigene Image, dessen Basis, oder bleibt es getrennt von `image/` in diesem Repository?
- **Dozentenrechner:** Nutzung endet Ende Dezember 2026. Nur erfassen, nicht in die Image-Planung einbeziehen? Was passiert danach mit den Einträgen in `hosts/` (archivieren oder löschen)?
- **KI-PC (NVIDIA):** Treiber über eine NVIDIA-Variante des Basis-Images (z. B. `bluefin-nvidia`) oder über das eigene Image?
- **Sprache der Commit-Messages:** vorläufig Englisch (siehe AGENTS.md); bei Bedarf ändern.

## Kandidaten fürs eigene Image

Pakete, die auf einem oder mehreren Rechnern per `rpm-ostree install` gelayert sind und deshalb ins Image gehören könnten:

| Paket | Rechner | Grund |
|---|---|---|
| – | – | – |

Weitere Kandidaten (nicht gelayert): Rio als Standardterminal und die Schrift JetBrainsMono Nerd Font (auf dem Yoga über cargo bzw. Homebrew installiert); `flatpak-auto-update.service` und `.timer` aus `config/systemd/system/` für alle Rechner mit Sway Atomic. Bluefin aktualisiert Flatpaks selbst.

## Bekannte Probleme

- **`lenovo-yoga-920-13ikb` schaltet sich nach dem Shutdown manchmal nicht aus.** Er läuft dann die Nacht durch, bis der Akku leer ist, und wird warm. Das Journal endet sauber bei `systemd-shutdown`, der Hänger liegt also danach. Belegt für die Nacht vom 2026-12-09 auf den 2026-12-10 (77 % → 6 %). Verdacht (_unbestätigt_): WLAN-Firmware `ath10k` (QCA6174). Details im Logbuch des Rechners.

## Verlauf

- **2026-12-14** – Yoga: Homebrew-Programme (u. a. `zoxide`) in der Toolbox `codekasten` per Symlink verfügbar gemacht.
- **2026-12-13** – Yoga: WLAN-Test Lauf 3 ausgewertet, sauber ausgeschaltet (65 % → 64 % in 36 Stunden). Flatpak-Timer hat den Lauf nach dem Start nachgeholt; Wiederholung ohne Netz noch offen.
- **2026-12-12** – Sitzungsende: Chatprotokoll in die Poststelle eingeworfen. Nächster Schritt: WLAN-Test Lauf 3 und Flatpak-Timer am Morgen des 2026-12-13 auswerten.
- **2026-12-12** – Yoga: Homebrew aktualisiert, Mermaid-Vorschau danach repariert.
- **2026-12-12** – Yoga: Toolbx-Container und Herkunft der lokalen Programme erfasst; `scripts/build-rio.sh` baut Rio. Tastenkürzel für Rio und foot bestätigt.
- **2026-12-12** – Nushell- und Starship-Konfiguration in `config/nushell/` aufgenommen, ohne private Verweise.
- **2026-12-12** – Yazi-Konfiguration und eigene Vorschau-Skripte in `config/yazi/` aufgenommen.
- **2026-12-12** – Yoga: Antigravity CLI (`agy`) entfernt.
- **2026-12-12** – Yoga: Rio ist Standardterminal in Sway, Noctalia und Thunar.
- **2026-12-12** – Yoga: Rio mit JetBrainsMono Nerd Font, Schriftgröße wie foot und eigenem Symbol.
- **2026-12-12** – Yoga: Starter für Rio angelegt. Entschieden: Rio langfristig Standardterminal, opencode neben Claude Code.
- **2026-12-12** – Yoga: Homebrew und Programme im Home-Verzeichnis erfasst.
- **2026-12-12** – Yoga: `foot` startet aus Noctalia, vom Nutzer bestätigt.
- **2026-12-12** – Yoga: Timer für tägliche Flatpak-Updates eingerichtet, Probelauf erfolgreich.
- **2026-12-12** – `scripts/collect-desktop-config.sh` erfasst jetzt auch Flatpak-Overrides und Standardprogramme; Yoga neu erfasst.
- **2026-12-12** – Yoga: Flatpaks aktualisiert, drei entfernt (jetzt 17), Noctalia-Terminal auf `foot` umgestellt.
- **2026-12-12** – Yoga: WLAN-Test Lauf 2 ausgewertet, sauber ausgeschaltet (80 % → 79 % ohne Ladegerät).
- **2026-12-11** – Sitzungsende: Befunde 1–3 und 5–7 erledigt, Befund 4 bis zum Büro zurückgestellt; nächste Sitzung Flatpaks.
- **2026-12-11** – Yoga: Wetter in Noctalia abgeschaltet (Journal-Lärm ohne Standort).
- **2026-12-11** – Yoga: Noctalia-Telemetrie ausgeschaltet, veraltete Sway-Sicherung gelöscht (Befunde 6 und 7).
- **2026-12-11** – Yoga: Bildschirmsperre bei Inaktivität über Noctalia eingerichtet (Sperre 5 min, Suspend nur auf Akku); Befund 4 bis zum Büro zurückgestellt.
- **2026-12-11** – Yoga: Befund 3 geprüft, Sway lädt nichts doppelt; überflüssige include-Zeile aus `~/.config/sway/config` entfernt.
- **2026-12-11** – Yoga: Neustart-Test bestanden, Display und Tastenwiederholung bleiben nach dem Boot erhalten.
- **2026-12-11** – Yoga: Tastenwiederholung in `/etc/sway/config.d/50-keyboard.conf` an das Image angeglichen.
- **2026-12-11** – Yoga: 4K-Annahme aus Sway- und kanshi-Konfiguration entfernt, Skalierung 1.5 bleibt.
- **2026-12-11** – Desktop-Konfiguration des Yoga erfasst; Skript `scripts/collect-desktop-config.sh` für alle Rechner.
- **2026-12-11** – `lenovo-yoga-920-13ikb`: WLAN-Test Lauf 1 ausgewertet, sauber ausgeschaltet.
- **2026-12-10** – Sitzungsende: Chatprotokoll der Sitzung in die Poststelle eingeworfen; Regel für Chatprotokolle dort festgelegt (Auswertung zu Zettel für `knowledge`, danach Archiv). Nächster Schritt hier unverändert: WLAN-Test am Yoga, danach Dozentenrechner erfassen.
- **2026-12-10** – `lenovo-yoga-920-13ikb`: Ist-Zustand vervollständigt; Shutdown-Problem untersucht und eingegrenzt (Hänger nach `systemd-shutdown`).
- **2026-12-10** – Ersten Rechner erfasst: `lenovo-yoga-920-13ikb` (Fedora Sway Atomic, Image `noctarow`, Linux-Entwicklungssystem). Rollen der übrigen drei Rechner bekannt.
- **2026-12-10** – Topics auf GitHub per `gh repo edit` eingetragen; Beschreibung geprüft.
- **2026-12-10** – Repository auf GitHub angelegt (öffentlich) und ersten Commit gepusht.
- **2026-12-10** – Projekt angelegt: Name, Beschreibung, README (EN/DE), AGENTS.md, HANDOFF.md, Skript für die Rechner-ID, Vorlagen für Rechner.
