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
LATIN_WORD = re.compile(r"[A-Za-z]{3,}")
MARKDOWN_LEFTOVER = re.compile(r"\*\*[^\n]{1,40}\*\*|(^|[\s،])_[A-Za-z]{2,}_")
NON_CONSTANT = re.compile(r"\)\s*\.(?:replaceFirst|replaceAll|trim|toUpperCase)\(")
PERSIAN_VALUE_FIELDS = re.compile(
    r"(?:title|subtitle|description|text|meaning|question|explanation|"
    r"moralMessage|prompt|fact|answer|tip|story|interactiveQuestion|"
    r"lettersPreview|createdWords|arabicName|persianName)"
)

CJK = re.compile(r"[\u3000-\u30ff\u3400-\u9fff\uf900-\ufaff\uff00-\uffef]")


def line_of(src: str, index: int) -> int:
    return src.count("\n", 0, index) + 1


def check_file(rel: str) -> list[str]:
    path = ROOT / rel
    problems: list[str] = []
    if not path.exists():
        return [f"{rel}:0 file missing"]
    src = path.read_text(encoding="utf8")

    for raw_no, line in enumerate(src.split("\n"), 1):
        stripped = line.strip()
        if not stripped or stripped.startswith("//"):
            continue
        if NON_CONSTANT.search(line):
            problems.append(f"{rel}:{raw_no} non-const call inside data list: {stripped[:90]}")
        if MARKDOWN_LEFTOVER.search(line):
            problems.append(f"{rel}:{raw_no} markdown leftover: {stripped[:90]}")
        if (CJK.search(line) and "emoji" not in stripped
                and "options" not in stripped and not stripped.startswith("import")):
            problem_char = CJK.search(line).group()
            problems.append(
                f"{rel}:{raw_no} CJK character {problem_char!r}: {stripped[:90]}"
            )
        if ALLOWED_LATIN_CONTEXT.match(line) or "$" in line:
            continue
        for field in PERSIAN_VALUE_FIELDS.finditer(line):
            tail = line[field.start():]
            first = re.search(r"'([^']*)'", tail)
            for chunk in ([first.group(1)] if first else []):
                if not chunk:
                    continue
                bad = LATIN_WORD.findall(chunk)
                if bad:
                    problems.append(
                        f"{rel}:{raw_no} latin leak in {field.group()}: {bad} -> {chunk[:70]}"
                    )
                if "«" in chunk and '"' in chunk:
                    problems.append(f"{rel}:{raw_no} mixed quote styles: {chunk[:70]}")
        if re.search(r"(?:meaning|text|title)\s*:\s*''", line):
            problems.append(f"{rel}:{raw_no} empty required string: {stripped[:80]}")

    ids = re.findall(r"\bid:\s*'([^']+)'", src)
    seen: set[str] = set()
    for i in ids:
        if i in seen:
            problems.append(f"{rel}:0 duplicate id: {i}")
        seen.add(i)
    return problems


def main(argv: list[str]) -> int:
    targets = argv[1:] or DEFAULT_TARGETS
    all_problems: list[str] = []
    for rel in targets:
        all_problems.extend(check_file(rel))
    if all_problems:
        print("\n".join(all_problems))
        print(f"\n{len(all_problems)} content problem(s) found.")
        return 1
    print(f"content packs clean ({len(targets)} files checked).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
