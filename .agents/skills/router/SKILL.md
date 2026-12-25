---
name: router
description: Godot 4.8-stable-only skill router for Dizhuen/godot-dev-studio. Maps any request from concept, design, planning, 3D asset generation via Blender, implementation, polish, critic review, to export/publish to exact skills under .agents/skills/.
---

# Godot 4.8 Studio Router

Repository baseline: **Godot 4.8-stable** (skip multi-engine detection). Check `godot/project.godot` first to confirm GDScript vs C#, 2D vs 3D, renderer (`gl_compatibility` / `forward_plus` / `mobile`), and existing autoloads (`EventBus`, `SettingsManager`, `SaveManager`, `AudioManager`, `SceneManager`).

## Loading Budget & Precedence

1. Load **this router + 2–4 leaf skills max** per turn. Never dump unrelated skills into context.
2. **Custom `studio-*` skills augment vendored skills — they never replace them.** Always stack the studio gate skill with the matching technical/workflow skill.
3. Prefer exact Godot 4.8 APIs (`godot-*` + `python3 tools/docs_search.py`) over generic prose when writing code, scenes, resources, shaders, or tests.

## Lifecycle Routing Table

| Stage / Intent | Primary Studio Skill(s) | Vendored Skills to Stack |
|---|---|---|
| Rough concept / pitch / one-pager | `studio-game-design` | `game-docs` + matching genre skill |
| Pre-production GDD, pillars, balance math, onboarding | `studio-game-design` | `game-docs` (formatting/templates only) + genre skill |
| Roadmap, milestones, risk matrix, task breakdown | `studio-game-planning` | `game-jam` (if timeboxed jam) |
| Fast throwaway spike / M0 risk validation | `studio-game-planning` | `prototype-fast` + minimal `godot-*` skill |
| Iterative build–playtest–refine loop | `studio-game-planning` | `game-loop` + implementation skills + `studio-game-feel` |
| Core GDScript architecture / scene tree / signals | `studio-godot-quality` | `godot-gdscript`, `godot-nodes-scenes`, `godot-signals-groups`, `godot-resources` |
| C# / .NET 10 gameplay code | `studio-godot-quality` | `godot-csharp`, `godot-nodes-scenes`, `godot-signals-groups` |
| 2D movement, slopes, one-way platforms, tilemaps | `studio-godot-quality` | `godot-2d-movement`, `godot-tilemap`, `godot-physics`, `physics-tuning` |
| 3D scenes, lighting, materials, cameras | `studio-godot-quality` | `godot-3d-essentials`, `camera-systems`, `godot-physics` |
| **3D model creation (characters, props, environment, architecture via Blender 5.3.1)** | **`studio-3d-asset-pipeline`** | `godot-3d-essentials` + `.blender-studio/.agents/skills/` (`router`, `studio-iterative-loop`, `studio-3d-critic-review`) |
| UI, HUD, menus, scaling, focus, accessibility | `studio-godot-quality` | `godot-ui-control`, `game-ui-ux`, `input-systems` |
| Animation, shaders, visuals, assets | `studio-game-feel` | `godot-animation`, `godot-shaders`, `shader-programming`, `game-visuals`, `create-game-assets` |
| Juice, hitstop, shake, knockback, camera feel | `studio-game-feel` | `game-feel`, `camera-systems`, `audio-design`, `godot-audio` |
| AI, pathfinding, behavior trees, utility AI | `studio-godot-quality` | `game-ai`, `ai-behavior-trees-utility-ai` |
| Level design, blockouts, pacing, procgen | `studio-game-design` | `level-design`, `procedural-gen` |
| Narrative, branching dialogue, save/load | `studio-godot-quality` | `dialogue-systems`, `save-systems`, `godot-resources` |
| Multiplayer / netcode / RPC sync | `studio-godot-quality` | `godot-multiplayer`, `godot-gdscript-headless-testing` |
| Performance profiling & optimization | `studio-critic-review` | `performance-optimization`, `studio-godot-quality` |
| Code review, QA audit, playtest critique, bug triage | `studio-critic-review` | `godot-gdscript-headless-testing` |
| Export builds, CI, web headers, store release | `studio-critic-review` | `godot-export`, `itch-publish`, `steam-publish` |

## Genre Skill Selector (Pick 1, max 2 for hybrids)

`platformer` · `roguelike` · `rpg` · `fps-shooter` · `tower-defense` · `card-game` · `visual-novel` · `survival-crafting` · `puzzle`

## Complete Skill Inventory (`.agents/skills/` — 54 Total)

- **Router (1):** `router`
- **Custom Studio (6):** `studio-game-design`, `studio-game-planning`, `studio-godot-quality`, `studio-game-feel`, `studio-critic-review`, `studio-3d-asset-pipeline`
- **Godot 4.8 (16):** `godot-gdscript`, `godot-nodes-scenes`, `godot-signals-groups`, `godot-2d-movement`, `godot-tilemap`, `godot-physics`, `godot-ui-control`, `godot-animation`, `godot-shaders`, `godot-3d-essentials`, `godot-resources`, `godot-audio`, `godot-multiplayer`, `godot-export`, `godot-csharp`, `godot-gdscript-headless-testing`
- **Disciplines (16):** `game-feel`, `level-design`, `game-ui-ux`, `performance-optimization`, `audio-design`, `camera-systems`, `input-systems`, `physics-tuning`, `save-systems`, `shader-programming`, `procedural-gen`, `game-visuals`, `create-game-assets`, `dialogue-systems`, `game-ai`, `ai-behavior-trees-utility-ai`
- **Genres (9):** `platformer`, `roguelike`, `rpg`, `fps-shooter`, `tower-defense`, `card-game`, `visual-novel`, `survival-crafting`, `puzzle`
- **Workflows (6):** `game-loop`, `game-docs`, `prototype-fast`, `game-jam`, `itch-publish`, `steam-publish`

## Tie-Breaker Rules

- Request says **"review / audit / roast / is it ready / find bugs"** -> route to `studio-critic-review` first (read-only audit before any edit).
- Request says **"add feature X"** with no existing plan or GDD -> run a brief `studio-game-design` check (pillar fit + exploit risk) and `studio-game-planning` 6-field task spec before coding.
- Request says **"create 3D models / characters / props / environment assets"** -> route to `studio-3d-asset-pipeline` (bootstraps `Dizhuen/blender-dev-studio`, runs visual inspect loop, imports verified `.glb` into `godot/assets/models/`).
- Request says **"just make it feel better"** -> stack `studio-game-feel` + `game-feel` + `godot-animation` + `godot-audio` (no gameplay rule changes unless explicitly requested).
- Request says **"ship / export / publish"** -> require a passing `studio-critic-review` P0 check before invoking `godot-export` + `itch-publish` / `steam-publish`.
