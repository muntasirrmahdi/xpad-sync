# xpad-sync Usage Guide

## Installation

### From source

```bash
git clone https://github.com/YOUR_USER/xpad-sync.git
cd xpad-sync
cp src/xpad-sync ~/.local/bin/
chmod +x ~/.local/bin/xpad-sync
```

Verify installation:

```bash
xpad-sync --version
# xpad-sync v1.0.0
```

## Two-machine setup

### Prerequisites

1. `xpad` installed on both machines
2. SSH key-based auth configured between them
3. `~/.local/bin/` in your PATH

### Step 1: Configure SSH (one-time)

On machine A (e.g. laptop), ensure you can SSH to machine B (e.g. desktop):

```bash
ssh desktop       # if using SSH config alias
ssh user@ip       # if using direct IP
```

### Step 2: Configure per-machine settings (optional)

Create `~/.config/xpad/sync-config` on any machine where the defaults differ:

```bash
# On desktop (pushes/pulls to/from laptop)
echo 'REMOTE_USER=moon' > ~/.config/xpad/sync-config
echo 'REMOTE_HOST=10.177.219.111' >> ~/.config/xpad/sync-config
```

On laptop, the default `REMOTE_HOST=desktop` is usually sufficient.

### Step 3: Sync

```bash
xpad-sync --pull    # pull remote notes to local machine
xpad-sync --push    # push local notes to remote machine
```

No flags? You get an interactive prompt:

```bash
xpad-sync

== Choose direction ==
  1) Pull from remote (remote -> local)
  2) Push to remote  (local -> remote)
  3) Cancel

  Select [1-3]:
```

## Troubleshooting

| Problem | Cause | Fix |
|---------|-------|-----|
| "Remote unreachable" | SSH cannot connect | Check SSH keys, hostname, network |
| "No notes found" | Remote has no xpad notes | Create a note on the remote first |
| xpad not restarted | xpad not running on target | Start xpad manually after sync |
| Lock file warning | Another sync in progress | Wait or remove `/tmp/xpad-sync.lock` |

Check the sync log for details:

```bash
cat ~/.config/xpad/sync-log.txt
```
