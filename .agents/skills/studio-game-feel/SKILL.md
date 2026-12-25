---
name: studio-game-feel
description: Godot 4.8-native game-feel implementation for Dizhuen/godot-dev-studio: Trail3D, Animation.INTERPOLATION_MAKIMA, Control.offset_transform_*, AudioManager 8-channel/bus polish, trauma^2 shake, grayscale readability, and SettingsManager accessibility sliders.
---

# Studio Game Feel (Godot 4.8-Native)

For **engine-agnostic theory** (hitstop timing philosophy, coyote time, jump buffering, anticipation/follow-through), load the vendored `game-feel` skill. Use **this** skill strictly for **Godot 4.8-native mechanics and repo autoload wiring**.

## 1. `Trail3D` (Built-In 4.8 Motion Feedback)
Attach `Trail3D` as a child of moving weapons, projectiles, or wheels — no custom `GPUParticles3D` ribbon rig needed.
- **Alignment:** Use **Billboard** for projectiles/streaks viewed from any angle; use **Local** only for flat ribbons (e.g., tire marks, sword arcs) whose X axis spans the ribbon width (Local trails vanish edge-on).
- **Length mode:** Use duration-based `lifetime` for fading streaks; use `LIMIT_MODE_MAX_LENGTH` for persistent marks that should remain when speed drops to zero.
- **Pitfalls to handle:**
  - Toggling `emitting = true` clears the trail **only** if `emitting` was previously `false`. Set `emitting = false` first (or use a separate `Trail3D` instance per persistent mark).
  - Built-in materials clamp trail color `<= 1.0`; multiply color by an energy value in a custom spatial shader if you want glow/bloom (Forward+/Mobile) with a clean fallback under GL Compatibility.
  - Dark semi-transparent trails read darker under GL Compatibility — tune alpha and brightness under `--rendering-driver opengl3`.
  - Lifetime trails are empty in `--headless` runs; never write headless assertions expecting trail geometry.

## 2. Smooth Non-Overshooting Motion (`INTERPOLATION_MAKIMA`)
Godot 4.8 adds modified Akima interpolation (`Animation.INTERPOLATION_MAKIMA`).
- Prefer `INTERPOLATION_MAKIMA` over cubic interpolation on recoil, UI settle, camera punch, and weapon-swing `Animation` tracks when you want organic curves without distracting overshoot.
- Verify track constants via `python3 tools/docs_search.py class Animation --section enums`.

## 3. UI Juice Without Layout Thrash (`Control.offset_transform_*`)
Animate pop, punch, hover, and button-press feedback with `Control`'s offset transform properties instead of mutating `position`/`scale` inside `Container` layouts:
- Always set `offset_transform_enabled = true` (otherwise all offset properties are ignored).
- Center `offset_transform_pivot` relative to the control's size before scaling/rotating.
- Drive `offset_transform_position` for crisp nudge/recoil offsets without reflowing sibling nodes.
- **Oversampling caveat:** Scale-based oversampling only applies when `offset_transform_visual_only = false`. Leave it `false` for crisp text/icons during zoom-in punches.
- Combine with `Label.resize_font_to_fit = true` (`minimum_font_size` / `maximum_font_size`) for localized popups and damage counters so juice never causes clipped text.

## 4. `AudioManager` Pool & Bus Integration
All feedback sounds must go through `godot/src/autoload/AudioManager`:
- Route gameplay impact/foley SFX to the **`SFX`** bus and hover/click/confirm sounds to the **`UI`** bus so volume sliders in `SettingsManager` remain independent.
- Use `AudioManager.play_sfx(stream, &"SFX", volume_db, pitch_scale)` (backed by its **8-channel pool**) rather than spawning `AudioStreamPlayer` nodes per hit. Jitter `pitch_scale` (`±0.05` to `±0.10`) and cooldown-gate rapid impacts (`0.04–0.07s`) to prevent ear fatigue.
- Use `AudioManager.play_music(stream, fade_duration)` on the **`Music`** bus for state transitions rather than hard-cutting tracks.

## 5. `trauma^2` Camera Shake (Decoupled & Accessibility-Safe)
Store normalized `trauma` in `[0.0, 1.0]` and decay linearly per frame:
```gdscript
var _trauma: float = 0.0
var _trauma_decay: float = 1.8

func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)

func _compute_shake_intensity() -> float:
	var scale: float = float(SettingsManager.get_value("gameplay", "screen_shake_scale", 1.0))
	return (_trauma * _trauma) * scale # Quadratic feel, never linear
```
- Multiply final positional/rotational offsets by `_compute_shake_intensity()` (sampled with smooth noise, not raw frame jitter).
- Never set `Engine.time_scale = 0.0` during hitstop without a real-time (`ignore_time_scale = true`) recovery timer.

## 6. Readability & Accessibility Checklist
- **Grayscale readability pass:** Inspect key gameplay frames in grayscale; player, hazards, pickups, and active UI must remain distinguishable by luminance contrast and silhouette (`60/30/10` color budget), never hue alone.
- **Accessibility sliders wired to `SettingsManager`:**
  - `gameplay/screen_shake_scale` (`0.0`–`1.0`)
  - Hit-flash / reduced-motion toggle
  - Independent `audio/master_volume`, `audio/music_volume`, `audio/sfx_volume`, `audio/ui_volume` bound to `AudioManager`
- **Compatibility parity:** Verify trails, flashes, and UI offset transforms look intentional under GL Compatibility (`opengl3`), not only Forward+.
