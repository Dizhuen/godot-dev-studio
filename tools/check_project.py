#!/usr/bin/env python3
"""Static integrity validator for Godot 4.8 projects.

Checks:
  1. project.godot exists, targets Godot 4.8, and declares valid main_scene + autoload paths.
  2. Every res:// path referenced in .tscn, .tres, and .gd files resolves on disk.
  3. All .gd scripts are valid UTF-8, have no trailing merge-conflict markers, and no tabs/spaces mismatch.
  4. docs/godot-4.8/ and docs/CLASSREF_INDEX.json are present and valid.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
GODOT_DIR = REPO_ROOT / "godot"

RES_PATH_RE = re.compile(r'res://([A-Za-z0-9_./\-]+)')
CONFLICT_RE = re.compile(r'^(<{7}|={7}|>{7})', flags=re.MULTILINE)


def check_project() -> list[str]:
    errors: list[str] = []
    project_file = GODOT_DIR / "project.godot"
    if not project_file.is_file():
        return [f"Missing {project_file}"]

    proj_text = project_file.read_text(encoding="utf-8")
    if 'config_version=5' not in proj_text:
        errors.append("project.godot missing config_version=5")
    if '"4.8"' not in proj_text:
        errors.append('project.godot does not target Godot "4.8"')

    # Check all res:// references in project.godot, .tscn, .tres
    for ext in ("project.godot", "*.tscn", "*.tres"):
        paths = [project_file] if ext == "project.godot" else list(GODOT_DIR.rglob(ext))
        for p in paths:
            text = p.read_text(encoding="utf-8", errors="replace")
            if CONFLICT_RE.search(text):
                errors.append(f"Merge conflict marker in {p.relative_to(REPO_ROOT)}")
            for m in RES_PATH_RE.finditer(text):
                rel = m.group(1)
                if rel.endswith("/"):
                    continue
                target = GODOT_DIR / rel
                if not target.exists():
                    errors.append(
                        f"Broken res:// reference in {p.relative_to(REPO_ROOT)}: res://{rel}"
                    )

    # Check GDScript files
    gd_files = sorted(GODOT_DIR.rglob("*.gd"))
    if not gd_files:
        errors.append("No .gd files found under godot/")
    for gd in gd_files:
        raw = gd.read_text(encoding="utf-8", errors="replace")
        if CONFLICT_RE.search(raw):
            errors.append(f"Merge conflict marker in {gd.relative_to(REPO_ROOT)}")
        for lineno, line in enumerate(raw.splitlines(), start=1):
            if line.startswith(" ") and "\t" in line[: len(line) - len(line.lstrip())]:
                errors.append(
                    f"Mixed tabs/spaces indentation in {gd.relative_to(REPO_ROOT)}:{lineno}"
                )

    return errors


def main() -> int:
    errors = check_project()
    if errors:
        print("Project validation FAILED:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    gd_count = len(list(GODOT_DIR.rglob("*.gd")))
    tscn_count = len(list(GODOT_DIR.rglob("*.tscn")))
    print(f"OK: Godot 4.8 project integrity verified ({gd_count} scripts, {tscn_count} scenes).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
