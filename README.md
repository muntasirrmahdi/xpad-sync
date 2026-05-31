# xpad-sync

Bidirectional sync tool for [xpad](https://launchpad.net/xpad) sticky notes between two Linux machines over SSH.

Syncs the `~/.config/xpad/` directory between laptop and desktop (or any two machines) using a simple SSH pipe. No intermediate server, no cloud dependency, no daemon. Run it when you want to sync, done.

## Features

- Bidirectional -- pull from remote or push to local
- Per-machine config via `~/.config/xpad/sync-config` (REMOTE_HOST, REMOTE_USER)
- Atomic extraction -- decompresses into a temp directory, then copies in place
- Automatic xpad restart on the receiving end to pick up new notes
- Lock file prevents concurrent syncs (advisory)
- Sync logging with timestamps to `~/.config/xpad/sync-log.txt`
- Interactive prompt when no direction flag is given

## Installation

```bash
# Clone the repo
git clone https://github.com/YOUR_USER/xpad-sync.git

# Install the script to PATH
cd xpad-sync
cp src/xpad-sync ~/.local/bin/xpad-sync
chmod +x ~/.local/bin/xpad-sync
```

Requires `~/.local/bin/` in PATH. Alternatively, symlink to any directory in your PATH.

### Dependencies

- Bash 4+
- OpenSSH client (ssh, ssh-keygen)
- tar
- xpad (installed on both machines)

SSH key-based authentication must be configured between the two machines.

## Usage

```bash
# Pull notes from remote to local
xpad-sync --pull

# Push notes from local to remote
xpad-sync --push

# Interactive prompt (no default direction)
xpad-sync
```

### Options

| Flag | Description |
|------|-------------|
| `-p`, `--pull` | Pull notes from remote to local |
| `-P`, `--push` | Push notes from local to remote |
| `-v`, `--verbose` | Show detailed progress |
| `-V`, `--version` | Print version |
| `-h`, `--help` | Show help |

## Configuration

Each machine can have its own config file at `~/.config/xpad/sync-config`. This file is sourced as a shell script and can set two variables:

```bash
# ~/.config/xpad/sync-config
REMOTE_HOST="desktop"       # SSH host or IP of the other machine
REMOTE_USER="username"      # SSH user (omit if using SSH host alias)
```

**Laptop default**: `REMOTE_HOST=desktop` (uses your SSH config alias)
**Desktop config**: `REMOTE_USER=moon`, `REMOTE_HOST=10.177.219.111`

If the config file does not exist, the defaults apply.

## How It Works

1. Archives `~/.config/xpad/` (excluding the `server` socket file) using tar + gzip
2. Pipes the archive over SSH to the target machine
3. Decompresses into a temporary directory for atomic extraction
4. Copies the files into the target `~/.config/xpad/`
5. Restarts xpad on the receiving end so it loads the new notes

## Project Structure

```
xpad-sync/
  src/xpad-sync     -- Main script
  tests/            -- Sandbox test suite
  docs/             -- Additional documentation
  README.md         -- This file
  LICENSE           -- MIT License
```

## License

MIT. See [LICENSE](LICENSE) for details.
