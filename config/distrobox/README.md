# Toolbx- und Distrobox-Container

Hier steht, welche Container auf den Rechnern laufen, wofür sie da sind und wie man sie auf einem anderen Rechner nachbaut. Bisher sind alle Container Toolbx-Container; Distrobox ist auf keinem erfassten Rechner installiert.

Grundsatz: Ein Container lässt sich jederzeit neu anlegen. Was wichtig ist, liegt im Home-Verzeichnis, das Toolbx mit dem Host teilt, oder in einem Git-Repository.

## Lehrprojekte

Auf dem zweiten Dozentenrechner (`vivobook-asuslaptop-x515ja-r565ja`) werden Lehrprojekte vorbereitet. Sie sollen über GitHub-Projekte auch auf anderen Systemen nutzbar sein. Deshalb bringt jedes Projekt möglichst seine eigene Container-Definition mit, und hier steht nur der Verweis.

| Container | Definition | Projekt | Rechner |
|---|---|---|---|
| `kistenschieber` | im Projekt: `toolbox/Containerfile`, angelegt mit `werkzeuge/toolbox.sh` | `github.com/<github-user>/Kistenschieber` | VivoBook |
| `tauri-dev` | [`scripts/create-tauri-dev.sh`](../../scripts/create-tauri-dev.sh) | `github.com/<github-user>/Tauri-Kompaktkurs` (und weitere Tauri-Projekte) | VivoBook, `p8b75-v` (_unbestätigt_, ob gleich aufgebaut) |
| `rio-build` | [`scripts/build-rio.sh`](../../scripts/build-rio.sh) | baut das Terminal Rio, kein Lehrprojekt | Yoga, VivoBook, `p8b75-v` |

### `kistenschieber`

Entwicklungsumgebung für das Lehrprojekt „Kistenschieber“ (Tauri 2 mit p5.js). Das Image `localhost/kistenschieber-toolbox:<fedora-version>` wird aus dem `Containerfile` im Projekt gebaut und enthält:

- Rust, `cargo`, `clippy`, `rustfmt` und C-Compiler aus Fedora (kein rustup)
- Tauri-Abhängigkeiten: `webkit2gtk4.1-devel`, `openssl-devel`, `libappindicator-gtk3-devel`, `librsvg2-devel`, `libxdo-devel`, `file`
- `tauri-cli` 2 unter `/usr/local/bin`
- Chromium, Python 3 und `uv`; `BROWSER_PFAD=/usr/bin/chromium-browser`

Nachbauen, auf dem Host:

```bash
git clone https://github.com/<github-user>/Kistenschieber.git
cd Kistenschieber
werkzeuge/toolbox.sh          # Image bauen, Toolbox anlegen
werkzeuge/toolbox.sh --neu    # Image neu bauen, Toolbox ersetzen
toolbox enter kistenschieber
cargo tauri dev
```

**Rückweg:** `toolbox rm --force kistenschieber` und `podman rmi localhost/kistenschieber-toolbox:<fedora-version>`.

### `tauri-dev`

Allgemeiner Container für Tauri 2, genutzt vom Tauri-Kompaktkurs. Anders als `kistenschieber` wurde er von Hand angelegt (2026-09-02). Das Skript [`scripts/create-tauri-dev.sh`](../../scripts/create-tauri-dev.sh) baut den Inhalt nach, wie er auf dem VivoBook vorgefunden wurde:

- Image `registry.fedoraproject.org/fedora-toolbox` in der Fedora-Version des Hosts
- `dnf group install c-development`
- `webkit2gtk4.1-devel`, `openssl-devel`, `libappindicator-gtk3-devel`, `librsvg2-devel`, `libxdo-devel`
- Rust über rustup (stable, vorgefunden: rustc 1.98.0) und `tauri-cli` 2 (vorgefunden: 2.11.4)

Rust liegt **nicht** in `~/.cargo`, sondern je Container in `~/.local/share/toolbox/<container>/{cargo,rustup}`. So stören sich Container und Host nicht. Das funktioniert nur, wenn die Shell im Container diese Pfade setzt. Auf dem VivoBook steht dafür in `~/.config/nushell/env.nu`:

```nu
if ("/run/.toolboxenv" | path exists) {
    let box = (open /run/.containerenv | from toml | get name)

    $env.CARGO_HOME = ($env.HOME | path join ".local/share/toolbox" $box "cargo")
    $env.RUSTUP_HOME = ($env.HOME | path join ".local/share/toolbox" $box "rustup")
    $env.PATH = ($env.PATH | prepend ($env.CARGO_HOME | path join "bin"))
}
```

Die Fassung in [`config/nushell/`](../nushell/) enthält diesen Block (Abschnitt `toolbox`).

Nachbauen, auf dem Host:

```bash
scripts/create-tauri-dev.sh
toolbox enter tauri-dev
cargo tauri --version
```

Das Skript lässt sich gefahrlos wiederholen. Ein vollständiger Lauf auf einem frischen Rechner ist _unbestätigt_.

**Rückweg:** `toolbox rm --force tauri-dev` und `rm -rf ~/.local/share/toolbox/tauri-dev`.

### `rio-build`

Baut das Terminal Rio aus crates.io, siehe Kommentar in [`scripts/build-rio.sh`](../../scripts/build-rio.sh). Auf dem VivoBook ist der Container vorhanden, Rio aber nicht installiert.
