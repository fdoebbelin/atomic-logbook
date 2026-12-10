# Logbuch: lenovo-yoga-920-13ikb

Neueste Einträge oben. Format siehe [AGENTS.md, Abschnitt 7](../../AGENTS.md#7-logbuch-format).

### 2026-12-10 – Erfassung

- **Anlass:** Rechner ins Repository aufgenommen
- **Änderung:** keine, nur Bestandsaufnahme mit `hostnamectl | grep -iE "hardware (vendor|model)|operating system|kernel"` und `rpm-ostree status --booted`
- **Ergebnis:** Steckbrief angelegt. Rolle: Linux-Entwicklungssystem. Hardware: Lenovo YOGA 920-13IKB; OS: Fedora Linux 44.20260714.0 (Sway Atomic); Kernel: 7.1.3-200.fc44.x86_64. Läuft auf dem eigenen Image `noctarow` aus dem lokalen Podman-Speicher, ohne Signaturprüfung. Keine gelayerten Pakete.
- **Rückweg:** –
- **Image-Stand:** `ostree-unverified-image:containers-storage:quay.io/metarow/noctarow:44-amd64`, Version 44.20260714.0 (2026-08-14T17:33:07Z)
