# AGENTS.md – Arbeitsanweisungen für KI-Agenten

Diese Datei gilt für alle Agenten, die in diesem Repository arbeiten (Claude Code, Codex, Copilot und andere). Bei Widersprüchen gilt: Anweisung des Nutzers in der Sitzung > AGENTS.md > README.

## 1. Ablauf einer Sitzung

**Zu Beginn**
1. [`HANDOFF.md`](HANDOFF.md) lesen: aktueller Stand, offene Entscheidungen, nächste Schritte.
2. Diese Datei lesen.
3. Geht es um einen bestimmten Rechner, dessen `hosts/<id>/README.md` und die letzten Einträge in `hosts/<id>/log.md` lesen.

**Während der Sitzung**
- Jede Änderung an einem Rechner sofort in dessen `log.md` eintragen (Format in Abschnitt 7).
- Ändert sich der dauerhafte Zustand eines Rechners (Image, Layering, Flatpaks, Kernel-Argumente), auch `hosts/<id>/README.md` anpassen.

**Am Ende**
- `HANDOFF.md` aktualisieren, auch wenn nichts fertig geworden ist. Ein Nachfolger ohne Chatverlauf muss damit weiterarbeiten können.

## 2. Projektkontext

- Vier Rechner, jeweils mit **Fedora Sway Atomic** oder **Bluefin** (Universal Blue). Beide sind image-basiert: `/usr` ist schreibgeschützt, `/etc` und `/var` sind beschreibbar. Updates kommen als vollständiges neues Deployment, das beim nächsten Neustart aktiv wird. Das vorherige Deployment bleibt für einen Rollback erhalten.
- Der Agent arbeitet in der Regel **im Repository, nicht auf dem Rechner**. Befehle für einen Rechner gibt er dem Nutzer als Codeblock. Der Nutzer führt sie aus und fügt die Ausgabe ein.
- Den Zustand eines Rechners nur aus echter Ausgabe übernehmen. Was nicht bestätigt ist, wird als _unbestätigt_ markiert, nie erfunden.

| | Fedora Sway Atomic | Bluefin |
|---|---|---|
| Desktop | Sway (Tiling, Wayland) | GNOME |
| Herkunft | Fedora-Projekt | Universal Blue, baut auf Fedora auf |
| `ujust` | nicht vorhanden | vorhanden, für viele Verwaltungsaufgaben |
| Homebrew | nicht vorinstalliert | vorinstalliert, bevorzugt für CLI-Werkzeuge |
| Updates | manuell oder per Timer (`rpm-ostree upgrade` / `bootc upgrade`) | automatisch im Hintergrund |
| Layering | möglich | möglich, aber ausdrücklich nicht erwünscht |

## 3. Öffentliches Repository: Datenschutz (harte Regel)

Das Repository ist **öffentlich**. Folgendes darf nie in eine Datei oder einen Commit:

- Passwörter, Tokens, API-Schlüssel, SSH- oder GPG-Schlüssel, cosign-Private-Keys, LUKS-Daten
- Seriennummern, Asset-Tags, UUIDs von Datenträgern
- MAC- und IP-Adressen, WLAN-Namen (SSIDs), VPN-Endpunkte
- Hostnamen, Benutzernamen, echte Pfade mit Benutzernamen (`/home/<user>` schreiben)
- `Machine ID` und `Boot ID` aus `hostnamectl`, Inhalt von `/etc/machine-id`

Von `hostnamectl` werden nur **Hardware Vendor**, **Hardware Model**, **Operating System** und **Kernel** übernommen.

Fügt der Nutzer Ausgaben mit solchen Daten ein, schwärzt der Agent sie mit Platzhaltern wie `<user>`, `<hostname>`, `<ip>`, `<mac>` oder `<serial>`, bevor er sie in eine Datei schreibt. Geheimnisse für CI gehören in GitHub Secrets, nie ins Repository.

## 4. Rechner-ID

- Die ID eines Rechners wird aus `hostnamectl | grep -i "hardware model"` gebildet: kleingeschrieben, alles außer `a-z` und `0-9` wird zu `-`, keine Bindestriche am Anfang oder Ende.
- Das Skript [`scripts/machine-id.sh`](scripts/machine-id.sh) macht genau das. Beispiel: `ThinkPad T14 Gen 3` → `thinkpad-t14-gen-3`.
- Haben zwei Rechner dasselbe Modell, bekommt der zweite `-2`. Das wird in seinem Steckbrief vermerkt.
- Die ID ist dauerhaft. Sie wird für den Ordner `hosts/<id>/`, für Dateinamen in `config/` (z. B. `config/flatpak/<id>.list`) und in Commit-Scopes verwendet.

## 5. Software installieren: Reihenfolge

1. **Flatpak** (Flathub) für Desktop-Programme
2. **Toolbx / Distrobox** für Entwicklungswerkzeuge und Kommandozeilenprogramme. Definitionen kommen nach `config/distrobox/`.
3. **Homebrew** für CLI-Werkzeuge auf Bluefin
4. **Eigenes Image** (NoctaRow, siehe Abschnitt 9) für Systemnahes, das mehrere Rechner brauchen: Treiber, Systemdienste, Schriften, Kernel-Module
5. **`rpm-ostree install`** (Layering) nur als Ausnahme. Erforderlich sind eine Begründung im Logbuch und ein Eintrag unter „Kandidaten fürs eigene Image“ in `HANDOFF.md`.

Schlägt ein Agent Layering vor, nennt er zuerst, warum Stufe 1 bis 4 nicht passen.

## 6. Befehle und Risikostufen

Jeder Befehl, der etwas ändert, kommt mit einem **Rückweg**: wie man die Änderung rückgängig macht.

**Lesend: ohne Rückfrage vorschlagen**
`rpm-ostree status`, `bootc status`, `flatpak list`, `toolbox list`, `distrobox list`, `systemctl status …`, `journalctl …`, `hostnamectl`, `fwupdmgr get-devices`, `rpm-ostree kargs` (ohne Optionen)

**Ändernd, leicht umkehrbar: mit kurzer Erklärung und Rückweg**
`rpm-ostree upgrade`, `bootc upgrade`, `flatpak install/remove`, `rpm-ostree install/uninstall`, `ujust …`, `brew install`, `sudo ostree admin pin 0`, Änderungen an Dateien in `~/.config`

**Riskant: nur nach ausdrücklicher Bestätigung des Nutzers, vorher Deployment pinnen**
- `rpm-ostree rebase`, `bootc switch` (Wechsel des Images)
- `rpm-ostree reset`, `rpm-ostree kargs --append/--delete`
- `rpm-ostree initramfs --enable` und Änderungen an `/etc`, die den Boot betreffen
- Firmware-Updates (`fwupdmgr update`)
- Partitionen, LUKS, TPM-Entsperrung, Secure Boot, MOK-Schlüssel

Nützliche Rückwege:

```bash
sudo ostree admin pin 0      # aktuelles Deployment vor dem Aufräumen schützen
rpm-ostree rollback          # beim nächsten Neustart das vorherige Deployment starten
```

Im GRUB-Menü lässt sich außerdem das vorherige Deployment direkt auswählen.

## 7. Logbuch-Format

`hosts/<id>/log.md`: neueste Einträge oben, ein Eintrag pro zusammenhängender Änderung.

```markdown
### 2026-12-10 – Kurzer Titel

- **Anlass:** warum
- **Änderung:** was genau, mit Befehlen
- **Ergebnis:** was danach geprüft wurde und wie
- **Rückweg:** wie man es rückgängig macht
- **Image-Stand:** Deployment / Version laut `rpm-ostree status --booted`
```

Gescheiterte Versuche werden ebenfalls eingetragen. Sie sind oft die wertvollsten Einträge.

## 8. Konventionen

- **Sprache:** Dokumentation auf Deutsch. Die README gibt es zweisprachig (`README.md` Englisch, `README.de.md` Deutsch); beide werden **immer gemeinsam** geändert. Kommentare in Skripten und Konfiguration auf Englisch.
- **Commits:** Conventional Commits auf Englisch, mit der Rechner-ID als Scope, wo es passt, z. B. `docs(thinkpad-t14-gen-3): record initial state` oder `feat(image): add tlp`. Commits und Pushes nur auf Auftrag des Nutzers.
- **Dateien:** kebab-case, kleingeschrieben. Datumsangaben im Format `YYYY-MM-DD`.
- **Skripte:** Bash mit `set -euo pipefail`, idempotent, ohne Fehler und Warnungen von `shellcheck`.
- **Entscheidungen:** Größere Entscheidungen (Image-Aufbau, Dotfiles-Verwaltung, Wechsel der Basis) als ADR in `docs/decisions/NNNN-titel.md` festhalten.

## 9. Eigenes Image

- Das Image entsteht im Projekt **NoctaRow** (`github.com/<github-user>/NoctaRow`, lokal `~/Projekte/NoctaRow`), nicht in diesem Repository. Begründung: [ADR 0001](docs/decisions/0001-image-im-projekt-noctarow.md).
- **Aufteilung ([ADR 0002](docs/decisions/0002-image-ueber-quay-anpassungen-im-logbuch.md), [ADR 0003](docs/decisions/0003-vorgaben-fuer-alle-rechner-im-logbuch.md)):** NoctaRow enthält das einheitliche Image: Programme, Dienste und das Grundgerüst von Leiste und Dock. Konfiguration liegt hier: Vorgaben für alle Rechner unter `hosts/_default/files/`, Abweichungen (Skalierung, kanshi, Greeter, angeheftete Programme) unter `hosts/<id>/files/`. Beides zusammen ist das Soll für einen Rechner.
- Neue Konfiguration kommt zuerst in die Vorgabe. Unter `hosts/<id>/files/` steht nur, was dieser Rechner nachweislich anders braucht.
- Das Image wird einmal gebaut und über `quay.io/metarow/noctarow` verteilt, die Notebooks folgen `:stable`. Ablauf: [`docs/runbooks/noctarow-image.md`](docs/runbooks/noctarow-image.md). `p8b75-v` behält sein lokal gebautes DisplayLink-Image.
- Wird eine Datei, die es unter `hosts/_default/files/` oder `hosts/<id>/files/` gibt, direkt auf dem Rechner geändert, das Repository in derselben Sitzung nachziehen. Vor `scripts/apply-host.sh --apply` immer erst den Lauf ohne `--apply` ansehen, sonst gehen Änderungen auf dem Rechner verloren.
- Kein Umstieg auf ein ungetestetes Image: Der Build muss samt `bootc container lint` ohne Fehler durchlaufen, und das Image muss im Container geprüft sein. CI und Signatur mit cosign gibt es noch nicht.
- Vor dem Umstieg eines Rechners auf ein neues Image: Deployment pinnen, Rückweg ins Logbuch schreiben, Bestätigung des Nutzers einholen. Der Logbuch-Eintrag nennt den NoctaRow-Commit, aus dem das Image gebaut wurde, und den festen Tag (`45.<datum>`).
- Kommt eine Signatur dazu, liegt der private cosign-Schlüssel nur in GitHub Secrets.

## 10. Prüfungen vor dem Commit

```bash
shellcheck scripts/*.sh
```

```bash
grep -rEn --exclude-dir=.git '([0-9]{1,3}\.){3}[0-9]{1,3}|([0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}' .
```

Der zweite Befehl sucht nach IP- und MAC-Adressen. Jeder Treffer wird geprüft: Versionsnummern sind in Ordnung, echte Adressen werden geschwärzt.

Wurde die README geändert, prüfen, dass `README.md` und `README.de.md` inhaltlich übereinstimmen.
