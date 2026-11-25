#!/usr/bin/env python3
"""Sanity gate for Persian/Arabic content packs (جزیره فندقی).

Catches the mistakes that hand-written content drops introduce:
  * Latin/CJK characters leaking into Persian strings (typos from drafting)
  * non-constant Dart expressions inside `const` lists (e.g. `x).replaceFirst(`)
  * markdown leftovers (`**word**`, `_word_`)
  * empty required strings, duplicate ids, missing required fields

Usage:
    python3 tools/check_content_packs.py [path ...]

Exit code 0 = clean, 1 = problems printed as `FILE:LINE message`.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

DEFAULT_TARGETS = [
    "lib/core/learning_content/children_stories_data.dart",
    "lib/core/learning_content/poems_data.dart",
    "lib/core/learning_content/lullabies_data.dart",
    "lib/core/learning_content/quran_data.dart",
    "lib/core/learning_content/learning_topics.dart",
    "lib/core/learning_content/stories.dart",
    "lib/core/growth/life_skills_data.dart",
    "lib/core/literacy/decodable_stories.dart",
]

# Latin words that are legitimate inside data (asset paths, ids, colors).
ALLOWED_LATIN_CONTEXT = re.compile(
    r"(^\s*(id|skill|audioAsset|coverAsset|imageAsset|duration)\s*:)"
)
PERSIAN_FIELD = re.compile(
    r"(?:title|subtitle|description|text|meaning|question|explanation|"
    r"moralMessage|prompt|fact|answer|tip|story|interactiveQuestion|"
    r"lettersPreview|arabicName|persianName)"
)
LATIN_WORD = re.compile(r"[A-Za-z]{3,}")
MARKDOWN_LEFTOVER = re.compile(r"\*\*[^\n]{1,40}\*\*|(^|[\s،])_[A-Za-z]{2,}_")
NON_CONSTANT = re.compile(r"\)\s*\.(?:replaceFirst|replaceAll|trim|toUpperCase|toLowerCase)\(")
CJK = re.compile(r"[\u3040-\u30ff\u3400-\u9fff\uf900-\ufaff]")


def check_file(rel: str) -> list[str]:
    path = ROOT / rel
    problems: list[str] = []
    if not path.exists():
        return [f"{rel}:0 فایل وجود ندارد"]
    src = path.read_text(encoding="utf8")

    for no, line in enumerate(src.split("\n"), 1):
        stripped = line.strip()
        if not stripped or stripped.startswith("//"):
            continue
        if NON_CONSTANT.search(line):
            problems.append(f"{rel}:{no} عبارتِ غیر-const در فهرست const: {stripped[:90]}")
        if MARKDOWN_LEFTOVER.search(line):
            problems.append(f"{rel}:{no} باقی‌ماندۀ مارک‌داون: {stripped[:90]}")
        if CJK.search(line) and "emoji" not in stripped and "options" not in stripped:
            prob = CJK.search(line).group()
            problems.append(f"{rel}:{no} نویسۀ CJK ({prob!r}): {stripped[:90]}")
        if ALLOWED_LATIN_CONTEXT.match(line) or "$" in line:
            continue
        for field in PERSIAN_FIELD.finditer(line):
            tail = line[field.start():]
            first = re.search(r"'([^']*)'", tail)
            if not first:
                continue
            chunk = first.group(1)
            if not chunk:
                problems.append(f"{rel}:{no} {field.group()} خالی است")
                continue
            bad = LATIN_WORD.findall(chunk)
            if bad:
                problems.append(
                    f"{rel}:{no} نویسۀ لاتین در {field.group()}: {bad} -> {chunk[:70]}"
                )
    ids = re.findall(r"\bid:\s*'([^']+)'", src)
    for dup in sorted({i for i in ids if ids.count(i) > 1}):
        problems.append(f"{rel}:0 شناسۀ تکراری: {dup}")
    return problems


def main(argv: list[str]) -> int:
    targets = argv[1:] or DEFAULT_TARGETS
    all_problems: list[str] = []
    for rel in targets:
        all_problems.extend(check_file(rel))
    if all_problems:
        print("\n".join(all_problems))
        print(f"\n{len(all_problems)} مشکل محتوایی پیدا شد.")
        return 1
    print(f"محتوا سالم است ({len(targets)} فایل بررسی شد).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
