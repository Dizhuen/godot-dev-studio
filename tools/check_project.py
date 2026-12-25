#!/usr/bin/env python3
"""Static integrity validator for Godot 4.8 projects & Agent Skills.

Checks:
  1. project.godot exists, targets Godot 4.8, and declares valid res:// paths.
  2. Every res:// path referenced in project.godot, .tscn, and .tres files resolves on disk.
  3. All .gd scripts are valid UTF-8, have no merge-conflict markers, and no mixed tabs/spaces.
  4. Root multi-agent entrypoints (AGENTS.md, CLAUDE.md, GEMINI.md, .gemini/settings.json,
     .github/copilot-instructions.md) exist.
  5. Every skill under .agents/skills/<name>/SKILL.md has valid YAML frontmatter with
     `name` matching the directory name and a non-empty `description`.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
GODOT_DIR = REPO_ROOT / "godot"
SKILLS_DIR = REPO_ROOT / ".agents" / "skills"

RES_PATH_RE = re.compile(r'res://([A-Za-z0-9_./\-]+)')
CONFLICT_RE = re.compile(r'^(<{7}|={7}|>{7})', flags=re.MULTILINE)
FRONTMATTER_RE = re.compile(r'^---\n(.*?)\n---\n', flags=re.DOTALL)


def check_project() -> tuple[list[str], int, int]:
    errors: list[str] = []
    project_file = GODOT_DIR / "project.godot"
    if not project_file.is_file():
        return [f"Missing {project_file}"], 0, 0

    proj_text = project_file.read_text(encoding="utf-8")
    if 'config_version=5' not in proj_text:
        errors.append("project.godot missing config_version=5")
    if '"4.8"' not in proj_text:
        errors.append('project.godot does not target Godot "4.8"')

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

    tscn_count = len(list(GODOT_DIR.rglob("*.tscn")))
    return errors, len(gd_files), tscn_count


def check_agent_setup() -> tuple[list[str], int]:
    errors: list[str] = []
    required_files = [
        "AGENTS.md",
        "CLAUDE.md",
        "GEMINI.md",
        ".gemini/settings.json",
        ".github/copilot-instructions.md",
    ]
    for rel in required_files:
        p = REPO_ROOT / rel
        if not p.is_file():
            errors.append(f"Missing multi-agent entrypoint: {rel}")

    gemini_settings = REPO_ROOT / ".gemini" / "settings.json"
    if gemini_settings.is_file():
        try:
            json.loads(gemini_settings.read_text(encoding="utf-8"))
        except json.JSONDecodeError as exc:
            errors.append(f"Invalid JSON in .gemini/settings.json: {exc}")

    if not SKILLS_DIR.is_dir():
        errors.append("Missing .agents/skills directory")
        return errors, 0

    skill_dirs = sorted(p for p in SKILLS_DIR.iterdir() if p.is_dir())
    valid_skills = 0
    for sdir in skill_dirs:
        skill_md = sdir / "SKILL.md"
        if not skill_md.is_file():
            errors.append(f"Skill directory missing SKILL.md: {sdir.relative_to(REPO_ROOT)}")
            continue
        raw = skill_md.read_text(encoding="utf-8", errors="replace")
        if CONFLICT_RE.search(raw):
            errors.append(f"Merge conflict marker in {skill_md.relative_to(REPO_ROOT)}")
        m = FRONTMATTER_RE.match(raw)
        if not m:
            errors.append(f"Missing YAML frontmatter in {skill_md.relative_to(REPO_ROOT)}")
            continue
        fm = m.group(1)
        name_m = re.search(r'^name:\s*(.+?)\s*$', fm, flags=re.MULTILINE)
        desc_m = re.search(r'^description:\s*(.+?)\s*$', fm, flags=re.MULTILINE)
        if not name_m:
            errors.append(f"Missing 'name' in frontmatter: {skill_md.relative_to(REPO_ROOT)}")
            continue
        skill_name = name_m.group(1).strip().strip('"\'')
        if skill_name != sdir.name:
            errors.append(
                f"Skill name mismatch in {skill_md.relative_to(REPO_ROOT)}: "
                f"frontmatter '{skill_name}' != dir '{sdir.name}'"
            )
        if not desc_m or not desc_m.group(1).strip():
            errors.append(f"Missing 'description' in frontmatter: {skill_md.relative_to(REPO_ROOT)}")
            continue
        valid_skills += 1

    return errors, valid_skills


def main() -> int:
    proj_errors, gd_count, tscn_count = check_project()
    agent_errors, skill_count = check_agent_setup()
    errors = proj_errors + agent_errors

    if errors:
        print("Project validation FAILED:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(
        f"OK: Godot 4.8 project & agent setup verified "
        f"({gd_count} scripts, {tscn_count} scenes, {skill_count} skills)."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
