# CLAUDE.md: context for future sessions

**Larder of the Gods** is a nutrition-education god-game (Populous / Black & White style) in Godot 4 + GDScript. **Focus: teach balanced nutrition through food-group variety; deficiencies are consequences.** The player shapes the tribe's larder (which food sources it has); villagers eat from it, and feedback says what's short and which food groups supply it. Approved design: `docs/superpowers/specs/2026-12-04-balanced-nutrition-design.md`. Progression: `docs/ROADMAP.md` (difficulty comes from lifting simplifications one layer at a time; next is the flat-screen prototype). It's a **public GitHub portfolio piece** (`Tadpole8809/larder-of-the-gods`), so code quality, tests, docs and a working demo matter as much as the game.

## About Tad
- 20 years in food service (chef, manager, caterer). Studying Applied Nutrition and Health, aiming for food science / R&D. Strong on nutrition, a capable beginner at game dev.
- Finds the Godot editor hard to use, so **do everything possible in code and text files** (scripts, .tscn, .tres, project.godot, JSON).
- When an editor step is unavoidable: give exact numbered steps naming the menu or panel, and say what Tad should see when it worked.
- Be direct, no fluff. Explain architecture choices in 2–3 sentences. State assumptions out loud. Flag scope creep and suggest what to cut.

## Locked decisions (don't change without asking)
- Name "Larder of the Gods", repo slug `larder-of-the-gods`.
- Godot 4 latest stable (currently 4.7.2), GDScript with **static typing everywhere** (`untyped_declaration` is an error in project.godot).
- Dev order: simulation and data model → flat-screen play → VR (OpenXR, Quest 2 streamed from PC) last. Flat-screen is primary; the demo target is a **web build** (hence the GL Compatibility renderer).
- Input: mouse and keyboard only for now, always through the named actions `select` (LMB), `grab` (RMB), `place` (Space), never raw keys or buttons.
- Game logic lives in `src/sim/` as plain `RefCounted` classes with **no Node or scene dependencies**, testable headlessly. Scenes and UI are a thin layer.
- Out of scope for now: graphics beyond placeholders, UI, villager movement, multiple diseases, VR, controller/touch, multiplayer, combat.

## Nutrition content rules
- Base values on USDA FoodData Central and NIH ODS / DRIs. Cite every dataset in `docs/SOURCES.md`.
- **Never guess a value.** If unsure, add the field name to that entry's `todo_verify` array and list it in the session summary.
- Every gameplay simplification gets a numbered entry in `docs/SIMPLIFICATIONS.md` with a status, for Tad to decide.
- Never teach something false. No diet-culture framing, no "good" or "bad" foods, no weight-focused language. Disease scope for v1: deficiency diseases only.
- Player text only ever says "not enough X" and suggests *adding* variety; never "too much", never removing a food. A test enforces banned words in report text.
- Food groups are our own six (grains, legumes, nuts and seeds, vegetables, fruits, animal foods), not a specific guideline edition. Targets come from the DRIs.
- Player-facing text keeps the "game, not medical advice" disclaimer.

## Repo standards
- Small commits, one logical change each. Branch `main`. Never commit secrets, tokens or `.env` files.
- Every feature gets a test. Verify tests actually run and pass before claiming anything works, and show the output.
- Keep `.uid` and `.import` files in git. Ignore `.godot/`.
- Assets: only original, CC0 or clearly licensed ones, tracked in `ASSETS.md`.

## Commands (run from the repo root)
```sh
godot --headless --import                       # once, or after adding class_name scripts
godot --headless -s addons/gut/gut_cmdln.gd     # tests
godot --headless -s res://tools/sim_report.gd   # scenario report: weekly tribe reports + bands
```
On Tad's machine, `godot` is `C:\Tools\Godot\godot.cmd`, which wraps the 4.7.2 console executable. From Git Bash, call `/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe` directly.

## End-of-session ritual
Give a 3–5 line summary: what changed, what's next, and the full TODO-VERIFY list (`NutritionDB.todo_verify_list()`, also printed by the sim report).
