# lenovo-yoga-920-13ikb

Steckbrief: beschreibt den **aktuellen** Zustand des Rechners. Der Verlauf steht in [`log.md`](log.md).

| Feld | Wert |
|---|---|
| ID | `lenovo-yoga-920-13ikb` |
| Hardware | `Lenovo` `Lenovo YOGA 920-13IKB` |
| Basis | Fedora Sway Atomic, über das abgeleitete Image `noctarow` (eigenes Projekt, gepflegt über den Firmen-Account `metarow` auf quay.io) |
| Betriebssystem | Fedora Linux 44.20260714.0 (Sway Atomic) |
| Kernel | `7.1.3-200.fc44.x86_64` |
| Image-Referenz | `ostree-unverified-image:containers-storage:quay.io/metarow/noctarow:44-amd64` |
| Image-Version | 44.20260714.0 (2026-08-14T17:33:07Z) |
| Rolle | Linux-Entwicklungssystem (freiberufliche Arbeit) |
| Erfasst am | 2026-12-10 |

## Deployment

Gekürzte Ausgabe von `rpm-ostree status --booted`:

```text
State: idle
BootedDeployment:
● ostree-unverified-image:containers-storage:quay.io/metarow/noctarow:44-amd64
                   Digest: sha256:ba500daa0cbc553a68cba753994b576dca797e46bdddeecbbd48a55251ae26c1
                  Version: 44.20260714.0 (2026-08-14T17:33:07Z)
```

Auffällig:

- **`ostree-unverified-image`:** Die Signatur des Images wird beim Update nicht geprüft.
- **`containers-storage:`:** Das Image kommt aus dem lokalen Podman-Speicher, nicht direkt aus der Registry. `rpm-ostree upgrade` sieht ein neues Image deshalb erst, wenn es vorher mit `podman pull` lokal geholt wurde (_unbestätigt_, wie das auf diesem Rechner abläuft).
- Das Image ist nicht das Fedora-Standard-Image `quay.io/fedora/fedora-sway-atomic`, sondern das eigene Image `noctarow`.

## Gelayerte Pakete

Keine: `rpm-ostree status --booted` zeigt keine `LayeredPackages`.

| Paket | Seit | Grund |
|---|---|---|

## Kernel-Argumente

Abweichungen vom Standard (`rpm-ostree kargs`): _unbestätigt_

## Flatpaks

Liste in `config/flatpak/lenovo-yoga-920-13ikb.list` (noch nicht angelegt).

## Container (Toolbx / Distrobox)

_unbestätigt_

| Name | Image | Zweck |
|---|---|---|

## Besonderheiten

Hardware, Treiber, Firmware, bekannte Eigenheiten: noch nichts erfasst.

## Offene Punkte

- Klären, wie `noctarow` zum geplanten eigenen Image in `image/` steht (dasselbe, Basis dafür oder getrennt)
- Klären, ob ein signiertes Image (`ostree-image-signed:docker://…`) statt `ostree-unverified-image:containers-storage:…` möglich ist
- `rpm-ostree kargs`, `flatpak list --app` und `toolbox list` / `distrobox list` erfassen
