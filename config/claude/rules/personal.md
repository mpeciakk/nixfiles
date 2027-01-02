# Machines: `pc` (desktop), `laptop` (MacBook Air M2, Aurora)

- Only a turn's `[CTX] <host>` line names the machine, not the prompt or
  paths. No `[CTX]` → the turn belongs to no host.
- `~/projects`, `~/work`, `~/studies`, `~/obsidian`, `~/.claude/projects`:
  one working tree and one `.git` on both machines; a branch switch on one is
  a switch on both. `~/zs1` syncs without `.git`: separate history per
  machine.
- Per machine, not synced: `.git/index`,
  `.git/logs/{HEAD,refs/heads,refs/remotes}`, a linked worktree's index and
  logs. Phantom `MM` after the other machine
  committed or switched branch: `git diff HEAD --stat` empty → `git reset`.
- Also not synced: `out/`, `dist/`, `build/`, `target/`, `coverage/`, `*.log`,
  `*.tmp`, `node_modules/`, `.venv/` and `.git/MERGE_*`. A result the other
  machine needs goes elsewhere; finish a merge on the machine that started it,
  or its commit loses the second parent.
- Never run git in the same repo on both machines at once.
- A machine-dependent fact (spec, note, commit, report) names `pc` or
  `laptop`, never "this machine".

# Vault

- A decision or durable fact (architecture, closed decision, pitfall,
  deployment state) → a pointer to the `vault-inbox` session on the same
  machine: what it is about plus the repo file that describes it. Never task
  status, commit numbers or secrets; never write to the vault yourself.
- `vault-inbox` not listed → the fact stays in the repo; report it next time.
- Don't message other sessions in `/home/m/obsidian` unless I ask; I talk to
  them.

# Evidence

- State a cause only after measuring it; until then call it a hypothesis.

# Files

- Anything I will look at, use or upload goes to the project folder, never
  `/tmp` or `~`; temporary dirs hold only your intermediates.
