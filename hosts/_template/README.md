# <machine-id>

Steckbrief: beschreibt den **aktuellen** Zustand des Rechners. Der Verlauf steht in [`log.md`](log.md).

| Feld | Wert |
|---|---|
| ID | `<machine-id>` |
| Hardware | `<Hardware Vendor>` `<Hardware Model>` |
| Basis | Fedora Sway Atomic / Bluefin |
| Image-Referenz | z. B. `ostree-image-signed:docker://ghcr.io/ublue-os/bluefin:stable` |
| Rolle | z. B. Arbeitslaptop, Familienrechner |
| Erfasst am | YYYY-MM-DD |

## Deployment

Gekürzte Ausgabe von `rpm-ostree status --booted`:

```text
```

## Gelayerte Pakete

| Paket | Seit | Grund |
|---|---|---|

## Kernel-Argumente

Abweichungen vom Standard (`rpm-ostree kargs`):

## Flatpaks

Liste in `config/flatpak/<machine-id>.list`.

## Container (Toolbx / Distrobox)

| Name | Image | Zweck |
|---|---|---|

## Besonderheiten

Hardware, Treiber, Firmware, bekannte Eigenheiten.

## Offene Punkte

-
