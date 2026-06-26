#!/usr/bin/env bash
# Configuration loading for trace-tail.

TRACE_TAIL_FIELDS=""
TRACE_TAIL_MAX="200"
TRACE_TAIL_COLOR="auto"

yaml_value() {
    local file=$1
    local key=$2
    local helper
    helper=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/yaml_lite.py
    python3 "$helper" "$file" "$key" 2>/dev/null || true
}

load_config() {
    local file=$1
    local value

    value=$(yaml_value "$file" fields)
    if [ -n "$value" ]; then
        TRACE_TAIL_FIELDS=$(printf '%s\n' "$value" | tr '\n' ',' | sed 's/,$//')
    fi

    value=$(yaml_value "$file" max_lines)
    if [ -n "$value" ]; then
        TRACE_TAIL_MAX=$value
    fi

    value=$(yaml_value "$file" color)
    if [ -n "$value" ]; then
        TRACE_TAIL_COLOR=$value
    fi

    return 0
}
