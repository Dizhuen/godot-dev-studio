# AGENTS.md — Dizhuen/godot-dev-studio

Single source of truth for AI agents working in this repository. Keep instructions terse and verify every Godot API against the vendored 4.8 docs before coding.

## Engine & Repository Ground Truth
- **Engine:** Godot 4.8-stable (`4.8.stable.official`), **Jolt Physics 3D**, **GL Compatibility** default (`Forward+` / `Mobile` switchable).
- **Vendored docs:** `docs/godot-4.8/` (1,639 files, 1,112 classes, 403 tutorials) + `docs/CLASSREF_INDEX.json`.
- **Autoloads (`godot/src/autoload/`):** `EventBus`, `SettingsManager`, `SaveManager`, `AudioManager` (8-channel pooled SFX + crossfade music on `Master`/`Music`/`SFX`/`UI`), `SceneManager` (fade overlay).
- **Core classes (`godot/src/core/`):** `State`, `StateMachine`, `ObjectPool`.
- **Templates (`templates/`):** `2d_platformer`, `2d_topdown`, `3d_first_person`, `ui_incremental`.
- **3D Asset Bridge (Blender 5.3.1):** `tools/setup_blender_studio.sh` + `tools/asset_pipeline.py` connect directly to `Dizhuen/blender-dev-studio` (cloned into gitignored `.blender-studio/`) so the agent can plan, generate, visually inspect (`contact_sheet.png` + `mesh_audit.json`), refine, and import verified `.glb` models into `godot/assets/models/<slug>/<slug>.glb`.
- **Skill library (`.agents/skills/`):** 54 skills total — `router`, 6 custom `studio-*` skills, and 47 vendored Apache-2.0 skills from `gamedev-skills/awesome-gamedev-agent-skills` (`16` Godot 4.8, `16` discipline, `9` genre, `6` workflow).

## Essential Commands
```bash
# Offline Godot 4.8 docs lookup (use before guessing any API)
python3 tools/docs_search.py class <Name> [--section methods|props|signals|enums]
python3 tools/docs_search.py search "<query>"
python3 tools/docs_search.py tutorials [--filter <topic>]
python3 tools/docs_search.py --self-test

# Static validation (project.godot, res:// refs, GDScript indent/conflicts, SKILL.md frontmatter)
python3 tools/check_project.py

# Headless import & script parse check
.godot-bin/godot --headless --path godot --import --quit

# Headless unit tests (MUST run as a scene so project.godot autoloads load)
.godot-bin/godot --headless --path godot res://tests/test_runner.tscn

# Visual/software-GL benchmark (CI equivalent)
LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s "-screen 0 1280x720x24" \
  .godot-bin/godot --path godot --rendering-driver opengl3 res://tests/benchmark_runner.tscn

# Autonomous 3D asset production via Dizhuen/blender-dev-studio (Blender 5.3.1)
make setup-blender
python3 tools/asset_pipeline.py init --slug <slug> --template hard_surface_prop
python3 tools/asset_pipeline.py build --slug <slug>
python3 tools/asset_pipeline.py inspect --slug <slug>
python3 tools/asset_pipeline.py import-godot --slug <slug>
```

## Skill Routing
Start at **`.agents/skills/router/SKILL.md`** to pick from the 47 vendored skills (Godot 4.8, discipline, genre, workflow). Always stack the matching **custom studio skill** on top:

| Skill | Use When |
|---|---|
| `.agents/skills/router/SKILL.md` | Selecting the minimal Godot 4.8 skill stack (2–4 leaf skills max) for any task |
| `.agents/skills/studio-game-design/SKILL.md` | Pre-production GDD, `<= 3` falsifiable pillars, 3-tier loop, MDA, TTK/DPS/economy math, onboarding, exploit checks |
| `.agents/skills/studio-game-planning/SKILL.md` | Risk-first milestones (`M0 -> M4`), Risk Score matrix, strict Cut List, `<= 4`-file atomic tasks, DoD gates |
| `.agents/skills/studio-3d-asset-pipeline/SKILL.md` | Planning 3D models from GDD, running Blender 5.3.1 Generate → Inspect → Refine loop via `Dizhuen/blender-dev-studio`, and importing verified `.glb` models into Godot 4.8 |
| `.agents/skills/studio-godot-quality/SKILL.md` | Writing/reviewing GDScript, scene-based headless tests, benchmarks, `ObjectPool`, zero-GC `*_into()` physics queries |
| `.agents/skills/studio-game-feel/SKILL.md` | Godot 4.8-native polish (`Trail3D`, `INTERPOLATION_MAKIMA`, `Control.offset_transform_*`, `AudioManager` pool, `trauma^2` shake, accessibility) |
| `.agents/skills/studio-critic-review/SKILL.md` | Adversarial multi-lens audit (Design, UX, Godot 4.8, Perf/QA), P0/P1/P2 rubric, softlock/aspect/input checklists, fix-and-reverify loop |

*Rule:* Vendored skills supply engine/discipline/genre implementation depth; `studio-*` skills enforce this studio's design gates, production discipline, and Godot 4.8 repo conventions.

## Godot 4.8 Invariants
1. **Verify APIs locally first:** Run `python3 tools/docs_search.py` for any 4.8 class, signal, enum, or property not verified in the current session.
2. **GDScript 4.8 strictness:** Use static typing (`var`, params, returns, typed `Array[T]` / `Dictionary[K, V]`). Never use standalone string literals as comments (removed in 4.8), and never inherit an inner class from its enclosing script.
3. **Zero-GC physics queries:** In hot loops (`_physics_process`), reuse pre-allocated parameters and `*_into()` methods (e.g., `PhysicsDirectSpaceState3D.intersect_ray_into(params, result)` with `PhysicsIntersectRayResult3D`).
4. **Compatibility baseline:** Materials, shaders, and VFX must work cleanly under GL Compatibility (`opengl3`) so Web HTML5 and low-end targets stay green.
5. **Reuse repo primitives:** Route events through `EventBus`, SFX/music through `AudioManager`, transitions through `SceneManager`, saves through `SaveManager`, preferences through `SettingsManager`, actor states through `StateMachine`, and high-churn nodes through `ObjectPool`.
6. **2D & 3D defaults:** Use `TileMapLayer` (never deprecated `TileMap`). Assume **Jolt Physics** for 3D; never apply non-uniform scale to `CollisionShape3D`.
7. **Headless safety:** Guard visual-only assertions when running `--headless` (e.g., `Trail3D` lifetime trails are empty headless; `Label.get_rendered_font_size()` requires a rendered frame).

## Verification Gates (Required Before Claiming Done)
1. **Static check:** `python3 tools/check_project.py` exits `0`.
2. **Docs check (if touching `tools/docs_search.py` or `docs/`):** `python3 tools/docs_search.py --self-test` exits `0`.
3. **Headless import & unit tests:** `--import --quit` and `res://tests/test_runner.tscn` exit `0` with zero `SCRIPT ERROR` / `ERROR:` lines.
4. **3D assets (when generating models via Blender):** `mesh_audit.json` has `overall_status == "PASS"`, `contact_sheet.png` was visually inspected, and `asset_pipeline.py import-godot` exited `0`.
5. **Benchmark (when changing hot loops, pooling, physics, or VFX):** Run `benchmark_runner.tscn` and confirm no frame-time or RAM regression.
6. **CI parity:** Do not break GitHub Actions export targets (**Linux x86_64** + **Web HTML5**).

## NEVER Do
- **NEVER** run autoload-dependent tests with `godot --headless --script ...` extending `SceneTree`; autoloads will not load. Always run `res://tests/test_runner.tscn`.
- **NEVER** emit Godot 3 syntax (`yield`, `export var`, `onready var`, `KinematicBody2D`, `Spatial`, `instance()`, `TileMap`).
- **NEVER** invent Godot 4.8 APIs, signals, or `res://` paths without checking `tools/docs_search.py` or the filesystem.
- **NEVER** spawn transient `AudioStreamPlayer` nodes directly instead of using `AudioManager`'s 8-channel pool.
- **NEVER** instantiate/free high-frequency projectiles or VFX inside `_physics_process()` when `ObjectPool` applies.
- **NEVER** import an uninspected or `FAIL`-audited 3D model into `godot/assets/models/`, or place raw `.blend` files inside `godot/`.
- **NEVER** trust Godot's headless exit code `0` alone — always inspect stdout/stderr for `ERROR:` / `SCRIPT ERROR:`.
- **NEVER** duplicate rules in `CLAUDE.md`, `GEMINI.md`, or `.github/copilot-instructions.md` — edit `AGENTS.md` only.
- **NEVER** edit vendored files under `docs/godot-4.8/` or Apache-2.0 skills under `.agents/skills/` for repo-specific overrides — put repo rules in `studio-*` skills.
