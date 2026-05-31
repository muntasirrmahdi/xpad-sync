# xpad-sync

[![GitHub license](https://img.shields.io/github/license/muntasirrmahdi/xpad-sync)](https://github.com/muntasirrmahdi/xpad-sync/blob/main/LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/muntasirrmahdi/xpad-sync?style=social)](https://github.com/muntasirrmahdi/xpad-sync/stargazers)
[![Bash](https://img.shields.io/badge/Language-Bash-4EAA25.svg)](https://www.gnu.org/software/bash/)

Bidirectional sync tool for [xpad](https://launchpad.net/xpad) sticky notes between two Linux machines over SSH.

Syncs `~/.config/xpad/` between laptop and desktop using nothing more than SSH, tar, and gzip. No intermediate server, no daemon, no cloud. Run it when you want to sync. That's it.

---

## The TL;DR

**Pros:**
- **No Dependencies Beyond SSH + tar**: Works with what every Linux machine already has. No Python, no Node, no Docker.
- **Atomic Extraction**: Decompresses into a temp directory, then copies into place. A corrupt tar pipe never clobbers your notes.
- **Bidirectional**: Pull or push. Not a one-way street.
- **Per-Machine Config**: One config file per machine. Defaults work on laptop, override on desktop.
- **Automatic Restart**: Kills and restarts xpad on the receiving end so new notes appear immediately.
- **Lock File**: Prevents two syncs from stepping on each other.

**Cons:**
- **SSH Required**: Both machines must be network-reachable and have SSH key auth configured.
- **X11 Dependency for Restart**: The auto-restart on the desktop side requires `DISPLAY=:0` and a running X server.
- **Manual Trigger**: No watch mode or filesystem monitoring. Run it when you need it.
- **Single-Direction Per Invocation**: Pull and push are separate operations. No auto-merge.

---

## Version History

| Version | Status | Notes |
|---------|--------|-------|
| 1.0     | Current | Initial release. Pull, push, lock file, per-machine config, auto-restart. |

**Current Version**: 1.0 (stable)

---

## Quick Start

### 1. Install

```bash
git clone https://github.com/muntasirrmahdi/xpad-sync.git
cp xpad-sync/src/xpad-sync ~/.local/bin/
chmod +x ~/.local/bin/xpad-sync
```

Verify:
```bash
xpad-sync --version
# xpad-sync v1.0.0
```

### 2. Configure SSH

Ensure key-based SSH access to the other machine works:

```bash
ssh desktop       # or whatever host your other machine is
```

### 3. Sync

```bash
xpad-sync --pull    # pull remote notes to local
xpad-sync --push    # push local notes to remote
```

Run with no flags for an interactive prompt:

```bash
xpad-sync

== Choose direction ==
  1) Pull from remote (remote -> local)
  2) Push to remote  (local -> remote)
  3) Cancel

  Select [1-3]:
```

---

## Usage

### Options

| Flag | Description |
|------|-------------|
| `-p`, `--pull` | Pull notes from remote to local |
| `-P`, `--push` | Push notes from local to remote |
| `-v`, `--verbose` | Show detailed progress |
| `-V`, `--version` | Print version |
| `-h`, `--help` | Show help |

### Examples

```bash
xpad-sync --pull          # pull notes from desktop
xpad-sync --push          # push notes to desktop
xpad-sync --pull -v       # pull with verbose logging
```

---

## Configuration

Each machine can have its own config file at `~/.config/xpad/sync-config`. This file is sourced as a shell script and can override two variables:

```bash
# ~/.config/xpad/sync-config
REMOTE_HOST="desktop"       # SSH host or IP of the other machine
REMOTE_USER="username"      # SSH user (omit if using SSH host alias)
```

**Laptop default**: `REMOTE_HOST=desktop` (relies on SSH config alias)
**Desktop config**: `REMOTE_USER=moon`, `REMOTE_HOST=10.177.219.111`

If the config file does not exist, the defaults apply. No setup needed on the primary machine.

---

## How It Works

1. Archives `~/.config/xpad/` (excluding the `server` socket file) using tar + gzip.
2. Pipes the archive over SSH to the target machine.
3. Decompresses into a temporary directory for atomicity.
4. Copies the files into the target `~/.config/xpad/`.
5. Restarts xpad on the receiving end so it picks up the new notes.

Sync activity is logged to `~/.config/xpad/sync-log.txt` with timestamps.

---

## Project Structure

```
xpad-sync/
  src/
    xpad-sync           Main script (222 lines, single file)
  tests/
    test-sync.sh        Sandbox test suite
  docs/
    usage.md            Extended usage guide
  .github/
    ISSUE_TEMPLATE/
      bug_report.md
      feature_request.md
  README.md
  CONTRIBUTING.md
  LICENSE
```

---

## Tech

| Component | Choice | Why |
|-----------|--------|-----|
| CLI | Bash | SSH + tar piping is the core -- Bash is the natural fit. No abstraction layer needed. |
| Transport | SSH + tar | Built into every Linux machine. No extra dependencies, no ports to open. |
| Locking | PID file (`/tmp/xpad-sync.lock`) | Advisory lock. Simple, well-understood, no external daemon. |
| Config | Sourced shell script | Zero parsing. The config file is literally `source`d. |

---

## Known Limitations

1. **SSH Key Dependency**: The sync fails if SSH keys are not configured. Password auth will prompt and break the pipe.
2. **No Active-Active Merge**: Simultaneous edits on both machines followed by a push will overwrite the remote. No diff or conflict resolution.
3. **Desktop Restart Relies on X11**: The remote restart uses `DISPLAY=:0 nohup xpad &`. This assumes desktop is the main display. Headless or Wayland-only setups need manual restart.
4. **No Watch Mode**: Filesystem monitoring is not implemented. Run the command manually or wrap it in your own cron/scheduler.

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Bug reports and feature requests are welcome via the issue templates.

---

## License

MIT. See [LICENSE](LICENSE).
