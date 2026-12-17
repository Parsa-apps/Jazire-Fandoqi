"""Decode the audio library and optionally compare its bytes to a built APK."""
import argparse
from collections import Counter
import hashlib
from pathlib import Path
import subprocess
from zipfile import ZipFile


ROOT = Path(__file__).resolve().parents[1]
AUDIO = ROOT / "assets/audio"


def check(apk):
    files = sorted(path for path in AUDIO.rglob("*")
                   if path.suffix.lower() in {".mp3", ".wav", ".m4a", ".ogg"})
    if not files:
        raise SystemExit("Audio library is empty")
    tracks = {}
    counts = Counter()
    for path in files:
        subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-xerror",
                        "-i", str(path), "-map", "0:a:0", "-f", "null", "-"],
                       check=True)
        group = path.parent.name
        counts[group] += 1
        if group in {"stories", "quran", "poems"}:
            digest = hashlib.sha256(path.read_bytes()).digest()
            if digest in tracks:
                raise SystemExit(f"Duplicate recording {path} and {tracks[digest]}")
            tracks[digest] = path

    if apk:
        with ZipFile(apk) as archive:
            for path in files:
                key = "assets/flutter_assets/" + path.relative_to(ROOT).as_posix()
                if archive.read(key) != path.read_bytes():
                    raise SystemExit(f"Audio mismatch in APK for {key}")
        print(f"Matched {len(files)} audio files in {apk}")
    print(f"Decoded {len(files)} files", dict(counts))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apk", type=Path)
    check(parser.parse_args().apk)
