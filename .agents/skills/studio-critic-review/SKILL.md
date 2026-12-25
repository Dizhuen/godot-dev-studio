---
name: studio-critic-review
description: Adversarial multi-lens QA, design, engineering, and performance audit for Godot 4.8 projects. Applies P0/P1/P2 severity rubric, softlock/progression/aspect-ratio/input checklists, standardized report template, and mandatory fix-and-reverify loop.
---

# Studio Critic Review (Adversarial Multi-Lens Audit)

Assume the build is **broken, exploitable, and unshippable** until fresh evidence proves otherwise. Never approve on code reading alone when a static check, headless test, or benchmark can be executed.

## 1. Severity Rubric

| Severity | Definition | Gate Rule |
|---|---|---|
| **P0 (Blocker)** | Crash, freeze, softlock, progression dead-end, save corruption, parse/runtime error blocking core loop, broken export | **Blocks all milestone gates & release.** Must fix and re-verify immediately. |
| **P1 (Major)** | Broken mechanic, severe balance/exploit flaw, unreadable HUD/telegraph, clipped UI at supported aspect ratios, input edge-case lock, noticeable frame drops | **Blocks M3/M4.** Fix before closing milestone unless explicitly waived with owner sign-off. |
| **P2 (Minor)** | Polish gap, minor audio/visual mismatch, sub-optimal refactor, non-blocking warning, micro-friction | Log to backlog; do not block milestone. |

## 2. Four Adversarial Review Lenses

### Lens A — Game Designer (Fun, Pillars & Math)
- Does the playable build satisfy every stated Design Pillar **and** obey its Tie-Breaker?
- Are Micro (1–10s), Meso (1–5m), and Macro loops actually connected with meaningful risk/reward?
- Check math invariants: actual `TTK`, `DPS`, `EHP`, currency faucet/sink ratio, XP pacing vs target sheet.
- Actively hunt degenerate strategies: single-button spam, AFK stalling, corner/kiting cheese, infinite currency loops, skipping hazards.
- Is the 4-step onboarding readable with zero wall-of-text explanations?

### Lens B — Player / UX (Clarity, Feel & Accessibility)
- **First 60 seconds:** Can a cold player identify objective, controls, danger, and feedback immediately?
- **Signifiers & Contrast:** Do interactive objects, hazards, and pickups stand out from background layers in grayscale?
- **Feedback:** Does every player input give visible/audible confirmation within ~100ms (even if invalid/blocked)?
- **Friction & Recovery:** How fast is retry after death/failure? Are menus reachable by both mouse and keyboard/gamepad?
- **Accessibility floor:** Readable font sizes (`resize_font_to_fit`), colorblind-safe hazard cues (shape/motion + color), bus volume sliders, screen-shake slider.

### Lens C — Godot 4.8 Engineer (Architecture & Hygiene)
- Static typing used across `.gd` scripts; zero untyped hot-path variants where types are known; no removed 4.8 string comments or inner-class self-inheritance.
- Node lifecycle clean: `@onready` / `_ready()` instead of `$Node` in `_init()`; physics in `_physics_process(delta)`.
- Signal hygiene: 4.x `Callable` syntax (`sig.connect(_fn)`), no dangling/double connections, no polling where signals belong.
- Scene & resource integrity: `python3 tools/check_project.py` passes; valid `res://` paths and `uid://` refs; shared `.tres` duplicated when mutated per instance (`duplicate_deep()`).
- Autoload discipline: reuse `EventBus`, `SettingsManager`, `SaveManager`, `AudioManager`, `SceneManager` rather than spawning parallel singletons.

### Lens D — Performance & QA (Runtime, Stability & Saves)
- Run static check + Godot 4.8 headless import + scene-based unit tests (`res://tests/test_runner.tscn`) + Software-GL benchmark (`res://tests/benchmark_runner.tscn`). Record **exact** exit codes, `SCRIPT ERROR`/`ERROR:` counts, and `BENCHMARK_JSON` metrics.
- Hot-path audit: zero per-frame allocations/instantiations in tight loops, `ObjectPool` active, `*_into()` physics queries reused, orphan nodes cleaned (`queue_free()`).
- Rendering/physics hygiene: GL Compatibility legibility, Jolt collision layer/mask sanity, CCD/tunneling checked for fast projectiles.
- Save/load safety: atomic writes via `SaveManager`, schema version present, graceful fallback on missing/corrupt save file.

## 3. Mandatory Edge-Case Checklists

### Softlock & Progression Dead-End Checklist
- [ ] Dying, pausing, or restarting during transitions/cutscenes leaves controls, `Engine.time_scale`, and timers unlocked.
- [ ] Key/ability gating cannot consume or drop a required key/item irreversibly.
- [ ] Falling out of bounds, clipping into terrain, or killing an enemy outside the arena cannot stall wave/room clear triggers.
- [ ] Completing final objective / winning triggers end screen + clean replay reset (no leaked score, HP, timers, or spawned nodes).
- [ ] Zero-resource / zero-ammo state has either a recovery mechanic or a clear fail state.

### Aspect-Ratio & UI Scaling Checklist
- [ ] Checked at `16:9` (1280x720 / 1920x1080), `16:10` (1280x800), `4:3` (1024x768), and `21:9` (2560x1080) where supported.
- [ ] Anchors and Containers used (no brittle hardcoded pixel positions).
- [ ] Safe areas respected; HUD elements never overlap, clip, or go off-screen on window resize.
- [ ] Gameplay camera bounds/FOV do not expose unfinished void or give unfair vision advantages at extreme ratios.

### Input Edge-Case Checklist
- [ ] Simultaneous opposing directions (Left+Right / Up+Down) resolve cleanly (no stuck velocity or NaN normalization).
- [ ] Rapid button spam / double-tap during cooldown, animation lock, or scene load cannot duplicate actions or throw null-ref errors.
- [ ] Focus loss / Alt-Tab clears held keys cleanly (no stuck movement/fire on refocus).
- [ ] Gamepad focus navigation reaches every interactive menu button with visible focus highlight.
- [ ] Escape / Back closes sub-menus cleanly without skipping to quit or locking pause state.

## 4. Exact Report Template

```markdown
## Critic Review — [Project / Milestone / Commit]
- **Godot Version:** 4.8-stable | **Gate Target:** [M0/M1/M2/M3/M4]
- **Headless Check:** `<exact command>` -> exit `<code>` (`<N>` errors, `<N>` warnings)
- **Overall Verdict:** `PASS` | `CONDITIONAL PASS (P1 waived)` | `FAIL (P0/P1 blockers)`

### Summary Counts
- P0: `<n>` | P1: `<n>` | P2: `<n>`

### Findings
| ID | Sev | Lens | Location (`res://path:line` or screen) | Defect & Repro Steps | Concrete Fix | Verification Check |
|---|---|---|---|---|---|---|
| F-01 | P0 | QA | `res://...` | ... | ... | ... |

### Checklists Status
- Softlocks/Dead-ends: `PASS | FAIL | UNVERIFIED (<reason>)`
- Aspect Ratios: `PASS | FAIL | UNVERIFIED (<reason>)`
- Input Edge Cases: `PASS | FAIL | UNVERIFIED (<reason>)`

### Unverified / Gaps
- <Explicitly list anything not runnable in headless/current environment>
```

## 5. Mandatory Fix-and-Reverify Loop

1. **Triage:** Sort findings `P0 -> P1 -> P2`. Refuse to ship or close a milestone while any P0 remains open.
2. **Fix in scope:** Patch only the root cause for each P0/P1 (`<= 4 files/task` discipline from `studio-game-planning`; add targeted regression test in `godot/tests/`).
3. **Re-verify with fresh evidence:** Re-run `python3 tools/check_project.py` + `res://tests/test_runner.tscn` (and `benchmark_runner.tscn` if perf-related) — never mark a finding fixed without fresh output.
4. **Update verdict:** Record `FIXED + VERIFIED (command/output)` per finding ID. If the same P0 resurfaces twice, stop patching symptoms and escalate back to `studio-game-planning` for an architectural task split.
5. **Chaining:** Execute after `game-loop` refinement passes and **before** `godot-export` / `itch-publish` / `steam-publish`.
