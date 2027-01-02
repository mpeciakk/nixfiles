# nixfiles

NixOS flake and dotfiles for two machines. `$HOME` is managed by [hjem](https://github.com/feel-co/hjem), not Home Manager.

| Host | Hardware | Traits |
|---|---|---|
| `pc` | x86_64 desktop, NVIDIA, [CachyOS kernel](https://github.com/xddxdd/nix-cachyos-kernel) | `graphical` `workstation` `gaming` |
| `laptop` | MacBook Air M2, [Aurora](https://github.com/aurora-silicon/nixos-aurora), encrypted disk | `graphical` `workstation` |

## Highlights

- **Ephemeral root**: an initrd service resets btrfs `@root` from `@root-blank` on every boot and keeps old roots in `@root-old`; each boot keeps the 10 newest of those (by subvolume ID) and deletes the rest. Only `@nix`, `@home`, `@persist` and `@nixos-state` survive. All of `/var/lib` lives in `/persist/var/lib`; other directories are bind-mounted from `/persist` through `persist.directories`.
- **Desktop**: [niri](https://github.com/barrulus/biri) (biri fork) under uwsm, greetd + tuigreet, Quickshell shell from a separate repo (`~/projects/quickshell-dynamic-island`).
- **Shell**: nushell with atuin, zoxide and carapace; sudo-rs instead of sudo.
- **Live dotfiles**: `config/` and `bin/` are symlinked to the repo checkout, not the store, so edits apply without a rebuild.
- **Two-machine sync**: Mutagen daemon; `mutagen-sessions` creates the sync sessions. `.git/index` stays per machine, so a global pre-commit hook (`bin/git-stale-index`) refuses to commit from an index older than a HEAD moved by the other machine. The sync hub is trusted like the machines themselves: it stores the synced files unencrypted, and because live dotfile links point into a synced repo, whoever can write there can run code as `m` on both machines.
- **herdr handover**: a bare `herdr` runs `herdr-sync takeover` first. It loads the other machine's saved session (layout, pane screens as of that machine's last herdr save, Claude resume ids) when that machine ran `herdr` more recently, by the takeover timestamps in `~/.local/share/herdr-state/takeover/` (Mutagen session `herdr-state`), not by file mtimes. A user path unit exports `session.json` with `session-history.json` on every herdr save; another stops the local server, with a notification, once the other machine takes over. Processes do not move. Replaced local state goes to `~/.config/herdr/takeover-backups/` (10 newest).

## Layout

```
hosts/<host>/        hardware, disks, per-host files (niri outputs, wallpapers)
system/              base for every host: Nix, boot, users, shell, persistence
features/<trait>/    modules enabled by the host's traits
config/              app configs linked into ~/.config (config/claude: settings.json, rules, personal agents, hooks and skills -> ~/.claude)
bin/                 scripts; those listed in dotfiles.bin go to ~/.local/bin
lib/                 mkHost and the dotfiles link helpers
```

`mkHost` imports every `.nix` file under `hosts/<host>/`, `system/` and each trait's `features/<trait>/`; there are no import lists.

## Usage

The repo must live at `~/projects/nixfiles`: the link helpers and `programs.nh.flake` point there.

```sh
nh os switch                                  # rebuild and switch
nh os build                                   # build only
nix fmt .                                     # alejandra
```

Update `nixpkgs` and `aurora` in one go (`nix flake update`): `laptop` runs on Aurora's nixpkgs, but its niri is built from ours and loads Aurora's Mesa, so our nixpkgs must not be older than Aurora's. The `laptop` build fails when it is.

Run `git add` on a new file in `config/` or `bin/` before rebuilding: the flake sees only tracked files, and a missing link target fails evaluation.

After deleting a linked file (here or on the other host), remove its dangling link before switching, or hjem activation fails:

```sh
find ~/.config ~/.local/bin ~/.claude -xtype l -lname '/home/m/*' -delete
```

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
- `~/projects/quickshell-dynamic-island`, `~/projects/claude-devflow` (CLAUDE.md, skills, agents and hooks of the Claude Code workflow) and `~/work/claude/knowledge-transfer` (synced by Mutagen or cloned by hand) before the first switch: hjem links them by absolute path and `hjem-activate@m` fails while they are missing
- key `~/.ssh/siriussync_ed25519` and a `Host siriussync` entry in `~/.ssh/config`: `mutagen-sessions` connects to the sync hub by that name
- herdr plugins, which live outside the repo: `herdr plugin install <owner>/<repo>` for each line of `config/herdr/plugins.list` (`herdr-navigator` builds with `cargo`), then `herdr plugin link ~/projects/nixfiles/config/herdr/plugins/vault-inbox`
- `laptop` only: `/persist/etc/machine-id` (`pc` derives it from the DMI UUID). Without it `rollback-root` skips the restore and the laptop gets a new machine-id on every boot. After the first boot:

  ```sh
  sudo install -d -m 0755 /persist/etc
  sudo install -m 0444 /etc/machine-id /persist/etc/machine-id
  ```