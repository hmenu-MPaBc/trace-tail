"""Minimal YAML reader for the top-level keys trace-tail needs."""

import sys


def parse(text):
    data = {}
    key = None
    for raw in text.splitlines():
        line = raw.split("#", 1)[0].rstrip()
        if not line.strip():
            continue
        stripped = line.lstrip()
        if stripped.startswith("- ") and key is not None:
            item = stripped[2:].strip().strip('"').strip("'")
            if not isinstance(data.get(key), list):
                data[key] = []
            data[key].append(item)
            continue
        if ":" not in line:
            continue
        name, _, value = line.partition(":")
        name = name.strip()
        value = value.strip().strip('"').strip("'")
        key = name
        if value:
            data[name] = value
        else:
            data[name] = []
    return data


def main(argv):
    if len(argv) != 3:
        print("usage: yaml_lite.py FILE KEY", file=sys.stderr)
        return 2
    path, key = argv[1], argv[2]
    try:
        with open(path, encoding="utf-8") as handle:
            data = parse(handle.read())
    except OSError as exc:
        print("yaml_lite: %s" % exc, file=sys.stderr)
        return 1
    value = data.get(key)
    if value is None:
        return 1
    if isinstance(value, list):
        for item in value:
            print(item)
    else:
        print(value)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
