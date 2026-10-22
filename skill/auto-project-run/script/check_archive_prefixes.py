#!/usr/bin/env python3
"""Compare the archive prefixes archive_item.py produces with the ones asset-set defines.

asset-set section 1 ("Archive-only prefixes") is the source. Exit 0: same set.
Exit 1: drift (the sets differ). Exit 3: asset-set text or archive_item.py could not be read or parsed.
"""
import importlib.util
import os
import re
import sys


def parse_asset_set(text):
    marker = text.find("Archive-only prefixes")
    if marker < 0:
        raise ValueError("no 'Archive-only prefixes' paragraph in asset-set text")
    block = text[marker:marker + 3000]
    prefixes = set(re.findall(r"`([a-z]+)-<slug>`", block))
    if not prefixes:
        raise ValueError("no `<prefix>-<slug>` bullets under 'Archive-only prefixes'")
    prefixes.add("done")
    version = re.search(r"^version:\s*(\S+)", text, re.M)
    return prefixes, (version.group(1) if version else "unknown")


def load_script_prefixes(path):
    spec = importlib.util.spec_from_file_location("archive_item", path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return set(module.ARCHIVE_PREFIXES)


def main(argv):
    here = os.path.dirname(os.path.abspath(__file__))
    asset_set = os.path.join(os.path.expanduser("~"), ".claude", "skills", "asset-set", "SKILL.md")
    script = os.path.join(here, "archive_item.py")
    args = list(argv)
    while args:
        flag = args.pop(0)
        if flag in ("--asset-set", "--script") and args:
            value = args.pop(0)
            if flag == "--asset-set":
                asset_set = value
            else:
                script = value
        else:
            sys.stderr.write("usage: check_archive_prefixes.py [--asset-set <SKILL.md>] [--script <archive_item.py>]\n")
            return 3
    try:
        with open(asset_set, encoding="utf-8") as fh:
            upstream, version = parse_asset_set(fh.read())
        local = load_script_prefixes(script)
    except Exception as exc:
        print("CANNOT PARSE: " + str(exc))
        return 3
    if upstream == local:
        print("OK: archive prefixes " + ",".join(sorted(upstream)) + " (asset-set version " + version + ")")
        return 0
    print("DRIFT: asset-set (version " + version + ") defines " + ",".join(sorted(upstream))
          + "; archive_item.py produces " + ",".join(sorted(local))
          + "; missing in script: " + (",".join(sorted(upstream - local)) or "-")
          + "; extra in script: " + (",".join(sorted(local - upstream)) or "-"))
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
