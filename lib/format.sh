#!/usr/bin/env bash
# Line rendering helpers for trace-tail.

format_line() {
    local line=$1
    local fields=$2
    local color=$3
    printf '%s\n' "$line" | awk -v fields="$fields" -v color="$color" '
    function grab(src, key,   q, pat, out) {
        q = sprintf("%c", 34)
        pat = q key q "[[:space:]]*:[[:space:]]*" q "[^" q "]*" q
        if (!match(src, pat)) return ""
        out = substr(src, RSTART, RLENGTH)
        sub("^" q "[^" q "]*" q "[[:space:]]*:[[:space:]]*" q, "", out)
        sub(q "$", "", out)
        return out
    }
    function paint(level, text,   esc, code) {
        if (color != "always") return text
        esc = sprintf("%c", 27)
        code = ""
        if (level == "error" || level == "fatal" || level == "panic") code = "31"
        else if (level == "warn" || level == "warning") code = "33"
        else if (level == "debug" || level == "trace") code = "36"
        else if (level == "info") code = "32"
        if (code == "") return text
        return esc "[" code "m" text esc "[0m"
    }
    {
        ts = grab($0, "ts"); if (ts == "") ts = grab($0, "time"); if (ts == "") ts = grab($0, "timestamp")
        lvl = grab($0, "level"); if (lvl == "") lvl = grab($0, "severity")
        msg = grab($0, "msg"); if (msg == "") msg = grab($0, "message")

        if (ts == "" && lvl == "" && msg == "") {
            print "raw  " $0
            next
        }

        if (ts == "") ts = "-"
        if (lvl == "") lvl = "-"

        extra = ""
        n = split(fields, wanted, ",")
        for (i = 1; i <= n; i++) {
            key = wanted[i]
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", key)
            if (key == "") continue
            if (key == "ts" || key == "time" || key == "timestamp") continue
            if (key == "level" || key == "severity") continue
            if (key == "msg" || key == "message") continue
            val = grab($0, key)
            if (val != "") extra = extra " " key "=" val
        }
        printf "%-24s %-6s %s%s\n", ts, paint(lvl, toupper(lvl)), msg, extra
    }'
}
