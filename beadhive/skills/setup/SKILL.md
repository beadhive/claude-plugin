---
name: setup
description: "Phase 0-4 onboarding driver: walks a macOS or Linux user from zero to a configured Beadhive workspace. Owns the PRE-bh bootstrap (the native bh install: installer script, Homebrew or cargo binstall, then the Nix flake; moves uv tool, pipx and pip copies off), wires the MCP server at user scope, runs 'bh setup check' to gate post-bh deps, and hands off to 'bh config init' and the setup-git-workspace sub-skill. Every step probes before acting — safe to re-run. Use when setting up a Beadhive workspace on a new machine or resuming a partial setup. This is machine setup, not hive onboarding (that's `bh hive onboard`, covered by the control skill)."
---

# setup — macOS or Linux → Beadhive workspace

You are guiding a macOS or Linux user (with Claude Code already running) to a fully
configured Beadhive workspace. Drive each phase interactively, pausing at each skip-point so the
user can confirm their starting situation. Re-runs are safe — probe before you act.

## Skip-point map — join at the right rung

Ask the user which phase applies to their current state before you begin:

| Skip when... | Jump to |
|---|---|
| `brew` already installed, or not using Homebrew | Phase 1b (uv, a runtime need) |
| ready to install `bh` | Phase 2 (install bh) |
| `bh` installed natively or by the flake, MCP not wired | Phase 2b (wire MCP) |
| `bh` installed and MCP wired | Phase 3 (run bh setup check) |
| `bh setup check` already green | Phase 4 (bh config init) |
| config already initialised | Phase 5 (git-workspace walkthrough) |

Whatever the starting rung, a `bh` that came from `uv tool install`, pipx or pip gets the
[move-off notice](#installed-with-uv-tool-install-pipx-or-pip-move-off-now) first.

**You do not need an HQ.** One machine works on its own: install `bh`, run `bh config init`,
onboard a repo, then run `bh work ready`. **Agents:** do not set up, join or register with an HQ
unless the user says "I'm joining an existing HQ as a bead frame" or "I'm setting up an HQ".
Never guess an HQ address. Beadhive's own HQ is private and is not for users.

This walk is for one machine with no HQ, and needs no server of your own and no Beadhive account.

Supported platforms are Linux (x86_64, arm64) and macOS on Apple Silicon. **Intel (x86_64) macOS
is not supported**: there is no install route, so stop and say so.

If the user is unsure, start at Phase 0 and let the probes decide.

---

## Phase 0 — confirm the bh plugin is installed

The `setup` skill you are reading is bundled inside the `bh` Claude Code plugin. If you are
already reading this, the plugin is installed. Nothing to do — move to Phase 1.

If a user asks how to get here from absolute zero, the one-time bootstrap is:

```sh
claude plugin marketplace add beadhive/claude-plugin
claude plugin install bh@beadhive
```

Restart Claude Code, then invoke `/bh:setup` or load the `setup` skill.

---

## Phase 1a — install Homebrew (pre-bh)

This phase is macOS-specific and only for the Homebrew route.
**On Linux, skip straight to Phase 1b** (to use Linuxbrew there, just run Phase 2's `brew`
command). Homebrew is one of three native routes, so it is not required: the installer script
and cargo binstall need none, and Linuxbrew is optional on Linux.

**Probe first (macOS):**

```sh
command -v brew
```

If `brew` is found, or the user picks another route, skip to Phase 1b.

If missing and wanted, install Homebrew (macOS):

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

After the installer exits, follow any shell-profile instructions it prints (typically
`eval "$(/opt/homebrew/bin/brew shellenv)"`). Verify:

```sh
brew --version
```

---

## Phase 1b — uv, a runtime need of the native bh

**Keep `uv`.** The native `bh` uses `uv` to fetch its Python payload on the first run of each
version. It is not a way to install `bh`, and there is normally nothing to install here:

- Homebrew installs `uv` as a dependency of `bh`.
- The installer script and cargo binstall builds use a `uv` on `PATH` (0.12.1 or newer), or
  download a pinned copy once if there is none.

So move on to Phase 2. Only an offline host, or one with `BH_UV_DOWNLOAD=0`, has to provide `uv`
itself; see
[the first run and uv](https://github.com/beadhive/beadhive/blob/main/INSTALL.md#the-first-run-and-uv-standalone-archives).

---

## Installed with uv tool install, pipx or pip? Move off now

**STRONGLY recommended: move off immediately.** `uv tool install`, pipx and pip are
**no longer the path forward** for installing `bh`. Upgrading that copy is not the fix; switch.
Probe read-only with `uv tool list`, `pipx list` and `pip show beadhive`.

1. **Install natively first** (Phase 2): Homebrew, the attested installer script or cargo
   binstall. The second choice is the Nix flake.
2. **Keep MCP working.** The installer script and cargo binstall ship only `bh`, so create the
   `bh-mcp` link (Phase 2).
3. **Never `uv tool uninstall` on a host that has adopted the release pointer.** This holds even
   when nothing uses the old copy and the grep below is empty: uv deletes whatever now sits at its
   recorded entry points, so it removes the release-pointer links `~/.local/bin/bh`, `bh-mcp` and
   `bh-host-daemon`. The host has adopted if `ls -l ~/.local/bin/bh*` shows links into
   `.beadhive` (or your `BH_HOME`), or `bh host runtime status` (bh 0.45.0 or later) names a `current` release.
4. **Do NOT uninstall the old copy yet** either if any of these applies:
   - this host runs a daemon or a frame, or has any beadhive unit, and a unit, drop-in or link
     still depends on the old copy (Frame Bridge and dolt `ExecStartPre` can still run the uv
     environment's python). Check with
     `grep -rn 'uv/tools/beadhive' /etc/systemd/system ~/.config/systemd/user`
     (macOS: `~/Library/LaunchAgents`);
   - the user needs the `github` or `xtdb` extra, or plugin packages added with `--with`. There is
     no native or flake replacement for those yet, so they keep their uv copy.

   Never remove a `just install` source build this way either.
5. **Otherwise remove the old copy** so it does not shadow the new one on `PATH`. Offer whichever
   of `uv tool uninstall beadhive`, `pipx uninstall beadhive` or `pip uninstall beadhive`
   matches, and wait for approval. Then open a new shell and check `bh --version` and `bh doctor`.

**OTel:** Homebrew, installer script and cargo binstall installs get no `otel` extra, so a uv
user who relies on OTel would lose it on those routes. The Nix flake carries the extra.

**Hosts** (daemon or frame) move to the release pointer (bh 0.45.0 or later). On a
non-frame host run `bh host runtime adopt` once (it may require `--allow-unverified-launcher`), then upgrade with
`bh host runtime stage`, `switch` and `confirm`. A frame refuses that flag and switches only in a
declared rollout; follow the
[adopt runbook](https://github.com/beadhive/beadhive/blob/main/docs/runbooks/adopt-release-pointer.md).

---

## Phase 2 — install bh (pre-bh)

This plugin requires `bh >=0.36.0`; install the current release (the no-HQ behaviour described here
is that of 0.54.19 or later) before wiring MCP.

**Probe first:**

```sh
command -v bh
```

If `bh` is found and came from a native route or the flake, skip to Phase 2b. To upgrade a native
install, run the same route again for the new release. To upgrade a flake install, do **not**
re-run `nix profile add`: it exits 0 and keeps the old version. Find the entry name, then upgrade
that entry:

```sh
nix profile list
nix profile upgrade <name>
```

A long-running host upgrades through the release pointer instead. If `bh` came from
`uv tool install`, pipx or pip, follow the move-off notice above.

If missing, pick **one** route. Show the command and wait for approval.

### Default: the native bh (installer script, Homebrew or cargo binstall)

The attested installer script. Take `<version>` from `gh release list --repo beadhive/beadhive`;
it installs `~/.beadhive/bin/bh`:

```sh
gh release download v<version> --repo beadhive/beadhive -p beadhive-installer.sh
gh attestation verify beadhive-installer.sh --repo beadhive/beadhive --source-ref refs/tags/v<version>
sh beadhive-installer.sh
```

Or Homebrew:

```sh
brew install beadhive/tap/beadhive
```

Or cargo binstall (the same release archive; it does not check build attestations, so the
installer script is the verified path):

```sh
cargo binstall --git https://github.com/beadhive/beadhive beadhive --no-confirm
```

The installer script and cargo binstall ship only `bh`, and this plugin runs `bh-mcp`. After
either one, add the link that matches the route you used (Homebrew ships it).

After the installer script:

```sh
ln -sf bh ~/.beadhive/bin/bh-mcp
```

After cargo binstall:

```sh
ln -sf bh ~/.cargo/bin/bh-mcp
```

### Second: the Nix flake

It installs `bh`, `bh-mcp` and the pinned `bd`, `dolt`, `gh` and `git-workspace`. It needs nix
2.30 or newer; installing nix needs root, so that is the user's step.

```sh
nix profile add github:beadhive/beadhive/stable#stable   # bd 1.3.4
nix profile add github:beadhive/beadhive/latest#latest   # bd 1.4.2
```

### Verify

```sh
bh --version
```

The first run of a native `bh` downloads its payload, so it needs network and is slower. If `bh`
is not on `PATH` after the installer script, open a new shell or add its directory to your shell
profile:

```sh
export PATH="$HOME/.beadhive/bin:$PATH"
```

### bd and dolt: three choices

The native routes install `bh` only. Choose one source for `bd` and `dolt`; **Nix is not
required**.

1. **Homebrew**: `brew install beads`, which pulls in `dolt`. It pins nothing. On 2026-12-23 it
   installed `bd` 1.4.2 (the version the `latest` channel pins; checked on x86_64 Linux only) and
   Dolt 2.9.0, which is **not a supported version**: put a supported `dolt` earlier on `PATH`, or
   use the flake. If the store is not migrated (schema v66), pin before upgrading or use another
   source: `bd` 1.4.2 refuses it until an explicit one-way migration. `brew pin beads dolt` only
   holds what is installed.
2. **Your own `bd` and `dolt` on `PATH`**.
3. **The Nix flake**, which pins both: `stable` ships bd 1.3.4 and `latest` ships bd 1.4.2, each
   with Dolt 2.7.7.

`bd` must be a released 1.3.4 or newer and match the store (a 1.4.x `bd` cannot read an unmigrated
store, a 1.3.x `bd` cannot open a migrated one, and migration is one way). Dolt 2.7.7 is supported
and 2.3.5 is best effort; `bd` 1.4.x needs Dolt 2.6 or newer. Details:
[bd and dolt: three choices](https://github.com/beadhive/beadhive/blob/main/INSTALL.md#bd-and-dolt-three-choices).

---

## Phase 2b — wire the MCP server at user scope

The bh MCP server exposes planning, work, hive, and config tools to every Claude Code session
across all hives once it is registered at user scope.

**Probe first:**

```sh
claude mcp list | grep -q '^bh '
```

If the `bh` entry is found (exit 0), skip to Phase 3.

If missing, register it:

```sh
claude mcp add bh --scope user -- bh-mcp
```

The executable is `bh-mcp`, matching the generated MCP configuration. (`INSTALL.md` uses
`bh mcp install`, which registers `bh mcp serve`: the same server, so do not add both.) If `command -v bh-mcp`
finds nothing after an installer script or cargo binstall install, create the link from Phase 2.

Verify the entry appears:

```sh
claude mcp list
```

You should see `bh` in the output. The MCP server is now available to all future Claude Code
sessions without any per-hive configuration.

---

## Phase 3 — run bh setup check

**This is the handoff point.** From here, `bh setup check` owns all further dependency
validation — do not re-probe individual tools in this skill.

```sh
bh setup check
```

This command probes the post-bh dependencies (git-workspace, gh, bd, dolt, colima) and
caches the result in `~/.beadhive/setup-state.json`. It prints a status line for each tool and
exits 0 only when all are found.

**If any tool is missing:** `bh setup check` names the missing tools. Install them as
directed, then re-run `bh setup check` until it exits green. The exact install path for each
tool (brew formula, gh auth, dolt binary, colima) is covered in the bh docs — surface the
relevant section to the user if they are stuck. Do not replicate the probe logic here.

**Re-runs are safe:** re-running `bh setup check` refreshes the cache regardless of prior
state.

When `bh setup check` exits 0 (all green), move to Phase 4.

---

## Phase 4 — initialise bh config

**Probe first:**

```sh
bh setup show
```

If setup is reported complete and the user already has `~/.beadhive/config.yaml`, this phase may
already be done. Ask the user; if the config exists and looks correct, skip to Phase 5.

Otherwise, find the workspace root where all repos live: `$GIT_WORKSPACE` if it is set, otherwise
`~/.beadhive/ws`, or `~/workspace` if the user already keeps repos there.

Run config init to write the starter config files:

```sh
bh config init
```

This writes `~/.beadhive/config.yaml`, `~/.beadhive/docker-compose.yml`, and the OTel compose variant.
Files that already exist are skipped (`bh config init` is idempotent — existing files are
never overwritten unless `--force` is passed).

When the command completes, open `~/.beadhive/config.yaml` with the user and walk through the
key fields:

- `orgs:` block — add any GitHub orgs or providers the user works with
- `work.identity.name` — their crew identity for `bh work` sessions
- `claude.source` — `plugin` (default) keeps seat agents in the installed plugin; `copy`
  writes them into each hive for offline use

Tell the user to copy `~/.beadhive/.env.example` to `~/.beadhive/.env` and fill in any API tokens or
secrets it references.

---

## Phase 5 — git-workspace walkthrough

**Probe first:**

```sh
command -v git-workspace
```

If `git-workspace` is already configured and the user has repos cloned under `$GIT_WORKSPACE`,
confirm with the user whether they need the walkthrough, then skip ahead to hive onboarding
if they are already set up.

Otherwise, load the **`setup-git-workspace`** sub-skill to guide the user through:

- What `$GIT_WORKSPACE` and the `<group>/<org>/<repo>` layout mean
- How `workspace.toml` repo groups and provider tokens work
- Installing git-workspace if absent
- Three sub-branches:
  - Already configured with repos — safe `git workspace import` with backups before any
    `git workspace update`
  - Has cloned repos but no git-workspace config — guided import
  - Nothing yet — guided install → providers → first clone

Invoke the sub-skill by name:

```text
/bh:setup-git-workspace
```

or ask the user to load it:

> Load the `setup-git-workspace` skill to continue.

---

## Idempotency guarantee

Every step in this skill probes before acting. Running the skill a second time on a machine
where setup is already complete produces only "already present / skipping" confirmations —
nothing is modified. The one exception is `bh setup check`, which always re-probes and
refreshes the cache; that is intentional (the cache reflects the current state of the tools).

## What this skill does NOT own

- **Post-bh dependency installation** — `bh setup check` surfaces what is missing; follow
  its output rather than re-implementing the probe table here.
- **Hive onboarding** — once the user has a configured workspace and git-workspace is set up,
  hive onboarding is driven by `bh hive onboard <provider>/<org>/<repo>` and the hive-specific
  onboarding flow, not by this skill. After it, `bh work ready` inside that repo is the whole
  finish line: an empty list is success. For a GitHub repo you can push to, run `gh auth login`
  first; to keep the hive's beads on this machine only, add `--skip-check push-access-confirmed`.
- **An HQ** — never part of this walk.
- **Claude Code project settings** — per-hive `.claude/settings.json` is written by
  `bh hive init --claude`, not here.
