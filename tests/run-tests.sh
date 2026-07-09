#!/usr/bin/env bash
# Smoke tests for the trace-tail entry point.
set -euo pipefail

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TT="$ROOT/bin/trace-tail"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

PASS=0
FAIL=0

ok() {
    PASS=$((PASS + 1))
}

bad() {
    FAIL=$((FAIL + 1))
    printf 'not ok - %s\n' "$1" >&2
}

assert_contains() {
    local label=$1 needle=$2 haystack=$3
    if printf '%s\n' "$haystack" | grep -qF -- "$needle"; then
        ok
    else
        bad "$label"
    fi
}

assert_missing() {
    local label=$1 needle=$2 haystack=$3
    if printf '%s\n' "$haystack" | grep -qF -- "$needle"; then
        bad "$label"
    else
        ok
    fi
}

cat > "$WORK/traces.jsonl" <<'JSONL'
{"ts":"2024-05-01T10:00:00Z","level":"info","msg":"request started","service":"api","trace_id":"abc123"}
{"ts":"2024-05-01T10:00:01Z","level":"error","msg":"request failed","service":"api","trace_id":"abc123"}
{"ts":"2024-05-01T10:00:02Z","level":"warn","msg":"retry scheduled","service":"worker"}
plain text line
JSONL

basic=$("$TT" -f "$WORK/traces.jsonl" --color never)
assert_contains "info level rendered" "INFO" "$basic"
assert_contains "message rendered" "request started" "$basic"
assert_contains "non json line kept" "plain text line" "$basic"

fielded=$("$TT" -f "$WORK/traces.jsonl" --color never --fields service,trace_id)
assert_contains "field appended" "service=api" "$fielded"
assert_contains "trace id appended" "trace_id=abc123" "$fielded"

limited=$("$TT" -f "$WORK/traces.jsonl" --color never -n 2)
count=$(printf '%s\n' "$limited" | wc -l | tr -d ' ')
if [ "$count" -eq 2 ]; then ok; else bad "max lines honoured"; fi

configured=$("$TT" -f "$WORK/traces.jsonl" --color never -c "$ROOT/config/trace-tail.yml")
assert_contains "config fields applied" "service=api" "$configured"

if "$TT" -f "$WORK/absent.jsonl" >/dev/null 2>&1; then
    bad "missing file exits nonzero"
else
    ok
fi

if "$TT" --color rainbow -f "$WORK/traces.jsonl" >/dev/null 2>&1; then
    bad "bad color rejected"
else
    ok
fi

printf '%d passed, %d failed\n' "$PASS" "$FAIL"
[ "$FAIL" -eq 0 ]
