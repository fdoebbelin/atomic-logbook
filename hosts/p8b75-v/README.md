# p8b75-v

Steckbrief: beschreibt den **aktuellen** Zustand des Rechners. Der Verlauf steht in [`log.md`](log.md).

| Feld | Wert |
|---|---|
| ID | `p8b75-v` |
| Hardware | `ASUSTeK COMPUTER INC.` `P8B75-V` (Desktop-Mainboard), Intel Core i5-3340 (4 Kerne), 23 GiB RAM, Intel-HD-Grafik (Ivy Bridge), keine separate Grafikkarte |
| Basis | Fedora Sway Atomic, über das abgeleitete Image `noctarow-displaylink` (Variante von `noctarow` mit DisplayLink-Treiber) |
| Betriebssystem | Fedora Linux 45.20261221.0 (Sway Atomic) |
| Kernel | `7.3.9-300.fc45.x86_64` |
| Image-Referenz | `ostree-unverified-image:containers-storage:localhost/noctarow-displaylink:45` |
| Image-Version | 45.20261221.0 (2026-12-21T11:51:10Z) |
| Rolle | Dozentendesktop (Nutzung endet Ende Dezember 2026). Von Interesse ist vor allem der Anschluss des dritten Monitors über DisplayLink. |
| Erfasst am | 2026-12-15 |

## Deployment

Gekürzte Ausgabe von `rpm-ostree status`, Stand 2026-12-21 nach dem Wechsel auf Fedora 45:

```text
State: idle
Deployments:
● ostree-unverified-image:containers-storage:localhost/noctarow-displaylink:45
                   Digest: sha256:bd6bc039555f796fa0a5dce83481f7c86384314b57874bf7ee0e39ba4a25a573
                  Version: 45.20261221.0 (2026-12-22T10:05:57Z)

  ostree-unverified-image:containers-storage:localhost/noctarow-displaylink:45
                   Digest: sha256:9226452b205a8603e165f105040f1bcffd4711b2d162e0d559eedea341a81cda
                  Version: 45.20261221.0 (2026-12-21T11:51:10Z)
          LayeredPackages: greetd noctalia-greeter terra-release
                   Pinned: yes

  ostree-unverified-image:containers-storage:localhost/noctarow-displaylink:44
                   Digest: sha256:6b765f6b27a1eeee9a1f7dbde373407bb6f4765654dbf4f60ae2c35c5c3fb689
                  Version: 44.20260908.0 (2026-09-08T10:30:38Z)
                   Pinned: yes
```

Auffällig:

- **`localhost/…`:** Das Image wird lokal aus dem Projekt NoctaRow gebaut (Branch `main`), mit `noctarow to-root` in den Root-Speicher kopiert und mit `bootc switch` aktiviert.
- **`ostree-unverified-image`:** keine Signaturprüfung, wie auf dem Yoga.
- **Anmeldebildschirm:** Noctalia Greeter unter `greetd`, aus dem Image. SDDM ist installiert, aber ausgeschaltet.
- **Rollback-Deployments:** Fedora 45 vom 2026-12-21 mit gelayertem Greeter, gepinnt, und Fedora 44 mit Noctalia 4 (`noctarow-displaylink:44`), gepinnt. Ein Fedora-Standard-Image ist nicht als Rückweg im Bootmenü.
- **Updates:** nur von Hand über einen neuen Image-Build. Kein Update-Timer außer `rpm-ostree-countme.timer`.

## Gelayerte Pakete

Keine (Stand 2026-12-22). Am selben Tag waren `greetd`, `noctalia-greeter` und `terra-release` kurz zum Test gelayert, seitdem kommt der Greeter aus dem Image. Bis 2026-12-15 war `wezterm` (Nightly `20261005` aus dem Copr `wezfurlong/wezterm-nightly`, seit 2026-10-06) gelayert; es wurde entfernt, weil es nicht mehr gebraucht wird (siehe Logbuch).

| Paket | Seit | Grund |
|---|---|---|

In `/etc/yum.repos.d/` liegen seit Fedora 45 nur noch Copr `crashdummy/Displaylink` und `terra` (Rest vom Greeter-Test, wird nicht mehr gebraucht). Die Copr-Datei `wezfurlong/wezterm-nightly` war von Hand angelegt und ist seit 2026-12-15 entfernt.

## Kernel-Argumente

Abweichungen vom Standard (`rpm-ostree kargs`): keine eigenen.

```text
ostree=/ostree/boot.1/fedora/<checksum>/0 rhgb quiet root=UUID=<uuid> vconsole.keymap=de-nodeadkeys rootflags=subvol=root rw
```

## Flatpaks

Liste in [`config/flatpak/p8b75-v.list`](../../config/flatpak/p8b75-v.list): 19 Apps (Stand 2026-12-15). Bis auf zwei alle von Flathub, systemweit installiert. Abweichungen:

- `de.metarow.Notizblock`: Benutzerinstallation aus dem lokalen Remote `metarow-lokal` (eigene App).
- `org.flatpak.Builder`: Benutzerinstallation von Flathub.

Kein Timer für automatische Flatpak-Updates (anders als auf dem Yoga).

## Homebrew

Homebrew liegt unter `/var/home/linuxbrew/.linuxbrew`. 18 bewusst installierte Programme und ein Cask (`blockbench`), Liste in [`config/brew/p8b75-v.Brewfile`](../../config/brew/p8b75-v.Brewfile), mit Abhängigkeiten 80 Formeln (Stand 2026-12-15).

## Programme im Home-Verzeichnis

Stand 2026-12-15, Inhalt von `~/.local/bin/`. Herkunft _unbestätigt_, wo nicht anders angegeben.

| Programm | Version | Ort |
|---|---|---|
| Claude Code | 2.1.347 | `~/.local/bin/claude` → `~/.local/share/claude/versions/` |
| Nushell | 0.115.1 | `~/.local/share/nushell/0.115.1/`, Link in `~/.local/bin/nu` |
| Helix | 25.07.1 | `~/.local/share/helix/25.07.1/`, Link in `~/.local/bin/hx`, installiert mit `~/.local/bin/install-helix.nu` |
| Rio | 0.5.29 | `~/.local/bin/rio` |
| Starship | 1.26.0 | `~/.local/bin/` |
| zoxide | 0.10.0 | `~/.local/bin/` (dieselbe Version zusätzlich über Homebrew) |
| herdr | 0.9.5 | `~/.local/bin/` |
| `flatpak-builder` | – | `~/.local/bin/`, Shellskript (vermutlich Aufruf des Flatpaks `org.flatpak.Builder`) |
| `mermaid-view`, `ofm-preview` | – | `~/.local/bin/`, Nushell-Skripte für Yazi |

Konfiguriert sind außerdem opencode, Yazi, Helix und Nushell (Ordner in `~/.config/`).

## Container (Toolbx / Distrobox)

Toolbx, alle auf `registry.fedoraproject.org/fedora-toolbox:44`. Distrobox ist nicht installiert. Zweck und Inhalt _unbestätigt_.

| Name | Angelegt | Zweck |
|---|---|---|
| `laravel` | vor 13 Tagen | _unbestätigt_ (vermutlich PHP/Laravel) |
| `rio-build` | vor 5 Wochen | baut Rio (wie auf dem Yoga, _unbestätigt_) |
| `tauri-dev` | vor 3 Monaten | _unbestätigt_ (vermutlich Tauri) |
| `test` | vor 3 Monaten | _unbestätigt_ |

## Desktop

Sway 1.12 mit Noctalia 5.8.0 (Paket `noctalia` aus Fedora) aus dem Image, kanshi 1.9.0 installiert, aber nicht konfiguriert. Die Konfiguration aller drei Schichten liegt in [`config/desktop/p8b75-v/`](../../config/desktop/p8b75-v/) (Stand 2026-12-21).

| Schicht | Eigene Dateien |
|---|---|
| `/etc/sway/config.d/` | `50-keyboard.conf` (Layout `de`, `nodeadkeys`), `70-output.conf` (`output * scale 1.5`) |
| `~/.config/sway/config.d/` | `30-borders.conf` (Rahmen 2 px), `60-collabora.conf` (Collabora-Startfenster in den Scratchpad, startet `~/.config/sway/scripts/collabora-start.nu`), `90-bar.conf`, `outputs.conf` (Anordnung der drei Monitore) |
| Noctalia | `~/.config/noctalia/config.toml` (Catppuccin dunkel, Sperre und Bildschirm aus nach 5 min, Ruhezustand nach 30 min); Änderungen aus der Oberfläche in `~/.local/state/noctalia/settings.toml`. Die alte `settings.json` (v4) liegt noch für den Rückweg im Ordner. |
| Flatpak-Overrides | Collabora Office `QT_SCALE_FACTOR=0.75`, LibreOffice `GDK_DPI_SCALE=0.75` (gleicht die Skalierung 1.5 aus) |
| `~/.config/mimeapps.list` | QuickTime-Videos öffnen Chrome, ODS-Tabellen öffnen ONLYOFFICE |

Das Skript `collabora-start.nu` (Nushell) liegt unter `home/.config/sway/scripts/` in `config/desktop/p8b75-v/`. Es beobachtet die Sway-Fenster und schiebt das Startfenster von Collabora Office in den Scratchpad, sobald ein Dokumentfenster erscheint.

## Besonderheiten

- **Monitore:** drei gleiche HP 24fh (1920×1080, 60 Hz), Skalierung 1.5, nebeneinander: `VGA-1` (links), `HDMI-A-1` (Mitte), `DVI-I-1` (rechts). `VGA-1` und `HDMI-A-1` hängen an der Intel-Grafik des Mainboards, `DVI-I-1` an einem DisplayLink-Adapter.

### Dritter Monitor über DisplayLink

Stand 2026-12-15, laut `lsusb`, `systemctl status`, `modinfo` und Journal des laufenden Boots.

| Teil | Wert |
|---|---|
| Adapter | DisplayLink „USB3 to HDMI“ (USB-ID `17e9:4301`, USB 3.2, max. 504 mA) |
| Kernelmodul | `evdi` 1.15.1, gebaut für den Kernel des Images (`/lib/modules/<kernel>/extra/evdi.ko.xz`), unsigniert |
| Paket | `displaylink` 1.15.1 aus dem Copr `crashdummy/Displaylink`, Teil des Images `noctarow-displaylink` (Image-Build vom 2026-12-21) |
| Dienst | `displaylink-driver.service` (`DisplayLinkManager`), lädt vorher `evdi` per `modprobe`; läuft |
| In Sway | Ausgang `DVI-I-1`, 1920×1080 bei 60 Hz, rechts außen (`position 2560 0` in `~/.config/sway/config.d/outputs.conf`) |

Ablauf beim Start: `evdi` legt beim Boot vier virtuelle Grafikkarten an (`evdi.0`–`evdi.3`). Etwa eine Sekunde nach dem Start von Sway meldet `card1` „Connector state: connected“ und den Modus 1920×1080@60. Im Journal stehen dazu keine Fehler, nur der Hinweis, dass das Modul den Kernel als „tainted“ markiert (unsigniert, Fremdmodul).

**Aufwecken:** Sway 1.12 schaltet den DisplayLink-Monitor nach Bildschirm-aus oder Ruhezustand nicht von selbst wieder ein (`Backend commit failed`), ein zweiter Versuch klappt. Noctalia ruft deshalb über `resume_command` das Skript `~/.config/sway/scripts/displays-on.sh` auf. Von Hand: `swaymsg output DVI-I-1 power on`.

Folgen:

- **Kernel-Updates:** `evdi` muss zum Kernel passen. Das Modul kommt mit dem Image, also muss das Image bei jedem Kernel-Update neu gebaut werden. Ein Standard-Image von Fedora hat kein `evdi`, der dritte Monitor bliebe dort dunkel.
- **Secure Boot:** Das unsignierte Modul lädt nur, weil der Rechner im BIOS-Modus startet. Mit UEFI und Secure Boot bräuchte es einen MOK-Schlüssel.
- **Warum DisplayLink:** Vermutlich (_unbestätigt_) kann die Ivy-Bridge-Grafik drei Monitore nur mit DisplayPort ansteuern, und das Mainboard hat keinen DisplayPort-Ausgang. Der Adapter umgeht das.
- **Boot:** BIOS/Legacy, kein UEFI (`mokutil`: EFI-Variablen nicht unterstützt). Secure Boot entfällt damit.
- **Datenträger:** zwei SSDs mit je 476,9 GB. Fedora Sway Atomic läuft auf der zweiten (`sdb`, Btrfs auf `sdb3`); der Nutzer baut sie aus, wenn er den Rechner zurückgibt. Die erste (`sda`, drei Partitionen: 600 MB, 2 GB, 474 GB) enthält das System, mit dem der Rechner übergeben wird, und ist hier nicht eingebunden.
- **Schlüsselbund:** `oo7-daemon` (Nachfolger von `gnome-keyring`), im Benutzerkonto eingeschaltet mit `systemctl --user enable oo7-daemon.service`, weil das Image ihn nicht einschaltet.
- **Netz:** nur Ethernet (Realtek RTL8111/8168), kein WLAN.

## Offene Punkte

- Vor der Rückgabe Ende Dezember 2026: eigene SSD (`sdb`) ausbauen. Beide SSDs haben dasselbe Modell und dieselbe Größe; unterscheiden lassen sie sich am eingerichteten Benutzer. Der Nutzer nimmt die SSD mit dem hier beschriebenen System mit.
- Zweck der Toolbx-Container nachtragen
