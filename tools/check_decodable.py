#!/usr/bin/env python3
"""Validates the grade-1 decodable readers against the "only taught letters" rule.

Port of the Dart assertions in `test/core/decodable_stories_test.dart` plus one
extra check the Dart test cannot see: every letter of a story must already be
taught *by its own requiredKey lesson*, otherwise a child meets a sign they
have never learned.

Usage: python3 tools/check_decodable.py
"""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "lib/core/literacy/decodable_stories.dart"

IGNORE = set(" \u200c\u200d\u0640.,!؟?،؛:«»\"()[]0-9۰-۹-…")
IGNORE |= {chr(c) for c in range(0x064B, 0x0653)}
NORMALIZE = {
    "ي": "ی", "ى": "ی", "ك": "ک", "ة": "ه", "ۀ": "ه",
    "ؤ": "و", "ئ": "ی", "أ": "ا", "إ": "ا", "ء": "",
}
PERSIAN = set("آابپتثجچحخدذرزژسشصضطظعغفقکگلمنوهی")


def letters_in(raw: str) -> set[str]:
    out: set[str] = set()
    for ch in raw:
        if ch in IGNORE:
            continue
        mapped = NORMALIZE.get(ch, ch)
        if mapped and mapped in PERSIAN:
            out.add(mapped)
    return out


def main() -> int:
    src = SRC.read_text(encoding="utf8")

    letter_sets: dict[str, set[str]] = {}
    for match in re.finditer(r"const (_\w+) = \{(.*?)\};", src, re.S):
        letter_sets[match.group(1)] = set(re.findall(r"'([^']+)'", match.group(2)))

    # Cumulative taught letters, in book order of the g1 lessons.
    taught: set[str] = set()
    by_key: dict[str, set[str]] = {}
    for match in re.finditer(r"'(g1-\d-\d)': \{([^}]*)\}", src):
        key = match.group(1)
        if key in by_key:
            continue
        taught |= set(re.findall(r"'([^']+)'", match.group(2)))
        by_key[key] = set(taught)
        # آ and ا count as one sign family for reading purposes.
        if "آ" in taught:
            by_key[key] |= {"ا"}

    problems: list[str] = []
    blocks = re.findall(r"DecodableStory\(\n(.*?)\n  \),", src, re.S)
    for block in blocks:
        sid = re.search(r"id: '([^']+)'", block).group(1)
        title = re.search(r"title: '([^']+)'", block).group(1)
        pages = re.findall(r"'([^']*)'", re.search(r"pages: \[(.*?)\]", block, re.S).group(1))
        key = re.search(r"requiredKey: '([^']+)'", block).group(1)
        allowed = letter_sets.get(re.search(r"allowedLetters: (\w+)", block).group(1), set())

        blob = " ".join([title, *pages])
        used = letters_in(blob)

        if not sid.startswith("decodable-"):
            problems.append(f"{sid}: id باید با decodable- شروع شود")
        if not 2 <= len(pages) <= 4:
            problems.append(f"{sid}: تعداد صفحه {len(pages)} (باید ۲ تا ۴)")
        if len(blob.split()) >= 12:
            problems.append(f"{sid}: متن بلند است ({len(blob.split())} واژه)")
        if max((len(p.split()) for p in pages), default=0) > 5:
            problems.append(f"{sid}: یک صفحه بیشتر از ۵ واژه دارد")
        if used - allowed:
            problems.append(f"{sid}: نشانهٔ خارج از مجاز: {sorted(used - allowed)}")
        if key not in by_key:
            problems.append(f"{sid}: کلید درس ناشناخته {key}")
        elif used - by_key[key]:
            problems.append(
                f"{sid}: نشانه‌ای که تا درس {key} خوانده نشده: {sorted(used - by_key[key])}"
            )

    print(f"decodable readers: {len(blocks)}")
    if problems:
        print("\n".join(f"  ✗ {p}" for p in problems))
        return 1
    print("  ✓ همه‌جا فقط نشانه‌های تدریس‌شده، جمله‌های کوتاه و صفحة سالم")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
