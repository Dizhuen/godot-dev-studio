#!/usr/bin/env python3
"""Godot 4.8 <-> Blender 5.3.1 autonomous 3D asset pipeline bridge.

Drives Dizhuen/blender-dev-studio (installed at .blender-studio/) directly from
a Godot project so the agent can plan, generate, visually inspect, refine, and
import verified .glb models into godot/assets/models/<slug>/<slug>.glb.
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
BLENDER_STUDIO_DIR = Path(os.environ.get("BLENDER_STUDIO_DIR", str(REPO_ROOT / ".blender-studio"))).resolve()
ASSETS_SRC_DIR = REPO_ROOT / "assets_src" / "3d"
GODOT_MODELS_DIR = REPO_ROOT / "godot" / "assets" / "models"


def _require_blender_studio() -> Path:
    if not (BLENDER_STUDIO_DIR / "tools" / "run_blender.py").is_file():
        raise FileNotFoundError(
            f"Blender Dev Studio not found at {BLENDER_STUDIO_DIR}. "
            "Run 'make setup-blender' (bash tools/setup_blender_studio.sh) first."
        )
    return BLENDER_STUDIO_DIR


def _find_blender_bin(studio: Path) -> str:
    env_bin = os.environ.get("BLENDER_BIN")
    if env_bin and Path(env_bin).is_file():
        return env_bin
    local_root = studio / ".blender"
    if local_root.is_dir():
        for cand in sorted(local_root.glob("*/blender"), reverse=True):
            if cand.is_file() and os.access(cand, os.X_OK):
                return str(cand)
    which_bin = shutil.which("blender")
    if which_bin:
        return which_bin
    raise FileNotFoundError(
        f"Blender binary not found under {local_root}. Run 'make setup-blender' first."
    )


def _run_in_blender_studio(script: Path, blend: Path | None = None, extra_args: list[str] | None = None) -> int:
    studio = _require_blender_studio()
    blender_bin = _find_blender_bin(studio)

    # Inject .blender-studio onto sys.path before -P (Blender ignores PYTHONPATH by default)
    bootstrap_expr = f"import sys; sys.path.insert(0, {str(studio)!r})"
    cmd = [
        blender_bin,
        "--background",
        "--factory-startup",
        "--disable-autoexec",
        "--python-exit-code",
        "1",
    ]
    if blend is not None:
        cmd.append(str(blend.resolve()))
    cmd.extend(["--python-expr", bootstrap_expr, "-P", str(script.resolve())])
    if extra_args:
        cmd.append("--")
        cmd.extend(extra_args)

    proc = subprocess.run(cmd, cwd=str(studio))
    return proc.returncode


def cmd_init(args: argparse.Namespace) -> int:
    studio = _require_blender_studio()
    template_dir = studio / "templates" / args.template
    if not template_dir.is_dir():
        available = sorted(d.name for d in (studio / "templates").iterdir() if d.is_dir())
        print(f"ERROR: Unknown template '{args.template}'. Available: {', '.join(available)}", file=sys.stderr)
        return 2

    target_dir = ASSETS_SRC_DIR / args.slug
    if target_dir.exists() and not args.force:
        print(f"ERROR: {target_dir} already exists (pass --force to overwrite).", file=sys.stderr)
        return 2

    if target_dir.exists():
        shutil.rmtree(target_dir)
    target_dir.parent.mkdir(parents=True, exist_ok=True)
    shutil.copytree(template_dir, target_dir)

    spec_path = target_dir / "spec.json"
    if spec_path.is_file():
        spec = json.loads(spec_path.read_text(encoding="utf-8"))
        spec["asset"] = args.slug
        spec_path.write_text(json.dumps(spec, indent=2) + "\n", encoding="utf-8")

    print(f"Initialized 3D asset workspace: {target_dir.relative_to(REPO_ROOT)} (template={args.template})")
    return 0


def cmd_build(args: argparse.Namespace) -> int:
    asset_dir = ASSETS_SRC_DIR / args.slug
    build_py = asset_dir / "build.py"
    if not build_py.is_file():
        print(f"ERROR: {build_py} not found. Run 'asset_pipeline.py init --slug {args.slug}' first.", file=sys.stderr)
        return 2
    out_dir = asset_dir / "out"
    out_dir.mkdir(parents=True, exist_ok=True)
    return _run_in_blender_studio(build_py, extra_args=["--out", str(out_dir)])


def cmd_inspect(args: argparse.Namespace) -> int:
    studio = _require_blender_studio()
    asset_dir = ASSETS_SRC_DIR / args.slug
    out_dir = asset_dir / "out"
    blend_file = out_dir / "asset.blend"
    spec_file = asset_dir / "spec.json"
    if not blend_file.is_file():
        print(f"ERROR: {blend_file} not found. Run 'asset_pipeline.py build --slug {args.slug}' first.", file=sys.stderr)
        return 2

    extra = [
        "--out", str(out_dir),
        "--asset", args.slug,
        "--tile-size", str(args.tile_size),
        "--samples", str(args.samples),
        "--hero-samples", str(args.hero_samples),
    ]
    if spec_file.is_file():
        extra.extend(["--spec", str(spec_file)])
    if args.require_pass:
        extra.append("--require-pass")

    return _run_in_blender_studio(studio / "tools" / "render_inspect.py", blend=blend_file, extra_args=extra)


def cmd_import_godot(args: argparse.Namespace) -> int:
    asset_dir = ASSETS_SRC_DIR / args.slug
    out_dir = asset_dir / "out"
    glb_src = out_dir / "asset.glb"
    audit_src = out_dir / "mesh_audit.json"

    if not glb_src.is_file():
        print(f"ERROR: {glb_src} not found. Run build + inspect first.", file=sys.stderr)
        return 2
    if not audit_src.is_file():
        print(f"ERROR: {audit_src} not found. Run inspect before importing into Godot.", file=sys.stderr)
        return 2

    audit = json.loads(audit_src.read_text(encoding="utf-8"))
    if audit.get("overall_status") == "FAIL" and not args.allow_fail:
        print(
            f"ERROR: Refusing to import '{args.slug}' into Godot because mesh_audit.json status is FAIL. "
            "Fix P0 defects and re-run inspect.",
            file=sys.stderr,
        )
        return 3

    dest_dir = GODOT_MODELS_DIR / args.slug
    dest_dir.mkdir(parents=True, exist_ok=True)
    glb_dst = dest_dir / f"{args.slug}.glb"
    shutil.copy2(glb_src, glb_dst)
    shutil.copy2(audit_src, dest_dir / "mesh_audit.json")
    print(
        f"Imported {glb_dst.relative_to(REPO_ROOT)} "
        f"(status={audit.get('overall_status')}, tris={audit['metrics']['geometry']['triangles']})"
    )

    if not args.skip_godot_import:
        godot_bin = os.environ.get("GODOT", str(REPO_ROOT / ".godot-bin" / "godot"))
        if Path(godot_bin).is_file():
            proc = subprocess.run(
                [godot_bin, "--headless", "--path", str(REPO_ROOT / "godot"), "--import", "--quit"],
                capture_output=True,
                text=True,
                timeout=120,
            )
            combined = (proc.stdout or "") + "\n" + (proc.stderr or "")
            if proc.returncode != 0 or "ERROR:" in combined or "SCRIPT ERROR:" in combined:
                print("ERROR: Godot headless import reported errors:", file=sys.stderr)
                print(combined, file=sys.stderr)
                return 1
            print(f"Verified Godot 4.8 headless import for res://assets/models/{args.slug}/{args.slug}.glb")
        else:
            print(f"NOTE: Godot binary not found at {godot_bin}; skipped headless --import check.")

    return 0


def cmd_status(_args: argparse.Namespace) -> int:
    rows = []
    if ASSETS_SRC_DIR.is_dir():
        for d in sorted(p for p in ASSETS_SRC_DIR.iterdir() if p.is_dir()):
            audit_file = d / "out" / "mesh_audit.json"
            status = "UNINSPECTED"
            tris = None
            dims = None
            if audit_file.is_file():
                data = json.loads(audit_file.read_text(encoding="utf-8"))
                status = data.get("overall_status", "UNKNOWN")
                tris = data.get("metrics", {}).get("geometry", {}).get("triangles")
                dims = data.get("metrics", {}).get("spatial", {}).get("dimensions_m")
            imported = (GODOT_MODELS_DIR / d.name / f"{d.name}.glb").is_file()
            rows.append(
                {
                    "slug": d.name,
                    "audit_status": status,
                    "triangles": tris,
                    "dimensions_m": dims,
                    "imported_in_godot": imported,
                    "godot_res_path": f"res://assets/models/{d.name}/{d.name}.glb" if imported else None,
                }
            )
    print(json.dumps({"blender_studio_ready": (BLENDER_STUDIO_DIR / "tools" / "run_blender.py").is_file(), "assets": rows}, indent=2))
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Godot 4.8 <-> Blender 5.3.1 3D asset pipeline bridge.")
    sub = parser.add_subparsers(dest="command", required=True)

    p_init = sub.add_parser("init", help="Scaffold a new 3D asset workspace from a blender-dev-studio template")
    p_init.add_argument("--slug", required=True)
    p_init.add_argument("--template", default="hard_surface_prop")
    p_init.add_argument("--force", action="store_true")
    p_init.set_defaults(func=cmd_init)

    p_build = sub.add_parser("build", help="Build asset.blend and asset.glb in Blender 5.3.1")
    p_build.add_argument("--slug", required=True)
    p_build.set_defaults(func=cmd_build)

    p_insp = sub.add_parser("inspect", help="Render 8-view contact_sheet.png and mesh_audit.json")
    p_insp.add_argument("--slug", required=True)
    p_insp.add_argument("--tile-size", type=int, default=384)
    p_insp.add_argument("--samples", type=int, default=12)
    p_insp.add_argument("--hero-samples", type=int, default=20)
    p_insp.add_argument("--require-pass", action="store_true")
    p_insp.set_defaults(func=cmd_inspect)

    p_imp = sub.add_parser("import-godot", help="Copy verified .glb into godot/assets/models/<slug>/ and run Godot --import")
    p_imp.add_argument("--slug", required=True)
    p_imp.add_argument("--allow-fail", action="store_true")
    p_imp.add_argument("--skip-godot-import", action="store_true")
    p_imp.set_defaults(func=cmd_import_godot)

    p_st = sub.add_parser("status", help="Show status of all 3D assets and Godot imports")
    p_st.set_defaults(func=cmd_status)

    args = parser.parse_args()
    return args.func(args)


if __name__ == "__main__":
    raise SystemExit(main())
