---
name: studio-3d-asset-pipeline
description: Autonomous Godot 4.8 <-> Blender 5.3.1 3D asset production pipeline. Plans required 3D models from the game's GDD, bootstraps Dizhuen/blender-dev-studio, runs the Generate -> Inspect -> Critique -> Refine loop in Blender, and imports verified .glb models into Godot 4.8.
---

# Studio 3D Asset Pipeline (Godot 4.8 ↔ Blender 5.3.1)

Use this skill whenever a 3D Godot game needs custom 3D models (characters, props, environment assets, modular architecture) instead of gray-box primitives.

## Step 1: Plan the 3D Asset Manifest

From `docs/GDD.md` and `docs/PLAN.md`, list every required 3D asset in `assets_src/3d/ASSET_LIST.md` before modeling:
- **Slug** (snake_case, e.g., `hero_bot`, `supply_crate`, `stone_archway`)
- **Template** (`hard_surface_prop` | `stylized_character` | `environment_asset` | `architectural_piece`)
- **Gameplay Role & Scale (m)** (exact height/footprint matching Godot `CollisionShape3D` and character scale `1 BU = 1 m`)
- **Triangle Budget & Rig** (`max_tris`, `require_rig: true/false`)
- **Target Godot Path** (`res://assets/models/<slug>/<slug>.glb`)

Get user approval on `ASSET_LIST.md` before generating a full batch of models.

## Step 2: Bootstrap Blender Dev Studio (Once per Machine)

```bash
make setup-blender
```
This clones `Dizhuen/blender-dev-studio` into `.blender-studio/` (gitignored) and installs Blender 5.3.1 headless.

**Mandatory:** Read the Blender studio skills directly from `.blender-studio/.agents/skills/`:
- `.blender-studio/.agents/skills/router/SKILL.md`
- `.blender-studio/.agents/skills/studio-3d-brief/SKILL.md`
- `.blender-studio/.agents/skills/studio-iterative-loop/SKILL.md`
- `.blender-studio/.agents/skills/studio-blender-quality/SKILL.md`
- `.blender-studio/.agents/skills/studio-3d-critic-review/SKILL.md`
- Plus specialist skills (`blender-hardsurface-modeling`, `blender-character-rigging`, `blender-pbr-materials`, `3d-review`, etc.).

Verify unfamiliar Blender 5.3 APIs via `python3 .blender-studio/tools/bpy_docs.py`.

## Step 3: Per-Asset Iterative Loop (Generate → Inspect → Refine)

Work on **one asset at a time** so defects stay isolated:

```bash
# 1. Scaffold source workspace in assets_src/3d/<slug>/
python3 tools/asset_pipeline.py init --slug <slug> --template <template>

# 2. Edit assets_src/3d/<slug>/brief.md, spec.json, and build.py
# 3. Build .blend + .glb in Blender 5.3.1
python3 tools/asset_pipeline.py build --slug <slug>

# 4. Render 8-view contact_sheet.png + mesh_audit.json
python3 tools/asset_pipeline.py inspect --slug <slug>
```

5. **Visual Read & Critique (Mandatory):** Open `assets_src/3d/<slug>/out/contact_sheet.png` (all 8 views) and read `assets_src/3d/<slug>/out/mesh_audit.json`. Fix all P0/P1 defects in `build.py` and repeat steps 3–5 (max 5 iterations) until `overall_status == "PASS"` and silhouette/materials match the game's art direction.

## Step 4: Verified Import into Godot 4.8

```bash
python3 tools/asset_pipeline.py import-godot --slug <slug>
```
This refuses `FAIL` audits, copies `asset.glb` to `godot/assets/models/<slug>/<slug>.glb`, and runs Godot 4.8 `--headless --path godot --import --quit` to confirm zero import errors.

## Step 5: Wire Into Godot 4.8 Scenes

- Instantiate `res://assets/models/<slug>/<slug>.glb` inside a dedicated wrapper scene (e.g., `godot/src/entities/<slug>.tscn`) with `scale = Vector3.ONE` and a matching Jolt `CollisionShape3D`.
- Never place raw `.blend` files inside `godot/`; keep reproducible `build.py`/`brief.md`/`spec.json` under `assets_src/3d/<slug>/` and only final verified `.glb` files under `godot/assets/models/`.
- Check overall progress anytime with `python3 tools/asset_pipeline.py status`.
