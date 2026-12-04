# Architecture

## Simulation vs. presentation

```
data/*.json ──► NutritionDB ──► Scenario ──► Simulation ──────────────► TribeReport ──► ReportText
               (definitions)   (setup)       │ each day:                 (weekly data)   (player text)
                                             │  Larder.produce_day()
                                             │  EatingRule.feed()
                                             │  Villager.end_day()
                                             ▼
                                      Villager: IntakeHistory (7-day), NutrientBand,
                                                vitamin C store, ConditionState (scurvy)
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
| `NutrientDef`, `GroupDef`, `FoodDef`, `SourceDef`, `ConditionDef` | Immutable definitions parsed from JSON, each with `validate()`. |
| `NutritionDB` | Loads and validates all definitions, and lists TODO-VERIFY flags. |
| `Larder` | Up to six food sources; produces the day's stock. |
| `EatingRule` | Shares the stock among villagers: rotating order, least-eaten group first, stop at the energy target. |
| `Villager` | Today's intake, 7-day `IntakeHistory`, bands, vitality, vitamin C store, and condition states. |
| `NutrientBand` | Enough / Getting by / Low cut-offs. |
| `SourceRule` | Good/excellent source test (21 CFR 101.54 percentages on our targets). |
| `TribeReport`, `ReportText` | Weekly findings as data, and their player-facing text. |
| `Scenario` | Builds a `Simulation` from `data/scenarios.json`. |
| `Simulation` | Fixed-step day loop. Holds the seeded RNG; collects weekly reports. |

## Decisions

- **Fixed daily tick.** Deficiency diseases develop over weeks, so finer ticks add cost without teaching anything. Rendering can interpolate between days later.
- **First-order depletion (lose a fraction of the store per day).** It matches how vitamin C turnover is described in the literature, and gives a steady state of intake ÷ loss fraction, which is easy to reason about and test.
- **Rolling intake for every nutrient, stores only where physiology needs them.** Judging a 7-day average teaches "eat a variety over the week". Body stores are modeled only where a condition needs them (vitamin C for scurvy); other stores are not modeled yet (SIMPLIFICATIONS S7).
- **Feedback is computed from data, not hand-written.** Which groups "supply" a nutrient comes from the source rule applied to the food data, so it can't drift from the numbers.
- **Conditions are data, not code.** A deficiency is "nutrient X below threshold for N days". Adding beriberi later is a JSON entry, not a new class.
