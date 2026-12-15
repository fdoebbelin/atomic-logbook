# vivobook-asuslaptop-x515ja-r565ja

Steckbrief: beschreibt den **aktuellen** Zustand des Rechners. Der Verlauf steht in [`log.md`](log.md).

| Feld | Wert |
|---|---|
| ID | `vivobook-asuslaptop-x515ja-r565ja` |
| Hardware | `ASUSTeK COMPUTER INC.` `VivoBook_ASUSLaptop X515JA_R565JA` (15,6-Zoll-Laptop), Intel Core i5-1035G1 (4 Kerne, 8 Threads), 7,5 GiB RAM, Intel Iris Plus Graphics G1 (Ice Lake) |
| Basis | Fedora Sway Atomic, über das abgeleitete Image `noctarow` |
| Betriebssystem | Fedora Linux 44.20260825.0 (Sway Atomic) |
| Kernel | `7.1.9-200.fc44.x86_64` |
| Image-Referenz | `ostree-unverified-image:containers-storage:localhost/noctarow:44` |
| Image-Version | 44.20260825.0 (2026-08-25T13:11:14Z) |
| Rolle | Zweiter Dozentenrechner. Hier werden Lehrprojekte vorbereitet, die über GitHub-Projekte auf anderen Systemen nutzbar werden sollen. |
| Erfasst am | 2026-12-15 |

## Deployment

Gekürzte Ausgabe von `rpm-ostree status -v`, Stand 2026-12-15:

```text
State: idle
AutomaticUpdates: disabled
Deployments:
● ostree-unverified-image:containers-storage:localhost/noctarow:44 (index: 0)
                   Digest: sha256:<checksum>
                  Version: 44.20260825.0 (2026-08-25T13:11:14Z)
                           ├─ fedora (2026-04-22T13:34:32Z)
                           ├─ fedora-cisco-openh264 (2026-03-24T10:37:04Z)
                           ├─ terra (2026-10-19T09:48:12Z)
                           ├─ updates (2026-10-19T00:59:56Z)
                           └─ updates-archive (2026-10-17T02:37:01Z)
          LayeredPackages: edk2-ovmf qemu-kvm

  ostree-unverified-image:containers-storage:localhost/noctarow:44 (index: 1)
                   Digest: sha256:<checksum>
                  Version: 44.20260825.0 (2026-08-25T13:11:14Z)
```

Auffällig:

- **`localhost/…`:** Wie auf `p8b75-v` hat das Image einen lokalen Namen (`localhost/noctarow:44`). Im Podman-Speicher liegen außerdem `quay.io/metarow/noctarow:44-amd64` und `quay.io/fedora-ostree-desktops/sway-atomic:44`, beide rund drei Monate alt, dazu mehrere unbenannte Images. Wie das Image auf diesem Rechner aktualisiert wird, ist _unbestätigt_.
- **`ostree-unverified-image`:** keine Signaturprüfung, wie auf den anderen Rechnern.
- **Rollback-Deployment:** dasselbe Image ohne gelayerte Pakete.
- **Alter:** Das Image ist vom 2026-08-25 und damit das älteste der erfassten Rechner. `AutomaticUpdates: disabled`, kein Update-Timer außer `rpm-ostree-countme.timer`.

## Gelayerte Pakete

| Paket | Seit | Grund |
|---|---|---|
| `qemu-kvm` 10.2.2 | 2026-10-19 | VM, die Windows direkt auf einen echten Datenträger installiert; bleibt laut Nutzer (2026-12-15) |
| `edk2-ovmf` 20260812 | 2026-10-19 | UEFI-Firmware für dieselbe VM |

`~/.local/bin/start-winpe` (vom 2026-10-19, also dem Tag des Layerings) startet mit `sudo qemu-system-x86_64` eine UEFI-VM, die das Windows-11-Installations-ISO aus `~/Downloads/` bootet und das **ganze Gerät `/dev/sda`** als Festplatte bekommt. Ein `/dev/sda` gibt es zurzeit nicht; gemeint ist vermutlich ein angesteckter USB-Datenträger. Die NVRAM-Datei `~/win-vars.fd`, die das Skript erwartet, existiert nicht mehr.

Warum Layering statt Flatpak oder Toolbx und wie man das auf einem anderen Rechner nachbaut, steht in [`docs/runbooks/windows-vm.md`](../../docs/runbooks/windows-vm.md). Dort liegt auch die überarbeitete Fassung des Skripts, [`scripts/start-winpe.sh`](../../scripts/start-winpe.sh): Datenträger und ISO als Argumente, Sicherheitsabfrage, NVRAM-Datei wird bei Bedarf angelegt. Die Pakete stehen als Kandidaten fürs eigene Image in `HANDOFF.md`.

Eingetragene Paketquellen (`/etc/yum.repos.d/`): Copr `phracek/PyCharm`, `google-chrome`, RPM Fusion `nvidia-driver` und `steam`, `terra`, dazu die Fedora-Standardquellen. Kein Copr für DisplayLink oder `wezterm` (anders als auf `p8b75-v`).

## Kernel-Argumente

Abweichungen vom Standard (`rpm-ostree kargs`): keine eigenen.

```text
ostree=/ostree/boot.1/fedora/<checksum>/0 rhgb quiet root=UUID=<uuid> vconsole.keymap=de-nodeadkeys rootflags=subvol=root rw
```

## Flatpaks

Liste in [`config/flatpak/vivobook-asuslaptop-x515ja-r565ja.list`](../../config/flatpak/vivobook-asuslaptop-x515ja-r565ja.list): 14 Apps (Stand 2026-12-15). Bis auf zwei alle von Flathub, systemweit installiert. Abweichungen:

- `de.metarow.Notizblock`: Benutzerinstallation aus dem lokalen Remote `metarow-lokal` (eigene App, wie auf `p8b75-v`).
- `de.metarow.SmileysAdventure`: systemweit aus dem Remote `smileysadventure-origin`, also aus einer lokal installierten Bundle-Datei (eigene App).

Kein Timer für automatische Flatpak-Updates (anders als auf dem Yoga).

## Homebrew

Homebrew liegt unter `/var/home/linuxbrew/.linuxbrew`. 16 bewusst installierte Programme, kein Cask, Liste in [`config/brew/vivobook-asuslaptop-x515ja-r565ja.Brewfile`](../../config/brew/vivobook-asuslaptop-x515ja-r565ja.Brewfile), mit Abhängigkeiten 72 Formeln (Stand 2026-12-15). `shellcheck` 0.12.0 seit 2026-12-15.

## Programme im Home-Verzeichnis

Stand 2026-12-15, Inhalt von `~/.local/bin/`. Herkunft _unbestätigt_, wo nicht anders angegeben.

| Programm | Version | Ort |
|---|---|---|
| Claude Code | 2.1.347 | `~/.local/bin/claude` → `~/.local/share/claude/versions/` |
| Nushell | 0.115.1 | `~/.local/share/nushell/0.115.1/`, Link in `~/.local/bin/nu` |
| Helix | 25.07.1 | `~/.local/share/helix/25.07.1/`, Link in `~/.local/bin/hx` |
| Starship | 1.27.0 | `~/.local/bin/` |
| `flatpak-builder` | – | `~/.local/bin/`, Shellskript: `exec flatpak run org.flatpak.Builder "$@"` |
| `mermaid-view`, `ofm-preview` | – | `~/.local/bin/`, Nushell-Skripte für Yazi |
| `start-winpe` | – | `~/.local/bin/`, Kopie von `scripts/start-winpe.sh` (seit 2026-12-15; die alte Fassung liegt in `~/.local/share/winpe/start-winpe.orig`) |

`zoxide` (0.10.0) kommt hier nur über Homebrew. Rio ist nicht installiert, als Terminal dient `foot` aus dem Image.

## Container (Toolbx / Distrobox)

Toolbx; Distrobox ist nicht installiert. Die Container dienen den Lehrprojekten; Inhalt und Nachbau stehen in [`config/distrobox/README.md`](../../config/distrobox/README.md).

| Name | Image | Angelegt | Zweck |
|---|---|---|---|
| `kistenschieber` | `localhost/kistenschieber-toolbox:44`, gebaut aus dem `Containerfile` im Projekt Kistenschieber | 2026-12-08 | Lehrprojekt Kistenschieber (Tauri 2, p5.js) |
| `tauri-dev` | `registry.fedoraproject.org/fedora-toolbox:44`, von Hand eingerichtet, nachbaubar mit `scripts/create-tauri-dev.sh` | 2026-09-02 | Tauri-Kompaktkurs und weitere Tauri-Projekte |
| `rio-build` | `registry.fedoraproject.org/fedora-toolbox:44` | 2026-11-09 | baut Rio (`scripts/build-rio.sh`); Rio ist aber nicht installiert |

## Desktop

Sway 1.11 mit Noctalia 4.7.7 (Paket `noctalia-legacy`) und kanshi 1.9.0 aus dem Image. Anders als auf den anderen Rechnern ist kanshi hier konfiguriert. Die Konfiguration aller Schichten liegt in [`config/desktop/vivobook-asuslaptop-x515ja-r565ja/`](../../config/desktop/vivobook-asuslaptop-x515ja-r565ja/) (Stand 2026-12-15).

| Schicht | Eigene Dateien |
|---|---|
| `/etc/sway/config.d/` | `50-keyboard.conf` (Layout `de`, `nodeadkeys`; Touchpad: Tippen, natürliches Scrollen, `dwt`), `70-output.conf` (nur `eDP-1` mit `scale 1.3`, `adaptive_sync off`, startet kanshi bei jedem Neuladen) |
| `~/.config/sway/config.d/` | `kanshi.conf` (`exec kanshi`, doppelt zu `70-output.conf`) |
| kanshi | Profile `mobil` (nur internes Display) und `schreibtisch` (Dell P1911, 1440×900, oberhalb des internen Displays) |
| Noctalia | Abweichungen vom Standard in `noctalia-settings-vs-default.txt` |
| Flatpak-Overrides | Chrome darf `~/.local/share/icons` und `~/.local/share/applications` anlegen (für Web-Apps) |
| `~/.config/mimeapps.list` | Markdown öffnet Obsidian, Nushell-Skripte öffnen GNOME Text Editor |

Die Kommentare in `/etc/sway/config.d/` verweisen auf „docs/22“, ein Dokument außerhalb dieses Repositorys.

## Besonderheiten

- **Display:** internes 15,6-Zoll-Panel (Chimei Innolux, 1920×1080, 60 Hz), Skalierung 1.3. Am Schreibtisch zusätzlich ein Dell P1911 über HDMI.
- **Datenträger:** Intel Optane Memory H10 (Modell `HBRPEKNX0202A…`): erscheint als zwei NVMe-Geräte. `nvme0n1` (476,9 GB, QLC-Speicher) trägt das System (EFI 600 MB, `/boot` 2 GB, Btrfs 474,4 GB). `nvme1n1` (27,3 GiB, Optane-Cache) ist ohne Partitionen und ungenutzt; Linux verwendet den Optane-Teil nicht als Cache.
- **Boot:** UEFI, Secure Boot aus (`mokutil --sb-state`).
- **WLAN:** Realtek RTL8821CE (802.11ac).
- **Akku:** Kapazität 25,2 Wh von ursprünglich 37,1 Wh (68 %), Stand 2026-12-15.
- **Arbeitsspeicher:** 7,5 GiB, davon bei der Erfassung 5,3 GiB belegt; Swap nur über zram.

## Offene Punkte

- Image bleibt vorerst auf 44.20260825.0: Noctalia bleibt bei v4, und `noctalia-legacy` ist nicht mehr in Terra (siehe Logbuch 2026-12-15)
- kanshi wird doppelt gestartet (`kanshi.conf` und `70-output.conf`)
