# atomic-logbook

[English](README.md) · **Deutsch**

Einrichtung und Betrieb meiner Fedora-Sway-Atomic- und Bluefin-Rechner: rpm-ostree/bootc, Flatpak, Toolbx/Distrobox, Dotfiles und Runbooks. Gepflegt zusammen mit KI-Agenten.

## Worum es geht

Dieses Repository begleitet vier image-basierte („atomic“) Linux-Desktops von der Erstinstallation bis zum laufenden Betrieb. Es enthält:

- **ein Logbuch pro Rechner**: was installiert, geändert, kaputt gegangen und repariert wurde, und warum;
- **Konfiguration**, die sich erneut anwenden lässt: Dotfiles, Flatpak-Listen, Distrobox-Definitionen, `ujust`-Rezepte;
- **Runbooks** für wiederkehrende Aufgaben wie Updates, Rollbacks und Rebases;
- **den Umstieg auf ein eigenes bootc-Image**: welcher Rechner mit welchem Image läuft und wie es zurückgeht. Das Image selbst entsteht in einem eigenen Projekt, NoctaRow, und soll über quay.io verteilt werden; Anpassungen für einen einzelnen Rechner liegen hier (siehe [ADR 0002](docs/decisions/0002-image-ueber-quay-anpassungen-im-logbuch.md)).

Das Repository ist bewusst öffentlich, falls es anderen mit Sway Atomic oder Bluefin hilft. Deshalb enthält es auch nie Geheimnisse oder identifizierende Daten (siehe [Datenschutz](#datenschutz)).

## Rechner

Die Rechner heißen nach ihrem Hardware-Modell, nicht nach ihrem Hostnamen. Die ID liefert:

```bash
./scripts/machine-id.sh
```

Das Skript liest `hostnamectl | grep -i "hardware model"` und macht daraus einen kleingeschriebenen Bezeichner, zum Beispiel `Hardware Model: ThinkPad T14 Gen 3` → `thinkpad-t14-gen-3`. Haben zwei Rechner dasselbe Modell, bekommt der zweite die Endung `-2`.

| ID | Basis | Rolle | Status |
|---|---|---|---|
| [`lenovo-yoga-920-13ikb`](hosts/lenovo-yoga-920-13ikb/) | Fedora Sway Atomic (Image `noctarow`) | Linux-Entwicklungssystem | erfasst |
| [`p8b75-v`](hosts/p8b75-v/) | Fedora Sway Atomic (Image `noctarow-displaylink`) | Dozentendesktop (bis Ende Dezember 2026) | erfasst |
| [`vivobook-asuslaptop-x515ja-r565ja`](hosts/vivobook-asuslaptop-x515ja-r565ja/) | Fedora Sway Atomic (Image `noctarow`) | Zweiter Dozentenrechner; bereitet Lehrprojekte vor | erfasst |
| _offen_ | | | noch nicht erfasst |

Jeder Rechner bekommt einen Ordner `hosts/<id>/` mit Steckbrief (`README.md`, aktueller Zustand) und Logbuch (`log.md`, Verlauf). Gemeinsame Konfiguration für alle Rechner liegt in `hosts/_default/files/`, Abweichungen eines Rechners in `hosts/<id>/files/`. `scripts/apply-host.sh` spielt beides ein (siehe [ADR 0003](docs/decisions/0003-vorgaben-fuer-alle-rechner-im-logbuch.md)). Vorlagen liegen in [`hosts/_template/`](hosts/_template/).

## Aufbau

```text
atomic-logbook/
├── README.md, README.de.md   Projektüberblick (EN/DE)
├── AGENTS.md                 Regeln für KI-Agenten
├── CLAUDE.md                 bindet AGENTS.md für Claude Code ein
├── HANDOFF.md                aktueller Stand und nächste Schritte
├── hosts/_default/           gemeinsame Konfiguration (files/) für alle Rechner
├── hosts/<id>/               Steckbrief, Logbuch und Abweichungen (files/) je Rechner
├── scripts/                  Hilfsskripte (machine-id.sh, apply-host.sh,
│                             collect-desktop-config.sh, build-rio.sh,
│                             create-tauri-dev.sh, start-winpe.sh, …)
├── docs/runbooks/            Schritt-für-Schritt-Anleitungen, z. B. Windows-VM (weitere geplant)
├── docs/decisions/           Architekturentscheidungen (ADRs)
├── config/flatpak/           Flatpak-Liste je Rechner
├── config/brew/              Homebrew-Liste (Brewfile) je Rechner
├── config/desktop/<id>/      Sway, kanshi, Noctalia, Flatpak-Overrides, Standardprogramme je Rechner
├── config/nushell/           Konfiguration für Nushell und Starship
├── config/yazi/              Dateimanager Yazi mit Vorschau-Skripten
├── config/systemd/system/    systemd-Units, z. B. Timer für Flatpak-Updates
├── config/distrobox/         Toolbx-/Distrobox-Container: Zweck und Nachbau
└── config/                   Dotfiles, ujust-Rezepte               (geplant)
```

## Grundsätze

1. **Aufschreiben.** Jede Änderung an einem Rechner kommt in derselben Sitzung in sein Logbuch, samt Rückweg.
2. **Das Basis-Image sauber halten.** Software wird in dieser Reihenfolge installiert:
   1. Flatpak für Desktop-Programme
   2. Toolbx oder Distrobox für Entwicklungswerkzeuge und Kommandozeilenprogramme
   3. Homebrew für Kommandozeilenwerkzeuge auf Bluefin
   4. das eigene Image (NoctaRow), für Systemnahes, das jeder Rechner braucht
   5. `rpm-ostree install` (Layering), nur als dokumentierte Ausnahme
3. **Ein Rückweg.** Vor riskanten Schritten (Rebase, Kernel-Argumente, Firmware) wird das aktuelle Deployment gepinnt, damit ein Rollback immer möglich bleibt.
4. **Konfiguration statt Notiz.** Was auf mehr als einem Rechner nötig ist, wird eine Datei in `hosts/_default/` oder `config/` oder Teil des Images.

## Arbeiten mit KI-Agenten

Agenten lesen zuerst [`HANDOFF.md`](HANDOFF.md) und dann [`AGENTS.md`](AGENTS.md). AGENTS.md enthält die Regeln: Datenschutz, Risikostufen für Befehle, Logbuch-Format. HANDOFF.md enthält den aktuellen Stand, offene Entscheidungen und die nächsten Schritte und wird am Ende jeder Sitzung aktualisiert.

## Datenschutz

Dieses Repository enthält nie Passwörter, Tokens, Schlüssel, Seriennummern, MAC- oder IP-Adressen, Hostnamen, Benutzernamen, WLAN-Namen oder die Machine-ID aus `/etc/machine-id`. Befehlsausgaben werden vor dem Commit mit Platzhaltern wie `<user>` oder `<ip>` geschwärzt.

## Fahrplan

- [ ] Alle vier Rechner in `hosts/` erfassen
- [ ] Runbooks: Update, Rollback, Rebase, Pinning
- [ ] Flatpak-Listen, Distrobox-Definitionen und Dotfiles sammeln
- [x] Entscheiden, wie das Image gebaut wird: einfaches Containerfile, im Projekt NoctaRow
- [x] Ersten Rechner auf das eigene Image rebasen
- [ ] In NoctaRow über CI-Builds und Signatur mit cosign entscheiden (zurzeit lokal gebaut, nicht signiert)
- [x] Das gemeinsame Image auf quay.io veröffentlichen und beide Notebooks darauf umstellen

## Lizenz

Noch nicht festgelegt.
