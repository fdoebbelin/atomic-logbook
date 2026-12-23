# Gemeinsames Image veröffentlichen und beziehen

Hintergrund: [ADR 0002](../decisions/0002-image-ueber-quay-anpassungen-im-logbuch.md). Befehle für Nushell.

_Stand 2026-12-23: Abschnitte 1 bis 3 auf dem VivoBook durchgeführt, 2 und 3 auch auf dem Yoga. Abschnitt 4 (spätere Updates) ist noch nicht erprobt._

## 1. Bauen und hochladen (ein Rechner)

Einmalig bei quay.io anmelden, am besten mit einem Robot-Account, der nur auf dieses Repository schreiben darf. Benutzername und Token fragt der Befehl ab, sie gehören in keine Datei:

```nu
podman login quay.io
```

```nu
cd ~/Projekte/NoctaRow
use scripts/noctarow.nu *
noctarow build --no-cache
noctarow release
```

`release` lädt den Build als `:45` und `:45.<datum>` hoch. Nach dem Test im Container freigeben, das Datum aus der Ausgabe übernehmen:

```nu
noctarow promote 45.<datum>
```

**Rückweg:** `noctarow promote` mit dem vorigen festen Stand.

## 2. Notebook umstellen (einmalig)

Riskanter Schritt nach AGENTS.md, Abschnitt 6: vorher pinnen, Rückweg ins Logbuch.

```nu
rpm-ostree status
sudo ostree admin pin 0
sudo bootc switch quay.io/metarow/noctarow:stable
systemctl reboot
```

`pin 0` schützt das oberste Deployment in `rpm-ostree status`. Es muss das laufende sein (`●`).

**Rückweg:** im GRUB-Menü das gepinnte Deployment wählen, oder `sudo bootc rollback` und neu starten.

## 3. Anpassungen des Rechners einspielen

Erst nach dem Neustart, weil Leiste und Dock aus dem neuen Image kommen. Das Skript lässt die Noctalia-Datei sonst aus.

```nu
cd ~/Projekte/atomic-logbook
git pull
scripts/apply-host.sh
scripts/apply-host.sh --apply
swaymsg reload
kanshictl reload
noctalia msg config-reload
```

Der erste Aufruf zeigt nur die Unterschiede. Steht dort eine Änderung, die auf dem Rechner bleiben soll, zuerst die Datei im Repository anpassen: gilt sie für alle Rechner, unter `hosts/_default/files/`, sonst unter `hosts/<id>/files/` ([ADR 0003](../decisions/0003-vorgaben-fuer-alle-rechner-im-logbuch.md)).

**Rückweg:** Dateien aus `~/.local/state/atomic-logbook/backup/<zeitpunkt>/` zurückkopieren.

## 4. Spätere Updates

```nu
sudo bootc upgrade
systemctl reboot
```
