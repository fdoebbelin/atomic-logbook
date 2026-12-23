# atomic-logbook

**English** · [Deutsch](README.de.md)

Setup and operations log for my Fedora Sway Atomic and Bluefin machines: rpm-ostree/bootc, Flatpak, Toolbx/Distrobox, dotfiles and runbooks. Maintained together with AI coding agents.

## What this is

This repository follows four image-based ("atomic") Linux desktops from the first install through day-to-day operation. It holds:

- **a logbook per machine**: what was installed, changed, broken and fixed, and why;
- **configuration** that can be applied again: dotfiles, Flatpak lists, Distrobox definitions, `ujust` recipes;
- **runbooks** for recurring tasks such as updates, rollbacks and rebases;
- **the move to a custom bootc image**: which machine runs which image, and how to go back. The image itself is built in a separate project, NoctaRow, and is to be distributed via quay.io; adjustments for a single machine live here (see [ADR 0002](docs/decisions/0002-image-ueber-quay-anpassungen-im-logbuch.md), in German).

The repository is public on purpose, in case it helps others who run Sway Atomic or Bluefin. That is also why it never contains secrets or identifying data (see [Privacy](#privacy)).

## Machines

Machines are named after their hardware model, not their hostname. The ID comes from:

```bash
./scripts/machine-id.sh
```

The script reads `hostnamectl | grep -i "hardware model"` and turns the result into a lowercase slug, for example `Hardware Model: ThinkPad T14 Gen 3` → `thinkpad-t14-gen-3`. If two machines share a model, the second one gets the suffix `-2`.

| ID | Base | Role | Status |
|---|---|---|---|
| [`lenovo-yoga-920-13ikb`](hosts/lenovo-yoga-920-13ikb/) | Fedora Sway Atomic (`noctarow` image) | Linux development system | recorded |
| [`p8b75-v`](hosts/p8b75-v/) | Fedora Sway Atomic (`noctarow-displaylink` image) | Lecturer desktop (until end of December 2026) | recorded |
| [`vivobook-asuslaptop-x515ja-r565ja`](hosts/vivobook-asuslaptop-x515ja-r565ja/) | Fedora Sway Atomic (`noctarow` image) | Second lecturer machine; prepares teaching projects | recorded |
| _tbd_ | | | not yet recorded |

Each machine gets a folder `hosts/<id>/` with a profile (`README.md`, current state) and a log (`log.md`, history). Shared configuration for all machines is in `hosts/_default/files/`, deviations of a single machine are in `hosts/<id>/files/`. `scripts/apply-host.sh` installs both (see [ADR 0003](docs/decisions/0003-vorgaben-fuer-alle-rechner-im-logbuch.md), in German). Templates are in [`hosts/_template/`](hosts/_template/).

## Layout

```text
atomic-logbook/
├── README.md, README.de.md   project overview (EN/DE)
├── AGENTS.md                 rules for AI agents
├── CLAUDE.md                 imports AGENTS.md for Claude Code
├── HANDOFF.md                current state and next steps between sessions
├── hosts/_default/           shared configuration (files/) for all machines
├── hosts/<id>/               profile, log and deviations (files/) for each machine
├── scripts/                  helper scripts (machine-id.sh, apply-host.sh,
│                             collect-desktop-config.sh, build-rio.sh,
│                             create-tauri-dev.sh, start-winpe.sh, …)
├── docs/runbooks/            step-by-step guides, e.g. Windows VM (more planned)
├── docs/decisions/           architecture decision records (in German)
├── config/flatpak/           Flatpak list per machine
├── config/brew/              Homebrew list (Brewfile) per machine
├── config/desktop/<id>/      Sway, kanshi, Noctalia, Flatpak overrides, default apps per machine
├── config/nushell/           Nushell and Starship prompt config
├── config/yazi/              Yazi file manager with preview scripts
├── config/systemd/system/    systemd units, e.g. Flatpak update timer
├── config/distrobox/         Toolbx/Distrobox containers: purpose and how to rebuild
└── config/                   dotfiles, ujust recipes              (planned)
```

## Principles

1. **Write it down.** Every change to a machine goes into its log in the same session, including how to undo it.
2. **Keep the base image clean.** Install software in this order of preference:
   1. Flatpak for desktop apps
   2. Toolbx or Distrobox for development tools and CLI programs
   3. Homebrew for CLI tools on Bluefin
   4. the custom image (NoctaRow), for system-level things every machine needs
   5. `rpm-ostree install` (layering), only as a documented exception
3. **A way back.** Before risky steps (rebase, kernel arguments, firmware), pin the current deployment so a rollback is always possible.
4. **Configuration over notes.** Anything that has to be done on more than one machine becomes a file in `hosts/_default/` or `config/`, or part of the image.

## Working with AI agents

Agents read [`HANDOFF.md`](HANDOFF.md) first and then [`AGENTS.md`](AGENTS.md). AGENTS.md holds the rules: privacy, risk levels for commands, log format. HANDOFF.md holds the current state, open decisions and next steps, and is updated at the end of every session.

## Privacy

This repository never contains passwords, tokens, keys, serial numbers, MAC or IP addresses, hostnames, usernames, Wi-Fi names or the machine ID from `/etc/machine-id`. Command output is redacted with placeholders such as `<user>` or `<ip>` before it is committed.

## Roadmap

- [ ] Record all four machines in `hosts/`
- [ ] Runbooks: update, rollback, rebase, pinning
- [ ] Collect Flatpak lists, Distrobox definitions and dotfiles
- [x] Decide how to build the image: plain Containerfile, in the NoctaRow project
- [x] Rebase the first machine onto the custom image
- [ ] Decide in NoctaRow on CI builds and signing with cosign (currently built locally, unsigned)
- [ ] Publish the shared image on quay.io and move both notebooks to it

## License

Not chosen yet.
