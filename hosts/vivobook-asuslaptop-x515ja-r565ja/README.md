# vivobook-asuslaptop-x515ja-r565ja

Steckbrief: beschreibt den **aktuellen** Zustand des Rechners. Der Verlauf steht in [`log.md`](log.md).

| Feld | Wert |
|---|---|
| ID | `vivobook-asuslaptop-x515ja-r565ja` |
| Hardware | `ASUSTeK COMPUTER INC.` `VivoBook_ASUSLaptop X515JA_R565JA` (15,6-Zoll-Laptop), Intel Core i5-1035G1 (4 Kerne, 8 Threads), 7,5 GiB RAM, Intel Iris Plus Graphics G1 (Ice Lake) |
| Basis | Fedora Sway Atomic, über das abgeleitete Image `noctarow` |
| Betriebssystem | Fedora Linux 45.20261223.0 (Sway Atomic) |
| Kernel | `7.3.10-300.fc45.x86_64` |
| Image-Referenz | `ostree-unverified-registry:quay.io/metarow/noctarow:stable` |
| Image-Version | 45.20261223.0 (2026-12-23T12:19:42Z), fester Stand `45.20261223.1`, Overlay-Stand NoctaRow `5c93aad` |
| Rolle | Zweiter Dozentenrechner. Hier werden Lehrprojekte vorbereitet, die über GitHub-Projekte auf anderen Systemen nutzbar werden sollen. |
| Erfasst am | 2026-12-15 |

## Deployment

Gekürzte Ausgabe von `rpm-ostree status`, Stand 2026-12-23:

```text
State: idle
Deployments:
● ostree-unverified-registry:quay.io/metarow/noctarow:stable
                   Digest: sha256:ef957a337e9d426423fd719aa2eb1cd31888bb9f7f9516eb20ecd79bd6e7a999
                  Version: 45.20261223.0 (2026-12-23T12:19:42Z)

  ostree-unverified-image:containers-storage:localhost/noctarow:45
                   Digest: sha256:db9cf5ba0649fd5b0bf3f26f3743a856e9cefd60d8cc2c596288c6fdb7088152
                  Version: 45.20261223.0 (2026-12-23T08:45:56Z)
                   Pinned: yes

  ostree-unverified-image:containers-storage:localhost/noctarow:44
                   Digest: sha256:4b7aaface27bc7263475292c50ae15e5c98673fdbb68760645a5613c537a9cca
                  Version: 44.20260825.0 (2026-08-25T13:11:14Z)
          LayeredPackages: edk2-ovmf qemu-kvm
                   Pinned: yes
```

Auffällig:

- **`quay.io/…:stable`:** gemeinsames, geprüftes Image aus dem Projekt NoctaRow (siehe [ADR 0002](../../docs/decisions/0002-image-ueber-quay-anpassungen-im-logbuch.md)). Aktualisieren: `sudo bootc upgrade` und neu starten.
- **`ostree-unverified-…`:** keine Signaturprüfung, wie auf den anderen Rechnern.
- **Rückweg:** Gepinnt sind `localhost/noctarow:45` und Fedora 44 mit Noctalia 4 und den gelayerten Paketen.
- **Updates:** kein Timer für Image oder Flatpaks, nur von Hand.

## Gelayerte Pakete

Keine. `qemu-kvm` und `edk2-ovmf` (seit 2026-10-19) waren laut Nutzer nur ein Test und sind seit dem Wechsel auf Fedora 45 am 2026-12-23 entfernt. Wie man die Windows-VM damit nachbaut, steht weiter in [`docs/runbooks/windows-vm.md`](../../docs/runbooks/windows-vm.md).

Paketquellen: `/etc/yum.repos.d/` ist leer. Fedora 45 bringt die Quellen unter `/usr/share/dnf5/repos.d/` mit: Fedora-Standardquellen, `google-chrome`, RPM Fusion `nvidia-driver` und `steam`.

## Kernel-Argumente

Abweichungen vom Standard (`rpm-ostree kargs`): keine eigenen.

```text
ostree=/ostree/boot.0/fedora/<checksum>/0 rhgb quiet root=UUID=<uuid> vconsole.keymap=de-nodeadkeys rootflags=subvol=root rw
```

## Flatpaks

Liste in [`config/flatpak/vivobook-asuslaptop-x515ja-r565ja.list`](../../config/flatpak/vivobook-asuslaptop-x515ja-r565ja.list): 14 Apps (Stand 2026-12-15). Bis auf zwei alle von Flathub, systemweit installiert. Abweichungen:

- `de.metarow.Notizblock`: Benutzerinstallation aus dem lokalen Remote `metarow-lokal` (eigene App, wie auf `p8b75-v`).
- `de.metarow.SmileysAdventure`: systemweit aus dem Remote `smileysadventure-origin`, also aus einer lokal installierten Bundle-Datei (eigene App).

Kein Timer für automatische Flatpak-Updates (anders als auf dem Yoga).

## Homebrew

Homebrew liegt unter `/var/home/linuxbrew/.linuxbrew`. 16 bewusst installierte Programme, kein Cask, Liste in [`config/brew/vivobook-asuslaptop-x515ja-r565ja.Brewfile`](../../config/brew/vivobook-asuslaptop-x515ja-r565ja.Brewfile), mit Abhängigkeiten 72 Formeln (Stand 2026-12-15). `shellcheck` 0.12.0 seit 2026-12-15.

## Programme im Home-Verzeichnis

Stand 2026-12-23, Inhalt von `~/.local/bin/`. Herkunft _unbestätigt_, wo nicht anders angegeben.

| Programm | Version | Ort |
|---|---|---|
| Claude Code | 2.1.357 | `~/.local/bin/claude` → `~/.local/share/claude/versions/` |
| Nushell | 0.115.1 | `~/.local/share/nushell/0.115.1/`, Link in `~/.local/bin/nu` |
| Helix | 25.07.1 | `~/.local/share/helix/25.07.1/`, Link in `~/.local/bin/hx` |
| Starship | 1.27.0 | `~/.local/bin/` |
| `flatpak-builder` | – | `~/.local/bin/`, Shellskript: `exec flatpak run org.flatpak.Builder "$@"` |
| `mermaid-view`, `ofm-preview` | – | `~/.local/bin/`, Nushell-Skripte für Yazi |
| `start-winpe` | – | `~/.local/bin/`, Kopie von `scripts/start-winpe.sh` (seit 2026-12-15; die alte Fassung liegt in `~/.local/share/winpe/start-winpe.orig`). Läuft seit 2026-12-23 nicht mehr, weil QEMU und OVMF fehlen |

`zoxide` (0.10.0) kommt hier nur über Homebrew. Rio ist nicht installiert, als Terminal dient `foot` aus dem Image.

## Container (Toolbx / Distrobox)

Toolbx; Distrobox ist nicht installiert. Die Container dienen den Lehrprojekten; Inhalt und Nachbau stehen in [`config/distrobox/README.md`](../../config/distrobox/README.md).

| Name | Image | Angelegt | Zweck |
|---|---|---|---|
| `kistenschieber` | `localhost/kistenschieber-toolbox:44`, gebaut aus dem `Containerfile` im Projekt Kistenschieber | 2026-12-08 | Lehrprojekt Kistenschieber (Tauri 2, p5.js) |
| `tauri-dev` | `registry.fedoraproject.org/fedora-toolbox:44`, von Hand eingerichtet, nachbaubar mit `scripts/create-tauri-dev.sh` | 2026-09-02 | Tauri-Kompaktkurs und weitere Tauri-Projekte |
| `rio-build` | `registry.fedoraproject.org/fedora-toolbox:44` | 2026-11-09 | baut Rio (`scripts/build-rio.sh`); Rio ist aber nicht installiert |

## Desktop

Sway 1.12 mit Noctalia 5.8.0 und kanshi 1.9.0 aus dem Image. Angemeldet wird über den Noctalia-Greeter (`greetd`), den Schlüsselbund stellt `oo7-daemon` bereit. Die Konfiguration aller Schichten liegt in [`config/desktop/vivobook-asuslaptop-x515ja-r565ja/`](../../config/desktop/vivobook-asuslaptop-x515ja-r565ja/) (Stand 2026-12-23).

| Schicht | Eigene Dateien |
|---|---|
| `/etc/sway/config.d/` | `50-keyboard.conf` (Layout `de`, `nodeadkeys`; Touchpad: Tippen, natürliches Scrollen, `dwt`), `70-output.conf` (nur `eDP-1` mit `scale 1.3`, `adaptive_sync off`, startet kanshi bei jedem Neuladen) |
| `~/.config/sway/config.d/` | `kanshi.conf` (`exec kanshi`, doppelt zu `70-output.conf`) |
| kanshi | Profile `mobil` (nur internes Display) und `schreibtisch` (Dell P1911, 1440×900, oberhalb des internen Displays) |
| Noctalia | `~/.config/noctalia/10-default.toml` (Vorgabe für alle, aus [`hosts/_default/`](../_default/files/)) und `config.toml` (Abweichungen): Sperre nach 5 min, Bildschirm aus nach 6 min, Ruhezustand nach 30 min nur im Akkubetrieb. Verwaltet in [`files/`](files/) |
| Greeter | `/etc/noctalia-greeter/greeter.toml` (Layout `de nodeadkeys`, `eDP-1` mit Skalierung 1.3), ebenfalls in [`files/`](files/) |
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

- Nach dem Wechsel auf Fedora 45 noch zu prüfen: siehe „Unbestätigt“ im Logbuch 2026-12-23
- kanshi wird doppelt gestartet (`kanshi.conf` und `70-output.conf`); es bleibt nur eine Instanz übrig
