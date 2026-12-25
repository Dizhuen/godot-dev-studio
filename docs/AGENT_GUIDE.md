# Godot 4.8-stable Engineering & AI Agent Guide

This repository is a universal, self-contained **Godot 4.8-stable** workspace designed for rapid, reliable development of any game genre (2D, 3D, pixel art, mobile, desktop, web).

## 1. Querying the Offline Godot 4.8 Documentation
100% of the official `godotengine/godot-docs` (`4.8` branch) text documentation is vendored under `docs/godot-4.8/` with a prebuilt index at `docs/CLASSREF_INDEX.json`.

```bash
# Inspect any Godot 4.8 class reference
python3 tools/docs_search.py class CharacterBody2D
python3 tools/docs_search.py class Node3D --section methods
python3 tools/docs_search.py class @GDScript --section methods

# Full-text search across all 1,600+ official docs
python3 tools/docs_search.py search "Jolt"
python3 tools/docs_search.py search "NavigationAgent3D" --scope classes

# Browse tutorials by topic
python3 tools/docs_search.py tutorials --filter shaders
```

Always check the local class reference before guessing method signatures, signal names, or enum constants introduced or changed in Godot 4.4–4.8.

## 2. Core Architecture & Autoloads (`godot/src/`)
- **`EventBus`** (`res://src/autoload/event_bus.gd`) — typed global signal bus for decoupled cross-scene events.
- **`SceneManager`** (`res://src/autoload/scene_manager.gd`) — async scene switching with fade overlay (`SceneManager.change_scene("res://...")`).
- **`AudioManager`** (`res://src/autoload/audio_manager.gd`) — 8-channel pooled SFX player + dual-deck crossfading music player on `Master / Music / SFX / UI` buses.
- **`SaveManager`** (`res://src/autoload/save_manager.gd`) — schema-versioned JSON persistence with atomic `.tmp` write and `.bak` recovery.
- **`SettingsManager`** (`res://src/autoload/settings_manager.gd`) — `ConfigFile` persistence (`user://settings.cfg`).
- **`StateMachine` / `State`** (`res://src/core/`) — typed FSM for actors, AI, and game states.
- **`ObjectPool`** (`res://src/core/object_pool.gd`) — zero-GC node pool for projectiles, VFX, and spawned entities.

## 3. GDScript 2.0 Standards
- **Static typing everywhere**: annotate all variables, parameters, return types, and typed arrays (`Array[Node]`, `PackedVector2Array`).
- **Tabs for indentation** in `.gd` files (matches Godot editor defaults and `.editorconfig`).
- **No per-frame allocations in `_process`/`_physics_process`**: reuse `ObjectPool`, avoid rebuilding UI trees every frame, and update HUD labels on events or throttled intervals.
- **Avoid broken `res://` paths**: run `python3 tools/check_project.py` before every commit.

## 4. Choosing a Renderer & Physics Profile
`godot/project.godot` defaults to `gl_compatibility` (maximum portability across Web, low-end mobile, and software-GL CI) and **Jolt Physics** for 3D.
- **High-end 3D Desktop**: switch `rendering/renderer/rendering_method` to `"forward_plus"`.
- **Modern 3D Mobile**: switch `rendering/renderer/rendering_method.mobile` to `"mobile"`.
- **Pixel Art 2D**: set `[rendering] textures/canvas_textures/default_texture_filter=0` (Nearest) and `window/stretch/mode="viewport"`.

## 5. Verification Workflow
```bash
make check        # Static project & res:// validation + docs index self-test
make test         # Headless Godot 4.8 unit tests (exit code 0/1)
make bench        # Software-GL frame-time & memory benchmark (Xvfb + Mesa)
make export-linux # Export Linux x86_64 build
make export-web   # Export Web HTML5 build
```
