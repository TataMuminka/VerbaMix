#!/usr/bin/env python3
"""Validate the bundled word lists.

Run from the repository root:

    python3 tools/check_wordlists.py

Exits non-zero on duplicate, malformed, unsorted, overlapping, or
quality-blocked entries. The blocklists in ``tools/data`` are only used by the
validator and generation tools; they are not bundled into the app.
"""

from __future__ import annotations

import json
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WORDLISTS = ROOT / "assets" / "wordlists"
WORD_RE = re.compile(r"^[a-z\u00C0-\u024F\u0E00-\u0E7F]+$")
NAMES_PLACES = {
    word.strip()
    for word in (ROOT / "tools" / "data" / "names-places.txt")
    .read_text(encoding="utf-8")
    .splitlines()
    if word.strip()
}
PERMANENT_BLOCKLIST = json.loads(
    (ROOT / "tools" / "data" / "profanity.json").read_text(encoding="utf-8")
)
CLEANUP = json.loads(
    (ROOT / "tools" / "data" / "wordlist-cleanup.json").read_text(
        encoding="utf-8"
    )
)


def load(name: str) -> list[str]:
    path = WORDLISTS / name
    if not path.exists():
        raise SystemExit(f"missing file: {path}")
    return [
        line.strip()
        for line in path.read_text(encoding="utf-8").splitlines()
        if line.strip()
    ]


def check(name: str, words: list[str], min_len: int, max_len: int) -> list[str]:
    problems: list[str] = []
    if len(words) != len(set(words)):
        duplicates = sorted({word for word in words if words.count(word) > 1})
        problems.append(f"{name}: duplicates: {duplicates[:20]}")
    if words != sorted(words):
        problems.append(f"{name}: entries are not sorted")
    for word in words:
        if not WORD_RE.fullmatch(word):
            problems.append(f"{name}: invalid characters: {word!r}")
        if not min_len <= len(word) <= max_len:
            problems.append(f"{name}: length out of range: {word!r}")
        if word != word.lower():
            problems.append(f"{name}: not lowercase: {word!r}")
    return problems


def main() -> int:
    index = json.loads((WORDLISTS / "index.json").read_text(encoding="utf-8"))
    problems: list[str] = []
    index_codes = {entry["code"] for entry in index}

    for code in sorted(index_codes):
        if code not in CLEANUP:
            problems.append(f"{code}: missing cleanup metadata")
        if code not in PERMANENT_BLOCKLIST:
            problems.append(f"{code}: missing blocklist metadata")

    for entry in index:
        code = entry["code"]
        base = load(Path(entry["asset"]).name)
        min_len = 2 if code == "th" else 3
        max_len = 20 if code == "th" else 16

        if "profanity_asset" in entry or "profanity_count" in entry:
            problems.append(f"{code}: optional profanity metadata must be absent")

        declared = entry.get("word_count")
        if declared is not None and declared != len(base):
            problems.append(
                f"{code}: declared word_count {declared} != actual {len(base)}"
            )
        if len(base) < 7000:
            problems.append(f"{code}: base list is too short: {len(base)}")

        cleanup = CLEANUP.get(code, {})
        removed = set(cleanup.get("remove", []))
        remove_hits = sorted(set(base) & removed)
        if remove_hits:
            problems.append(f"{code}: cleanup words present: {remove_hits[:20]}")

        replacements = cleanup.get("replace", {})
        replacement_hits = sorted(set(base) & set(replacements))
        if replacement_hits:
            problems.append(
                f"{code}: replaced spellings present: {replacement_hits[:20]}"
            )
        missing_replacements = sorted(
            new
            for new in replacements.values()
            if " " not in new and new not in base
        )
        if missing_replacements:
            problems.append(
                f"{code}: replacement words missing: {missing_replacements[:20]}"
            )

        if code in {"de", "fr", "nl", "pt"}:
            name_hits = sorted(set(base) & NAMES_PLACES)
            if name_hits:
                problems.append(f"{code}: names/places present: {name_hits[:20]}")

        bad = PERMANENT_BLOCKLIST.get(code, {})
        bad_words = set(bad.get("words", []))
        bad_stems = bad.get("stems", [])
        blocked_hits = sorted(
            word
            for word in base
            if word in bad_words or any(word.startswith(stem) for stem in bad_stems)
        )
        if blocked_hits:
            problems.append(
                f"{code}: blocked words present: {blocked_hits[:20]}"
            )

        problems.extend(check(f"{code}.base", base, min_len, max_len))
        print(
            f"{code}: {len(base)} base words; "
            f"entropy/word = {math.log2(len(base)):.2f} bits"
        )

    if problems:
        print("\nProblems:")
        for problem in problems:
            print(" -", problem)
        return 1

    print("\nAll word lists are valid.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
