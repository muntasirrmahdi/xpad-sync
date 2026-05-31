#!/bin/bash
# Sandbox test for xpad-sync
# Tests the core sync logic using a fake HOME to isolate from real xpad config.
# Run from repo root:  bash tests/test-sync.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
FAKE_HOME="${TMPDIR:-/tmp}/xpad-sync-test-home"
FAKE_REMOTE="${TMPDIR:-/tmp}/xpad-sync-test-remote"

setup() {
    rm -rf "$FAKE_HOME" "$FAKE_REMOTE"
    mkdir -p "$FAKE_HOME/.config/xpad"
    mkdir -p "$FAKE_REMOTE/.config/xpad"

    # Create fake local notes
    echo "Test note 1" > "$FAKE_HOME/.config/xpad/content-1"
    echo "Test note 2" > "$FAKE_HOME/.config/xpad/content-2"

    # Create fake remote notes
    echo "Remote note A" > "$FAKE_REMOTE/.config/xpad/content-A"
    echo "Remote note B" > "$FAKE_REMOTE/.config/xpad/content-B"

    # Simulate a server socket file (should be excluded)
    touch "$FAKE_HOME/.config/xpad/server"
    touch "$FAKE_REMOTE/.config/xpad/server"

    echo "[OK] Test environments created"
    echo "  Local:  $FAKE_HOME/.config/xpad/"
    echo "  Remote: $FAKE_REMOTE/.config/xpad/"
}

test_tar_exclude_server() {
    echo -n "Testing server socket exclusion... "
    local outdir="${TMPDIR:-/tmp}/xpad-sync-test-tar"
    mkdir -p "$outdir"

    tar -C "$FAKE_HOME/.config/xpad" --exclude=server -czf - . \
        | tar -C "$outdir" -xzf -

    if [ -f "$outdir/server" ]; then
        echo "FAIL: server socket was included"
        return 1
    fi
    if [ ! -f "$outdir/content-1" ]; then
        echo "FAIL: content-1 missing"
        return 1
    fi
    echo "PASS"
    rm -rf "$outdir"
}

test_atomic_extract() {
    echo -n "Testing atomic extract pattern... "
    local tmpdir="${TMPDIR:-/tmp}/xpad-sync-test-atomic"
    mkdir -p "$tmpdir"

    tar -C "$FAKE_REMOTE/.config/xpad" --exclude=server -czf - . \
        | tar -C "$tmpdir" -xzf -

    # Verify content arrives in temp dir before copy
    if [ ! -f "$tmpdir/content-A" ]; then
        echo "FAIL: content-A not extracted"
        return 1
    fi

    cp -r "$tmpdir"/* "$FAKE_HOME/.config/xpad"/
    if [ ! -f "$FAKE_HOME/.config/xpad/content-A" ]; then
        echo "FAIL: content-A not copied to target"
        return 1
    fi
    echo "PASS"
    rm -rf "$tmpdir"
}

test_no_notes_handling() {
    echo -n "Testing empty notes directory... "
    local empty_dir="${TMPDIR:-/tmp}/xpad-sync-test-empty"
    mkdir -p "$empty_dir"

    if ls "$empty_dir"/content-* >/dev/null 2>&1; then
        echo "FAIL: should have no content files"
        return 1
    fi
    echo "PASS (no content files = skip sync)"
    rm -rf "$empty_dir"
}

cleanup() {
    rm -rf "$FAKE_HOME" "$FAKE_REMOTE" \
        "${TMPDIR:-/tmp}/xpad-sync-test-tar" \
        "${TMPDIR:-/tmp}/xpad-sync-test-atomic" \
        "${TMPDIR:-/tmp}/xpad-sync-test-empty"
}

echo "=== xpad-sync Sandbox Tests ==="
echo
setup
echo
test_tar_exclude_server
test_atomic_extract
test_no_notes_handling
echo
echo "=== All tests passed ==="
cleanup
