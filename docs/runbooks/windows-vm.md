# Windows in einer VM auf einen echten Datenträger installieren

Eingerichtet auf `vivobook-asuslaptop-x515ja-r565ja` vom 2026-10-19 bis zum 2026-12-23, seither auf keinem Rechner. Mit dieser Anleitung lässt sich das auf jedem Rechner mit Fedora Sway Atomic oder Bluefin nachbauen.

## Wozu

Eine QEMU/KVM-VM bootet ein Windows-Installations-ISO mit UEFI-Firmware (OVMF). Als Festplatte bekommt sie einen **ganzen echten Datenträger**, zum Beispiel eine SSD im USB-Gehäuse. Windows wird also direkt auf diesen Datenträger installiert, ohne dass der Rechner selbst neu starten oder Windows booten muss. Der Datenträger kann danach in einen anderen Rechner eingebaut oder dort gebootet werden.

## Bestandteile

| Teil | Woher | Zweck |
|---|---|---|
| `qemu-kvm` | Fedora-Paket, gelayert | Emulator mit KVM-Beschleunigung (`qemu-system-x86_64`) |
| `edk2-ovmf` | Fedora-Paket, gelayert | UEFI-Firmware für die VM (`/usr/share/edk2/ovmf/OVMF_CODE.fd`, Vorlage `OVMF_VARS.fd`) |
| [`scripts/start-winpe.sh`](../../scripts/start-winpe.sh) | dieses Repository | startet die VM mit Datenträger und ISO |
| Windows-ISO | Microsoft | Installationsmedium, nicht im Repository |

### Warum Layering

Nach [AGENTS.md, Abschnitt 5](../../AGENTS.md#5-software-installieren-reihenfolge) ist Layering die Ausnahme. Begründung:

1. **Flatpak:** GNOME Boxes ist als Flatpak verfügbar. Über die Sandbox kommt es aber nicht ohne Weiteres an ein rohes Blockgerät wie `/dev/sda` mit Root-Rechten, und genau das braucht diese Aufgabe.
2. **Toolbx:** QEMU ließe sich in einem Container installieren, `/dev/kvm` ist dort verfügbar. Der Zugriff auf einen ganzen Datenträger braucht aber `sudo` im Container, und Fehler dabei treffen direkt die Hardware. Auf dem Host ist das übersichtlicher. Das wurde nicht ausprobiert.
3. **Homebrew:** bietet kein OVMF.
4. **Eigenes Image:** die richtige Stelle, wenn mehrere Rechner das brauchen. Zurzeit ist das nicht der Fall.

Entscheidung des Nutzers vom 2026-12-23: Die Pakete waren nur ein Test und sind beim Wechsel auf Fedora 45 entfallen.

## Einrichten

Ändernd, leicht umkehrbar. Erst danach neu starten, damit das neue Deployment aktiv wird:

```bash
rpm-ostree install qemu-kvm edk2-ovmf
systemctl reboot
```

Prüfen:

```bash
rpm -q qemu-kvm edk2-ovmf
ls -l /dev/kvm
```

**Rückweg:** `rpm-ostree uninstall qemu-kvm edk2-ovmf` und neu starten, oder `rpm-ostree rollback`.

Das Skript braucht man nicht zu installieren, es läuft direkt aus dem Repository. Auf dem VivoBook liegt eine Kopie als `~/.local/bin/start-winpe`.

## Benutzen

1. Windows-ISO herunterladen, zum Beispiel nach `~/Downloads/`.
2. Ziel-Datenträger anschließen und das Gerät ermitteln:
   ```bash
   lsblk -o NAME,SIZE,MODEL,TRAN,MOUNTPOINTS
   ```
   Den Datenträger am Modell und an der Größe erkennen. `TRAN` ist bei USB-Gehäusen `usb`.
3. VM starten:
   ```bash
   scripts/start-winpe.sh /dev/sdX ~/Downloads/<windows>.iso
   ```
   Das Skript verweigert Datenträger mit eingebundenen Partitionen, zeigt den Datenträger an und fragt nach `yes`. Danach fragt `sudo` nach dem Passwort.
4. In der VM Windows wie gewohnt installieren. **Alles auf dem Datenträger kann überschrieben werden.**
5. Nach der Installation lässt sich das System ohne ISO erneut starten: `scripts/start-winpe.sh /dev/sdX`

Die UEFI-Variablen der VM (Bootreihenfolge) liegen in `~/.local/share/winpe/vars.fd`. Fürs Zurücksetzen die Datei löschen, beim nächsten Start wird sie neu aus der Vorlage angelegt.

## VM-Einstellungen

Wie im ursprünglichen Skript: Maschinentyp `q35`, CPU `host`, 4 GiB RAM, Datenträger über einen AHCI-Controller (Windows bringt den Treiber mit, VirtIO-Treiber sind nicht nötig), `cache=none`.

_Unbestätigt:_ Die VM hat weder TPM noch Secure Boot. Ob der Windows-11-Installer das ohne Umweg akzeptiert, hängt von der ISO-Version ab. Falls nicht, wären `swtpm` und `OVMF_CODE.secboot.fd` nötig. Das ist bisher nicht eingerichtet.
