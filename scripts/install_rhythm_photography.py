#!/usr/bin/env python3
"""Install the six generated atmosphere images from the supplied archive.
No network or third-party dependency. Run from any directory.
"""
import argparse
import json
from pathlib import Path
from zipfile import ZipFile

STAGES = {"ember": "ember-portrait", "porcelain": "porcelain", "eucalyptus": "eucalyptus", "stillwater": "stillwater", "dusk": "dusk", "solstice": "ember-architecture"}
def install(archive, root):
    catalog = root / "ios/Rhythm/Config/Assets.xcassets"
    with ZipFile(archive) as z:
        for stage, source in STAGES.items():
            jpg = z.read(f"{source}/variant-01/mobile.jpg")
            if not jpg.startswith(b"\xff\xd8"):
                raise ValueError(f"Invalid JPEG: {stage}")
            dest = catalog / f"rhythm-{stage}.imageset"
            dest.mkdir(parents=True, exist_ok=True)
            (dest / "atmosphere.jpg").write_bytes(jpg)
            (dest / "Contents.json").write_text(json.dumps({
                "images": [{"filename":"atmosphere.jpg","idiom":"universal"}],
                "info":{"author":"xcode","version":1}
            }, indent=2) + "\n")
            print(dest)

if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("archive", type=Path)
    p.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    args = p.parse_args()
    install(args.archive, args.root)
