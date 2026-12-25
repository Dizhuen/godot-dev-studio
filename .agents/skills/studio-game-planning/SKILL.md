---
name: studio-game-planning
description: Risk-first production planning for Godot 4.8 projects. Sequences M0 Risk Prototype -> M1 Vertical Slice -> M2 Alpha -> M3 Beta -> M4 RC, scores risks, enforces a Cut List, writes <=4-file atomic AI-agent tasks, and defines DoD gates chaining with prototype-fast and game-loop.
---

# Studio Game Planning (Risk-First Production)

Order work by **highest uncertainty first**, not by what is easiest or prettiest.

## 1. Milestone Sequence (Hard Exit Gates)

Never jump to the next milestone until the current exit gate is verified in Godot 4.8.

| Milestone | Scope | Explicit Exit Gate | Primary Tooling Chain |
|---|---|---|---|
| **M0 — Risk Prototype** | 1 throwaway scene validating the #1 fun/tech risk (graybox OK) | Risk hypothesis proven or killed; core verb feels playable; zero blocker unknowns | `prototype-fast` + minimal `godot-*` |
| **M1 — Vertical Slice** | 1 complete end-to-end loop (menu -> play -> win/lose -> retry) at target quality bar | Full Micro/Meso taste, representative art/audio/UI, stable target FPS | `game-loop` + `studio-game-feel` + `studio-critic-review` |
| **M2 — Alpha** | Feature-complete (all mechanics, systems, progression, save/load wired) | Zero missing core features; game is winnable start-to-finish; no P0 softlocks | `game-loop` + `studio-godot-quality` |
| **M3 — Beta** | Content-complete (all levels/enemies/items/dialogue/audio integrated) | Balance math verified; onboarding tested; aspect-ratio & input edge cases audited | `studio-critic-review` + `performance-optimization` |
| **M4 — RC (Release Candidate)** | Bugfix & ship only (feature freeze) | Zero P0, zero unaccepted P1, clean scene-based `--headless` tests, verified export artifact | `studio-critic-review` + `godot-export` + `itch-publish`/`steam-publish` |

## 2. Risk Score Matrix

Score every major gameplay, technical, or scope risk before planning M1+:

`Risk Score = Likelihood (1–5) × Impact (1–5)` (max `25`)

| Score Band | Classification | Required Action |
|---|---|---|
| **15–25** | Critical | **Must** schedule as an `M0` throwaway spike via `prototype-fast` before building dependent systems. |
| **8–14** | High | Build a minimal vertical proof in `M1`; define explicit fallback/Cut List option. |
| **1–7** | Low / Medium | Standard `M1–M3` atomic task queue; monitor at milestone gates. |

Columns required: `ID | Risk Description | Category (Fun/Tech/Scope/Art) | L | I | Score | Spike/Mitigation | Kill Trigger`.

## 3. Strict Cut List Discipline

Maintain three explicit buckets:
- **MUST (Core):** Removing it breaks a Design Pillar or prevents a winnable loop.
- **SHOULD (Polish/Depth):** High player value, safe to cut if schedule slips past milestone gate.
- **CUT (Out / Post-Launch):** Explicitly deferred — do **not** implement speculatively.

Rules:
1. **1-in-1-out swap:** Adding a `MUST` item after M1 requires moving an equal-or-larger `MUST` item to `SHOULD`/`CUT` and recording the trade-off.
2. **Kill trigger:** Every M0 spike states upfront what outcome causes a pivot or cut.

## 4. Atomic AI-Agent Task Spec (6 Mandatory Fields, <= 4 Files)

Break every milestone into atomic tasks. If a task touches **> 4 files**, split it before executing.

```yaml
ID: M1-03
Goal: "Add coyote time (0.12s) and jump buffer (0.10s) to player CharacterBody2D"
Files Allowed (<= 4):
  - godot/src/player/player.gd
  - godot/src/player/player_stats.tres
  - godot/tests/test_player_jump.gd
Interfaces/Signals:
  - Emits `jumped(from_coyote: bool)`
  - Preserves existing `landed()` signal signature
Verification Command:
  - python3 tools/check_project.py
  - .godot-bin/godot --headless --path godot res://tests/test_runner.tscn
Rollback/Fail Trigger:
  - Revert if wall-jump regression occurs or test_runner exits != 0 / logs SCRIPT ERROR
```

## 5. Definition of Done (DoD) Gates

A task or milestone is **NOT done** until every applicable gate passes:
- [ ] Only allowed files modified (no drive-by refactors).
- [ ] `python3 tools/check_project.py` exits `0`.
- [ ] Godot 4.8 `--headless --path godot --import --quit` and `res://tests/test_runner.tscn` exit `0` with zero `SCRIPT ERROR` / `ERROR:` lines.
- [ ] Connected to real input/scene flow (no orphan scripts or dead placeholder hooks).
- [ ] Tunables exposed via `@export` or `.tres` `Resource` (no magic numbers buried in logic).
- [ ] For M0 spikes: throwaway findings logged, decision recorded (`KEEP` / `PIVOT` / `KILL`).
- [ ] For M1–M4 gates: `game-loop` playtest-refine pass completed, then `studio-critic-review` audit run and P0/P1 findings resolved.

## 6. Chaining Rules

- **Upstream:** Consume locked pillars, math sheet, and cut boundaries from `studio-game-design`.
- **M0 execution:** Dispatch `prototype-fast` with the exact Risk Score hypothesis and Kill Trigger.
- **M1–M3 execution:** Queue 6-field atomic tasks -> implement with `godot-*` + `studio-godot-quality` + `studio-game-feel` -> iterate via `game-loop` -> audit via `studio-critic-review`.
