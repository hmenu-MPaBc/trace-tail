# trace-tail

Trace Tail reads newline-delimited JSON traces and renders one aligned line
per record: timestamp, level, message, and the fields you ask for. It is
built for terminal debugging on hosts where installing jq is not an option.

## Quick start

```sh
git clone https://github.com/hmenu-MPaBc/trace-tail
cd trace-tail
bin/trace-tail -f traces.jsonl --fields service,trace_id
```

Input:

```json
{"ts":"2024-05-01T10:00:00Z","level":"info","msg":"request started","service":"api","trace_id":"abc123"}
```

Output:

```text
2024-05-01T10:00:00Z     INFO   request started service=api trace_id=abc123
```

## How it works

`bin/trace-tail` parses flags and chooses the input source. `lib/config.sh`
merges the YAML config with command line overrides, and `lib/format.sh`
renders each record with a single awk pass that pulls the common keys.

Lines that are not JSON objects are printed with a `raw` prefix instead of
being dropped, so interleaved stack traces stay readable.

## Configuration

`config/trace-tail.yml` lists every supported key.

| Key | Meaning | Default |
| --- | --- | --- |
| `fields` | keys appended after the message | empty |
| `max_lines` | input lines processed before stopping | `200` |
| `color` | `auto`, `always`, or `never` | `auto` |

Flags win over the file. `--fields` accepts a comma separated list and is
applied in the order given.

## Output format

The layout is fixed width up to the message: timestamp, level, message, then
`key=value` pairs for the configured fields. `--color always` wraps the
level in an ANSI code; `auto` enables color only when stdout is a terminal.

## Project layout

```text
bin/trace-tail          entry point and flag parsing
lib/config.sh           config loading and precedence
lib/format.sh           awk based line renderer
lib/yaml_lite.py        top-level YAML subset reader
config/trace-tail.yml   example configuration
tests/run-tests.sh      smoke tests
```

## Development and tests

```sh
tests/run-tests.sh
shellcheck -S error bin/trace-tail lib/*.sh tests/run-tests.sh
```

## Limitations

- Only top-level string keys are read; nested objects are left untouched.
- Escape sequences inside string values are not decoded.
- `--follow` relies on `tail -f` and does not re-read rotated files.
- Configuration parsing needs `python3`; trace rendering does not.

## License

MIT. See `LICENSE`.
