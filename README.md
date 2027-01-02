# nixfiles

NixOS flake and dotfiles for my two machines, a desktop and a laptop that share one working tree.

| Host | Hardware | Traits |
|---|---|---|
| `pc` | x86_64 desktop, NVIDIA, [CachyOS kernel](https://github.com/xddxdd/nix-cachyos-kernel) | `graphical` `workstation` `gaming` |
| `laptop` | MacBook Air M2, [Aurora](https://github.com/aurora-silicon/nixos-aurora), encrypted disk | `graphical` `workstation` |

## Written for this repo

- **One Git repository on two machines** ([`bin/git-stale-index`](bin/git-stale-index)). Mutagen keeps the projects in sync, `.git` included, but `.git/index` and the reflogs stay per machine. After a commit on one machine, the index on the other is out of date, and a commit from it would undo the first one. A global pre-commit hook notices that HEAD moved without the local reflog and refuses the commit until the index is rebuilt.
- **The disk password also logs in** ([`hosts/laptop/login.nix`](hosts/laptop/login.nix)). On the first login after boot, a small greetd greeter lets PAM read the LUKS password from the kernel keyring and starts the session. If that fails, and on every later login, the usual tuigreet asks for the password.

## Overview

- **Ephemeral root** ([`system/persistence.nix`](system/persistence.nix)): on every boot an initrd service replaces btrfs `@root` with a snapshot of `@root-blank` and keeps the 10 newest old roots in `@root-old`. `@nix`, `@home`, `@persist` and `@nixos-state` survive. `/var/lib` is `/persist/var/lib`, except `/var/lib/nixos`, which is the subvolume `@nixos-state`. Other directories are bind-mounted from `/persist` through `persist.directories`.
- **Desktop**: [niri](https://github.com/barrulus/biri) (biri fork) under uwsm, greetd with tuigreet, and a Quickshell shell from [quickshell-dynamic-island](https://github.com/mpeciakk/quickshell-dynamic-island) (private).
- **Claude Code**: instructions, skills, agents and hooks come from [claude-devflow](https://github.com/mpeciakk/claude-devflow); `config/claude` holds only personal settings, rules and hooks.
- **Shell**: nushell with atuin, zoxide and carapace; sudo-rs instead of sudo.
- **Live dotfiles**: `config/` and `bin/` are symlinked to the repo checkout, not the store, so edits apply without a rebuild.

## Why not

- **Home Manager**: [hjem](https://github.com/feel-co/hjem) is closer to the dotfiles setup I already had. Home Manager is the more orthodox choice, but there was no point in forcing the config into it.
- **An impermanence module**: only the root is wiped and `/home` stays. One initrd service and plain bind mounts do that. nixos-core did it here before, used for persistence alone, and cost a Rust build on both architectures and a list of disabled components to check at every update.

## Layout

```
hosts/<host>/        hardware by topic (kernel, disk, network, ...), per-host files (niri outputs, wallpapers)
system/              base for every host: Nix, boot, users, shell, persistence
features/<trait>/    modules enabled by the host's traits
config/              app configs linked into ~/.config (config/claude -> ~/.claude)
bin/                 scripts; those listed in dotfiles.bin go to ~/.local/bin
lib/                 mkHost and the dotfiles link helpers
```

`mkHost` imports every `.nix` file under `hosts/<host>/`, `system/` and each trait's `features/<trait>/`; there are no import lists. `home` is an alias for `hjem.users.m`.

The Nix code has no comments; `git log <file>` gives the reasons, and `git log -- hosts/<host>/hardware.nix` the older ones, from before that file was split by topic. [`legcord.nix`](features/graphical/legcord.nix), [`gpu-memory-floor.nix`](hosts/laptop/gpu-memory-floor.nix) and [`video-firmware.nix`](hosts/laptop/video-firmware.nix) each work around an upstream bug; their logs say when to remove them.

## Usage

The repo must live at `~/projects/nixfiles`: the link helpers and `programs.nh.flake` point there.

```sh
nh os switch                                  # rebuild and switch
nh os build                                   # build only
nix fmt .                                     # alejandra
```

Update `nixpkgs` and `aurora` in one go (`nix flake update`): `laptop` runs on Aurora's nixpkgs, but its niri is built from ours and loads Aurora's Mesa, so our nixpkgs must not be older than Aurora's. The `laptop` build fails when it is.

Run `git add` on a new file in `config/` or `bin/` before rebuilding: the flake sees only tracked files, and a missing link target fails evaluation.

## Sync between the machines

`mutagen-sessions` creates the Mutagen sessions, all through one hub; `mutagen-check` lists the sessions that are not in sync. The hub is trusted like the machines themselves: it stores the files unencrypted, and because live dotfile links point into a synced repo, whoever can write there can run code as `m` on both machines.

A bare `herdr` runs `herdr-sync takeover` first. If the other machine started `herdr` more recently, its saved session (layout, pane screens, Claude resume ids) is loaded here, and the herdr server there stops with a notification. Running processes do not move. The replaced local session goes to `~/.config/herdr/takeover-backups/` (10 newest).

## Fresh install

`nixos-install` on `pc` needs the kernel's cache, otherwise it compiles the kernel:

```sh
nixos-install --flake .#pc \
  --option extra-substituters https://cache.lantian.pub/lantian \
  --option extra-trusted-public-keys 'lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ='
```

Not created by the config:

- btrfs labelled `nixos` with subvolumes `@root`, `@root-blank`, `@nix`, `@home`, `@persist`, `@nixos-state`.
- the directory `/persist/var/lib`: it is mounted in the initrd, before anything could create it
- `pc` only: the ESP labelled `BOOT`. `laptop` shares its encrypted partition with a small Aurora system, kept as a way back: [AURORA.md](hosts/laptop/AURORA.md)
- password hash for `m` in `/persist/secrets/m.passwd` (users are immutable, root is locked)
- `~/projects/quickshell-dynamic-island`, `~/projects/claude-devflow` and `~/projects/ernest` (private; the `ernest` skill and the script of `ernest-sesje.service`), synced by Mutagen or cloned by hand before the first switch: hjem links them by absolute path and `hjem-activate@m` fails while they are missing
- key `~/.ssh/siriussync_ed25519` and a `Host siriussync` entry in `~/.ssh/config`: `mutagen-sessions` connects to the sync hub by that name
- herdr plugins, which live outside the repo: `herdr plugin install <owner>/<repo> --ref <commit>` for each `<owner>/<repo>@<commit>` line of `config/herdr/plugins.lock` (`herdr-navigator` builds with `cargo`), then `herdr plugin link ~/projects/nixfiles/config/herdr/plugins/vault-inbox`
- `laptop` only: `/persist/etc/machine-id` (`pc` derives it from the DMI UUID). Without it `rollback-root` skips the restore and the laptop gets a new machine-id on every boot. After the first boot:

  ```sh
  sudo install -d -m 0755 /persist/etc
  sudo install -m 0444 /etc/machine-id /persist/etc/machine-id
  ```

## License

[MIT](LICENSE), except `config/claude/hooks/herdr-agent-state.sh`, which comes from [herdr](https://github.com/herdrdev/herdr) under [Apache-2.0](https://github.com/herdrdev/herdr/blob/master/LICENSE).
