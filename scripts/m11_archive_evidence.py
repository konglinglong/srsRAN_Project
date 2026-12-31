#!/usr/bin/env python3
"""Archive M11 batch logs into /data/workspace/srs/results_zmq/m11_<tag>/ with sha256 manifest."""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import shutil
from pathlib import Path

ROOT = Path("/data/workspace/srs")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("tag", help="batch tag, e.g. p0 or p0_1")
    ap.add_argument("logs", nargs="*", help="log files or NAME=PATH pairs")
    ap.add_argument("--note", default="")
    args = ap.parse_args()
    dest = ROOT / "results_zmq" / f"m11_{args.tag}"
    dest.mkdir(parents=True, exist_ok=True)
    manifest = {"tag": args.tag, "created": dt.datetime.now(dt.timezone.utc).isoformat(),
                "note": args.note, "files": []}
    for item in args.logs:
        if "=" in item:
            name, src = item.split("=", 1)
            srcp = Path(src)
            destp = dest / name
        else:
            srcp = Path(item)
            destp = dest / srcp.name
        if not srcp.exists():
            raise SystemExit(f"missing evidence file: {srcp}")
        shutil.copy2(srcp, destp)
        data = destp.read_bytes()
        manifest["files"].append({
            "name": destp.name,
            "size": len(data),
            "sha256": hashlib.sha256(data).hexdigest(),
        })
        print(f"archived {destp} ({len(data)} bytes)")
    (dest / "archive_manifest.json").write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n")
    print(f"manifest: {dest / 'archive_manifest.json'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
