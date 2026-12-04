# Architecture

## Simulation vs. presentation

```
data/*.json  ──►  NutritionDB  ──►  Simulation ──► Villager ──► ConditionState
                  (definitions)     (day loop)     (stores)     (scurvy clock)
                                         ▲
                                         │ reads state / calls step()
                              scenes/, UI, input (future, thin layer)
```

- **`src/sim/`**: all game rules. Every class `extends RefCounted`, with no `Node`, no scene tree, no rendering and no input. This makes the rules testable headlessly in milliseconds and lets the same code drive flat-screen, web and (later) VR front ends.
- **`scenes/`**: presentation only. Scenes read simulation state and send player intent (via the input actions `select`, `grab`, `place`) as calls into the simulation. Scenes never hold game rules.
- **`data/`**: definitions (nutrients, foods, conditions) as JSON. Changing a value never requires a code change.
- **`tools/`**: headless scripts (`extends SceneTree`) for reports and debugging.
- **`tests/`**: GUT unit tests against `src/sim/`.

## Key types

| Class | Role |
|---|---|
| `NutrientDef`, `FoodDef`, `ConditionDef` | Immutable definitions parsed from JSON, each with `validate()`. |
| `NutritionDB` | Loads and validates all definitions, and lists TODO-VERIFY flags. |
| `Villager` | Per-villager nutrient stores and condition states. Provides `eat()` and `end_day()`. |
| `ConditionState` | Consecutive-day counters for one condition's onset and recovery. |
| `Simulation` | Fixed-step day loop over villagers and their menus. Holds a seeded RNG for future randomness. |

## Decisions

- **Fixed daily tick.** Deficiency diseases develop over weeks, so finer ticks add cost without teaching anything. Rendering can interpolate between days later.
- **First-order depletion (lose a fraction of the store per day).** It matches how vitamin C turnover is described in the literature, and gives a steady state of intake ÷ loss fraction, which is easy to reason about and test.
- **Conditions are data, not code.** A deficiency is "nutrient X below threshold for N days". Adding beriberi later is a JSON entry, not a new class.
