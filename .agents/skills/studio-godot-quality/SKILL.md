---
name: studio-godot-quality
description: Studio quality standards for Dizhuen/godot-dev-studio on Godot 4.8-stable: scene-based headless testing, xvfb benchmarks, zero-GC physics queries (*_into), ObjectPool, AudioManager pooling, Trail3D/Label 4.8 caveats, and static checks.
---

# Studio Godot 4.8 Quality Standards

Use this skill alongside vendored `godot-gdscript`, `godot-gdscript-headless-testing`, and `performance-optimization` when implementing, refactoring, or reviewing GDScript, scenes, tests, or benchmarks.

## 1. Testing & Benchmark Contracts
- **Unit tests MUST run as a scene**, never bare `--script` extending `SceneTree`, so `project.godot` autoloads (`EventBus`, `SettingsManager`, `SaveManager`, `AudioManager`, `SceneManager`) are initialized:
  ```bash
  .godot-bin/godot --headless --path godot res://tests/test_runner.tscn
  ```
- **Visual/frame-time benchmarks** run under software GL Compatibility:
  ```bash
  LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s "-screen 0 1280x720x24" \
    .godot-bin/godot --path godot --rendering-driver opengl3 res://tests/benchmark_runner.tscn
  ```
- **Static check** must pass before handoff:
  ```bash
  python3 tools/check_project.py
  ```
- **Headless safety:** Do not assert rendered output inside `--headless` runs:
  - `Trail3D` lifetime trails stay empty when headless.
  - `Label.get_rendered_font_size()` requires a rendered frame (`await RenderingServer.frame_post_draw`).

## 2. Core Architecture & Zero-GC Hot-Loop Budgets
- **Composition over deep inheritance:** Keep custom inheritance depth `<= 2`; attach reusable component nodes/scenes and communicate via **signal-up / call-down** or `EventBus`.
- **Resource-driven data:** Store stats, waves, items, and tuning curves in typed `.tres` `Resource` subclasses — never hardcode gameplay constants inside `_process` or `_physics_process`.
- **Pre-allocate 3D physics queries** using Godot 4.8 `*_into()` APIs and reusable result objects:
  ```gdscript
  var _ray_params := PhysicsRayQueryParameters3D.new()
  var _ray_result := PhysicsIntersectRayResult3D.new()

  func _physics_process(_delta: float) -> void:
  	var space_state := get_world_3d().direct_space_state
  	_ray_params.from = global_position
  	_ray_params.to = global_position + Vector3.DOWN * 2.0
  	space_state.intersect_ray_into(_ray_params, _ray_result)
  ```
  Verify 2D equivalents and exact property names via `python3 tools/docs_search.py class PhysicsDirectSpaceState3D --section methods`.
- **Pool high-churn nodes** (projectiles, floating damage numbers, hit sparks, decals) with `godot/src/core/ObjectPool`. Reset velocity, timers, visibility, and signals on release/acquire.
- **Audio pooling:** Never instantiate one-shot `AudioStreamPlayer` nodes per event. Route transient SFX through `AudioManager`'s 8-channel pool (`SFX`/`UI` bus) and music through its crossfade path (`Music` bus).
- **Event-driven UI:** Update HUD labels/bars only on signal or dirty-flag change, never unconditionally every frame.

## 3. Godot 4.8-Specific Quality Gates
- **No string comments:** GDScript 4.8 removed standalone string literals as comments; use `#` exclusively.
- **No inner-class self-inheritance:** A script cannot inherit from one of its own inner classes in 4.8.
- **GL Compatibility baseline:** Every custom shader, trail, and UI effect must remain legible under `--rendering-driver opengl3`. Dark, semi-transparent `Trail3D` strips read darker under Compatibility.
- **Dynamic UI text:** Prefer `Label.resize_font_to_fit = true` with explicit `minimum_font_size` and `maximum_font_size` so localized text never clips containers.
- **Jolt Physics 3D:** Never apply non-uniform scale to `CollisionShape3D`; resize `Shape3D` dimensions directly.
- **C# / .NET:** Godot 4.8 requires **.NET 10 SDK** when building C# targets.

## 4. Performance Budgets
| Metric | Low-End / Compatibility / Software GL | Mid Desktop (Forward+ 1080p) | Hard Failure |
|---|---|---|---|
| Frame Time (P95) | `<= 15.0 ms` (60 FPS) / `<= 28.0 ms` (30 FPS) | `<= 12.0 ms` | `> 33.3 ms` mobile / `> 16.6 ms` desktop |
| Draw Calls / frame | `<= 150` (2D) / `<= 300` (3D) | `<= 800` (2D) / `<= 1500` (3D) | `> 2x` tier budget |
| Active Scene Nodes | `<= 500` | `<= 2,500` | Unbounded growth over soak test |
| Static RAM | `<= 256 MB` | `<= 1.0 GB` | Monotonic leak `> +5 MB / 5 min` |

## 5. Review Checklist
- [ ] All referenced Godot 4.8 classes/methods verified via `python3 tools/docs_search.py`
- [ ] No bare `--script` test commands referencing autoloads
- [ ] No per-frame `new()` / `instantiate()` / `load()` / string formatting churn in `_physics_process()`
- [ ] Physics raycasts use `*_into()` with reused `PhysicsIntersectRayResult*` objects
- [ ] High-churn VFX/projectiles use `ObjectPool`; SFX use `AudioManager`
- [ ] `python3 tools/check_project.py` and `res://tests/test_runner.tscn` pass with zero `SCRIPT ERROR` lines
