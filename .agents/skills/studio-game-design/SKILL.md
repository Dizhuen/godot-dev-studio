---
name: studio-game-design
description: Pre-production game design gate for Godot 4.8 projects. Produces <=3 falsifiable pillars with tie-breakers, 3-tier core loop, MDA derivation, quantified TTK/DPS/EHP/economy/XP math, 4-step isolation onboarding, and degenerate strategy checks. Chains to game-docs and studio-game-planning.
---

# Studio Game Design (Pre-Production Gate)

Do **not** duplicate generic document formatting or pitch boilerplate — delegate layout and repository documentation structure to `game-docs` **after** locking every falsifiable design decision below.

## 1. Falsifiable Design Pillars (Max 3)

Define at most **3** pillars. Every pillar must have concrete **In**, **Out**, and **Tie-Breaker** rules so an agent can reject a feature objectively.

| Pillar | Player Promise (1 sentence) | In Scope (Must build) | Out of Scope (Reject) | Tie-Breaker Rule |
|---|---|---|---|---|
| P1 | e.g., Readable tactical risk | Telegraphed attacks >= 0.4s | Off-screen instant hits | If clarity conflicts with visual noise, clarity wins. |
| P2 | ... | ... | ... | ... |
| P3 | ... | ... | ... | ... |

**Pass check:** If removing a pillar would not change a single concrete decision, delete or rewrite it.

## 2. Three-Tier Core Loop

Specify exact actions, durations, resources, and failure states for each tier:

- **Micro (1–10s):** Input -> Action -> Feedback -> State Delta (e.g., dodge -> i-frames -> hitstop/SFX -> stamina -25).
- **Meso (1–5m):** Objective -> Tension -> Reward / Reset (e.g., clear room -> choose 1 of 3 relics -> risk next room or bank).
- **Macro (15–120m+):** Progression -> Meta Choice -> Retention Hook (e.g., unlock loadout/biome -> attempt higher heat tier).

**Pass check:** Every Micro action must feed a Meso resource/decision, and every Meso outcome must visibly alter Macro state.

## 3. MDA Derivation (Work Backwards)

1. **Aesthetics (Target Emotions, max 3):** e.g., *Challenge, Tension, Discovery*.
2. **Dynamics (Emergent Behaviors):** What the player *actually does* during play (e.g., "baits lunge attacks near hazards to save ammo").
3. **Mechanics (Exact Rules & Knobs):** Parameters exposed in Godot `@export` / `.tres` `Resource` files (cooldowns, multipliers, knockback, spawn weights).

**Pass check:** Delete any mechanic that cannot trace upward to at least one stated Dynamic and Aesthetic.

## 4. Quantified Balance Math (No Vibes)

Fill every row that applies to the genre (mark N/A with reason if inapplicable). Use explicit units (`s`, `HP`, `dmg/s`, `gold/min`).

- **Combat Baseline (if applicable):**
  - `DPS = (Damage_per_hit * Hits_per_cycle) / Cycle_time_s` (include reload/windup/recovery).
  - `TTK = Enemy_EHP / Player_DPS` (target bands: trash `0.5–2.5s`, elite `4–10s`, boss `45–180s` unless genre overrides).
  - `EHP = HP / (1 - Damage_Reduction)` (cap `Damage_Reduction` strictly `< 0.85` to prevent immortality math).
  - `Player_Hits_to_Die = Player_EHP / Enemy_Hit_Damage` (state recovery window).
- **Economy Faucet / Sink Balance:**
  - List every **Faucet** (`source`, `rate/min`, `variance`) and every **Sink** (`cost`, `scaling formula`, `repeatable?`).
  - Verify net ratio: `Expected_Sink_Demand / Expected_Faucet_Supply` stays within `0.85–1.30` during active progression (prevent dead currency or softlocked poverty).
- **Progression / XP Curve:**
  - Exact formula (e.g., `xp_to_next(lvl) = round(100 * lvl^1.45)`), level 1 -> 2 time, level 5 -> 6 time, and total time to max/credit roll.
- **Sanity Check Rule:** Verify zero divide-by-zero, unbounded exponential runaway, or negative cost/damage paths. Store constants in typed Godot `Resource` (`.tres`) files (see `godot-resources`).

## 5. Four-Step Isolation Onboarding

Teach every core verb without walls of text (<= 12 words per UI prompt, control agency <= 5s from Play):

1. **Safe Intro:** First encounter with the verb cannot kill or permanently punish the player.
2. **Telegraph:** Visual/audio cue clearly shows *what* acts and *where* (no text paragraph required).
3. **Unassisted Test:** Player must execute the verb once to advance; no auto-aim or forced bypass.
4. **Twist / Combine:** Combine the verb with a previously learned verb or hazard under real pressure.

## 6. Degenerate Strategy & Exploit Audit

Before locking the GDD, test each failure mode and state the counter-mechanic:

- [ ] **Single-button / Dominant Build:** Is one weapon/skill strictly better in all contexts (`DPS` + safety + cost)?
- [ ] **AFK / Stalling / Turtle:** Can the player wait out timers or regenerate infinitely to trivialize danger?
- [ ] **Kiting / Geometry Cheese:** Can enemies be trapped behind corners or pushed outside arenas?
- [ ] **Economy / Infinite Loop:** Can any buy/sell, craft/salvage, or retry loop generate net-positive resources?
- [ ] **Optimal Unfun Path:** Is the highest-reward play style slower or more tedious than the fun path?

## 7. Handoff Contract

1. Output the locked spec concisely (pillars, 3-tier loop, MDA table, math sheet, onboarding table, exploit mitigations).
2. Chain to **`game-docs`** if formatting into repo documentation (`docs/GDD.md`, pitch sheet, ADR).
3. Chain to **`studio-game-planning`** to convert top risks and the M1 vertical slice into a Risk Score matrix, Cut List, and atomic 6-field tasks.
