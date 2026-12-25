#!/usr/bin/env python3
"""Offline Godot 4.8 documentation & class reference search CLI.

Usage:
  python3 tools/docs_search.py --build-index
  python3 tools/docs_search.py class CharacterBody2D
  python3 tools/docs_search.py class Node --section methods
  python3 tools/docs_search.py search "NavigationAgent3D" --limit 15
  python3 tools/docs_search.py tutorials --filter shaders
  python3 tools/docs_search.py --self-test
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parent.parent
DOCS_ROOT = REPO_ROOT / "docs" / "godot-4.8"
CLASSES_DIR = DOCS_ROOT / "classes"
INDEX_PATH = REPO_ROOT / "docs" / "CLASSREF_INDEX.json"

RST_LINK_RE = re.compile(r":ref:`([^`<]+?)(?:\s*<[^>]+>)?`")
RST_CODE_RE = re.compile(r"``([^`]+)``")
RST_ROLE_RE = re.compile(r":[a-zA-Z0-9_-]+:`([^`]+)`")


def clean_rst(text: str) -> str:
    text = RST_LINK_RE.sub(r"\1", text)
    text = RST_CODE_RE.sub(r"`\1`", text)
    text = RST_ROLE_RE.sub(r"\1", text)
    return re.sub(r"\s+", " ", text).strip()


def parse_class_rst(path: Path) -> dict[str, Any]:
    raw = path.read_text(encoding="utf-8", errors="replace")
    lines = raw.splitlines()

    class_name = path.stem.removeprefix("class_")
    inherits = ""
    brief = ""

    # Title line is usually right after .. _class_X: and before ====
    for i, line in enumerate(lines[:30]):
        if i + 1 < len(lines) and set(lines[i + 1].strip()) == {"="} and len(lines[i + 1].strip()) >= 3:
            candidate = line.strip()
            if candidate and not candidate.startswith(".."):
                class_name = candidate
                break

    for i, line in enumerate(lines[:60]):
        if line.startswith("**Inherits:**"):
            inherits = clean_rst(line.removeprefix("**Inherits:**"))
            # Brief description is usually the next non-empty paragraph that isn't Inherited By or metadata
            for j in range(i + 1, min(i + 25, len(lines))):
                s = lines[j].strip()
                if not s or s.startswith("**Inherited By:**") or s.startswith(".. ") or s.startswith("Experimental"):
                    continue
                if s.startswith("Description"):
                    break
                brief = clean_rst(s)
                break
            break

    if not brief:
        # Fallback for global scope / built-in types without Inherits
        for i, line in enumerate(lines[:40]):
            if i + 1 < len(lines) and set(lines[i + 1].strip()) == {"="} and len(lines[i + 1].strip()) >= 3:
                for j in range(i + 2, min(i + 20, len(lines))):
                    s = lines[j].strip()
                    if not s or s.startswith(".. ") or s.startswith("**Inherited By:**"):
                        continue
                    if s.startswith("Description"):
                        break
                    brief = clean_rst(s)
                    break
                break

    sections = re.findall(r"^([A-Za-z][A-Za-z0-9 /_-]+)\n-+$", raw, flags=re.MULTILINE)
    rel_path = path.relative_to(REPO_ROOT).as_posix()

    return {
        "name": class_name,
        "slug": path.stem,
        "inherits": inherits,
        "brief": brief[:240],
        "sections": sections,
        "path": rel_path,
    }


def build_index() -> dict[str, Any]:
    if not CLASSES_DIR.is_dir():
        raise FileNotFoundError(f"Classes directory not found: {CLASSES_DIR}")

    classes: dict[str, dict[str, Any]] = {}
    for rst in sorted(CLASSES_DIR.glob("class_*.rst")):
        info = parse_class_rst(rst)
        classes[info["name"]] = info

    tutorial_files = sorted(
        p.relative_to(REPO_ROOT).as_posix()
        for p in (DOCS_ROOT / "tutorials").rglob("*.rst")
    ) if (DOCS_ROOT / "tutorials").is_dir() else []

    getting_started_files = sorted(
        p.relative_to(REPO_ROOT).as_posix()
        for p in (DOCS_ROOT / "getting_started").rglob("*.rst")
    ) if (DOCS_ROOT / "getting_started").is_dir() else []

    payload = {
        "godot_version": "4.8-stable",
        "source_repo": "godotengine/godot-docs",
        "source_branch": "4.8",
        "class_count": len(classes),
        "tutorial_count": len(tutorial_files),
        "getting_started_count": len(getting_started_files),
        "classes": classes,
    }
    INDEX_PATH.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return payload


def load_index() -> dict[str, Any]:
    if not INDEX_PATH.is_file():
        return build_index()
    return json.loads(INDEX_PATH.read_text(encoding="utf-8"))


def extract_section(raw: str, section_name: str) -> str | None:
    pattern = re.compile(
        rf"^({re.escape(section_name)})\n-+\n(.*?)(?=^[A-Za-z][A-Za-z0-9 /_-]+\n-+\n|\Z)",
        flags=re.MULTILINE | re.DOTALL | re.IGNORECASE,
    )
    m = pattern.search(raw)
    if not m:
        return None
    return f"{m.group(1)}\n{'-' * len(m.group(1))}\n{m.group(2).strip()}"


def cmd_class(name: str, section: str | None, max_lines: int) -> int:
    idx = load_index()
    classes: dict[str, dict[str, Any]] = idx["classes"]

    # Exact or case-insensitive match
    target = classes.get(name)
    if target is None:
        lower = name.lower()
        for k, v in classes.items():
            if k.lower() == lower or v["slug"].lower() == lower or v["slug"].lower() == f"class_{lower}":
                target = v
                break

    if target is None:
        matches = [k for k in classes if name.lower() in k.lower()][:15]
        print(f"Class '{name}' not found.", file=sys.stderr)
        if matches:
            print("Did you mean: " + ", ".join(matches), file=sys.stderr)
        return 1

    rst_path = REPO_ROOT / target["path"]
    raw = rst_path.read_text(encoding="utf-8", errors="replace")

    print(f"# {target['name']} ({target['path']})")
    if target["inherits"]:
        print(f"Inherits: {target['inherits']}")
    if target["brief"]:
        print(f"Brief: {target['brief']}")
    print(f"Sections: {', '.join(target['sections'])}")
    print()

    if section:
        sec_map = {
            "desc": "Description",
            "description": "Description",
            "props": "Properties",
            "properties": "Properties",
            "methods": "Methods",
            "signals": "Signals",
            "enums": "Enumerations",
            "enumerations": "Enumerations",
            "constants": "Constants",
            "tutorials": "Tutorials",
            "prop_desc": "Property Descriptions",
            "method_desc": "Method Descriptions",
        }
        sec_title = sec_map.get(section.lower(), section)
        body = extract_section(raw, sec_title)
        if body is None:
            print(f"Section '{sec_title}' not found in {target['name']}.", file=sys.stderr)
            return 1
        out_lines = body.splitlines()[:max_lines]
        print("\n".join(out_lines))
        if len(body.splitlines()) > max_lines:
            print(f"\n... (truncated at {max_lines} lines; pass --max-lines to show more)")
    else:
        for sec in ("Description", "Properties", "Methods", "Signals"):
            body = extract_section(raw, sec)
            if body:
                lines = body.splitlines()[:40]
                print("\n".join(lines))
                print()
    return 0


def cmd_search(query: str, scope: str, limit: int) -> int:
    if scope == "classes":
        search_root = CLASSES_DIR
    elif scope == "tutorials":
        search_root = DOCS_ROOT / "tutorials"
    else:
        search_root = DOCS_ROOT

    q_lower = query.lower()
    results: list[tuple[int, str, int, str]] = []

    for rst in sorted(search_root.rglob("*.rst")):
        text = rst.read_text(encoding="utf-8", errors="replace")
        low = text.lower()
        count = low.count(q_lower)
        if count == 0:
            continue
        rel = rst.relative_to(REPO_ROOT).as_posix()
        # Boost filename/title matches
        score = count + (25 if q_lower in rst.stem.lower() else 0)
        # Find first matching line
        snippet = ""
        line_no = 1
        for i, line in enumerate(text.splitlines(), start=1):
            if q_lower in line.lower():
                line_no = i
                snippet = clean_rst(line)[:140]
                break
        results.append((score, rel, line_no, snippet))

    results.sort(key=lambda x: (-x[0], x[1]))
    if not results:
        print(f"No matches for '{query}' in {scope}.")
        return 1

    print(f"Found {len(results)} files matching '{query}' (showing top {min(limit, len(results))}):")
    for score, rel, line_no, snippet in results[:limit]:
        print(f"  [{score:3d}] {rel}:{line_no}  {snippet}")
    return 0


def cmd_tutorials(flt: str | None) -> int:
    tut_root = DOCS_ROOT / "tutorials"
    files = sorted(p.relative_to(tut_root).as_posix() for p in tut_root.rglob("*.rst"))
    if flt:
        f_low = flt.lower()
        files = [f for f in files if f_low in f.lower()]
    for f in files:
        print(f"docs/godot-4.8/tutorials/{f}")
    print(f"\nTotal: {len(files)} tutorial docs")
    return 0


def self_test() -> int:
    idx = load_index()
    assert idx["godot_version"] == "4.8-stable", "Unexpected Godot version in index"
    assert idx["class_count"] >= 900, f"Too few classes indexed: {idx['class_count']}"
    for required in ("Node", "Node2D", "Node3D", "CharacterBody2D", "CharacterBody3D", "Control", "@GDScript"):
        assert required in idx["classes"], f"Missing required class: {required}"
        p = REPO_ROOT / idx["classes"][required]["path"]
        assert p.is_file(), f"Indexed file missing: {p}"
    print(
        f"OK: Godot {idx['godot_version']} docs verified "
        f"({idx['class_count']} classes, {idx['tutorial_count']} tutorials, "
        f"{idx['getting_started_count']} getting_started guides)."
    )
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Search offline Godot 4.8 documentation.")
    parser.add_argument("--build-index", action="store_true", help="Rebuild docs/CLASSREF_INDEX.json")
    parser.add_argument("--self-test", action="store_true", help="Verify docs & index integrity")

    sub = parser.add_subparsers(dest="cmd")

    p_cls = sub.add_parser("class", help="Inspect a Godot class reference")
    p_cls.add_argument("name", help="Class name (e.g. CharacterBody2D, Node3D, @GDScript)")
    p_cls.add_argument("--section", "-s", help="Section: description, props, methods, signals, enums, constants")
    p_cls.add_argument("--max-lines", type=int, default=160, help="Max output lines")

    p_search = sub.add_parser("search", help="Full-text search across Godot 4.8 docs")
    p_search.add_argument("query", help="Search string")
    p_search.add_argument("--scope", choices=("all", "classes", "tutorials"), default="all")
    p_search.add_argument("--limit", type=int, default=20)

    p_tut = sub.add_parser("tutorials", help="List available Godot 4.8 tutorials")
    p_tut.add_argument("--filter", "-f", help="Substring filter")

    args = parser.parse_args()

    if args.build_index:
        payload = build_index()
        print(
            f"Built {INDEX_PATH.relative_to(REPO_ROOT)}: "
            f"{payload['class_count']} classes, {payload['tutorial_count']} tutorials."
        )
        return 0

    if args.self_test:
        return self_test()

    if args.cmd == "class":
        return cmd_class(args.name, args.section, args.max_lines)
    if args.cmd == "search":
        return cmd_search(args.query, args.scope, args.limit)
    if args.cmd == "tutorials":
        return cmd_tutorials(args.filter)

    parser.print_help()
    return 0


if __name__ == "__main__":
    sys.exit(main())
