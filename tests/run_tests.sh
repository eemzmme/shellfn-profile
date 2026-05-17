#!/usr/bin/env bash
# Exercises the directory and size helpers in a throwaway tree.
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=/dev/null
. "$ROOT/lib/config.sh"
# shellcheck source=/dev/null
. "$ROOT/lib/functions.sh"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

failures=0

check_equal() {
    local name="$1" want="$2" got="$3"
    if [ "$want" = "$got" ]; then
        printf 'ok   %s\n' "$name"
    else
        printf 'fail %s: want %s, got %s\n' "$name" "$want" "$got"
        failures=$((failures + 1))
    fi
}

check_status() {
    local name="$1" want="$2"
    shift 2
    "$@" >/dev/null 2>&1
    local got="$?"
    check_equal "$name" "$want" "$got"
}

base="$(cd "$WORK" && pwd -P)"
got="$(cd "$WORK" && mkd hooks/incoming >/dev/null && pwd -P)"
check_equal "mkd creates and enters" "$base/hooks/incoming" "$got"

: > "$WORK/plain.txt"
check_status "mkd rejects existing file" 1 mkd "$WORK/plain.txt"
check_status "mkd without arguments" 2 mkd
check_status "cdd falls back to home" 0 cdd missing-dir

printf 'abcde' > "$WORK/five.txt"
check_equal "fsize counts bytes" "5" "$(fsize "$WORK/five.txt")"
check_equal "fsize_h keeps small sizes" "5.0B" "$(fsize_h "$WORK/five.txt")"
check_status "fsize rejects directory" 1 fsize "$WORK"
check_status "check_limit accepts small file" 0 check_limit "$WORK/five.txt" 10
check_status "check_limit rejects big file" 1 check_limit "$WORK/five.txt" 3
check_status "check_limit rejects bad limit" 2 check_limit "$WORK/five.txt" many

if shellfn_python >/dev/null 2>&1; then
    printf '{"id": 7, "event": "push"}' > "$WORK/payload.json"
    check_equal "payload_size compacts json" "23" "$(payload_size "$WORK/payload.json")"
    check_status "payload_guard accepts payload" 0 payload_guard "$WORK/payload.json"
else
    printf 'skip payload checks: no python interpreter\n'
fi

if [ "$failures" -ne 0 ]; then
    printf '%s check(s) failed\n' "$failures"
    exit 1
fi
printf 'all checks passed\n'
