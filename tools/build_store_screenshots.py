#!/usr/bin/env python3
"""Verify the approved real screenshot sets; never regenerate mock app UI."""
from pathlib import Path
import hashlib
root=Path(__file__).resolve().parents[1]
a=root/'store/bazaar/upload'
b=root/'store/myket/upload'
original=root/'docs/screenshots/originals'
names=sorted(p.name for p in a.glob('*.jpg'))
assert len(names)==13
assert names==sorted(p.name for p in b.glob('*.jpg'))==sorted(p.name for p in original.glob('*.jpg'))
for name in names:
    assert hashlib.sha256((a/name).read_bytes()).digest()==hashlib.sha256((b/name).read_bytes()).digest(), name
print('13 approved real screenshots verified for both stores.')
