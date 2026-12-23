# 0002 – Gemeinsames Image über quay.io, Anpassungen je Rechner in diesem Repository

| | |
|---|---|
| Status | teilweise ersetzt durch [ADR 0003](0003-vorgaben-fuer-alle-rechner-im-logbuch.md) (gemeinsame Konfiguration) |
| Datum | 2026-12-23 |
| Ersetzt | [ADR 0001](0001-image-im-projekt-noctarow.md), soweit es Vorgaben je Rechner und den Bau auf jedem Rechner betrifft |

## Kontext

Nach ADR 0001 baute jeder Rechner das Image selbst, und die Anpassungen an die Hardware lagen in NoctaRow unter `hosts/<name>/`. Nachteile:

- Die Notebooks laufen zwar mit demselben `Containerfile`, je nach Bautag aber mit anderen Paketständen.
- Jeder Rechner braucht Platz und Zeit für den Build, und das Image liegt doppelt auf der Platte.
- Angaben zu einem Rechner standen in zwei Repositories mit verschiedenen Ordnernamen. Die kanshi-Konfiguration des VivoBooks fehlte in NoctaRow ganz.

## Entscheidung

| NoctaRow | atomic-logbook |
|---|---|
| gemeinsames Image: `Containerfile`, `overlay/`, Build, Test, Veröffentlichung | alles, was nur einen Rechner betrifft: `hosts/<id>/files/`, Steckbrief, Logbuch |

- **Verteilung:** Das Basis-Image wird einmal gebaut und nach `quay.io/metarow/noctarow` (öffentlich) hochgeladen. `:45` ist der neueste Build, `:45.<datum>` ein fester Stand, `:stable` der geprüfte Stand. Die Notebooks folgen `:stable`.
- **Anpassungen je Rechner:** `hosts/<id>/files/` spiegelt die Zielpfade (`etc/…` → `/etc/…`, `home/…` → `~/…`). Diese Dateien sind das **Soll**. [`scripts/apply-host.sh`](../../scripts/apply-host.sh) zeigt die Unterschiede und kopiert erst mit `--apply`, vorher legt es Sicherungen an.
- `config/desktop/<id>/` bleibt eine Momentaufnahme des **Ist** und keine Quelle zum Einspielen.
- Was mehrere Rechner gleich brauchen, gehört ins Image, nicht in `hosts/<id>/files/`.
- `p8b75-v` behält sein lokal gebautes DisplayLink-Image, weil der Rechner Ende Dezember 2026 zurückgegeben wird. Seine Dateien sind mit umgezogen.

## Verworfene Alternativen

- **Weiter auf jedem Rechner bauen:** kein gemeinsamer Stand, siehe oben.
- **Anpassungen ins gemeinsame Image:** Das Image müsste die Hardware erkennen, und jede kleine Änderung bräuchte einen Build und einen Neustart.

## Folgen

- Das Repository ist öffentlich. Monitore stehen in kanshi deshalb mit Platzhalter statt Seriennummer (`"Dell Inc. DELL P1911 *"`).
- Die Anmeldung bei quay.io liegt nur auf dem Rechner, der hochlädt, nie im Repository.
- Zurück geht es am Rechner über das vorige Deployment oder für alle, indem `:stable` auf einen älteren Stand zeigt.
- Die alten Dateien aus NoctaRow `hosts/` samt Noctalia-4-Einstellungen stehen dort in der Git-Historie (`8084558`).

## Offen

- Signatur mit cosign und Build in CI. Bis dahin wird das Image ohne Signaturprüfung bezogen (`ostree-unverified-registry`).
