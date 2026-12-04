# Larder of the Gods

[![tests](https://github.com/Tadpole8809/larder-of-the-gods/actions/workflows/tests.yml/badge.svg)](https://github.com/Tadpole8809/larder-of-the-gods/actions/workflows/tests.yml)

**Larder of the Gods is a nutrition-education game**, not to be confused with similarly named titles. You guide a small tribe of villagers in a god-game in the spirit of Populous and Black & White. By choosing what your tribe grows, gathers and raises, you learn which kinds of food supply which nutrients, and why variety across them covers what a body needs.

> **This is a game, not medical advice.** Nutrient values come from USDA FoodData Central and the NIH Office of Dietary Supplements, but the simulation simplifies real physiology to make it playable (every simplification is listed in [docs/SIMPLIFICATIONS.md](docs/SIMPLIFICATIONS.md)). Talk to a qualified health professional about your own diet.

## What it is

- A god-game where your tribe's health depends on the variety in its larder.
- Built on real food-composition data (USDA FoodData Central) and Dietary Reference Intakes, with each source cited.
- Currently a **headless simulation prototype**: a tribe of five, six food groups, 14 foods, eight nutrients (energy, protein, fiber, vitamins C and A, folate, iron, calcium) and one deficiency condition (scurvy). There are no graphics yet.

Built with Godot 4.7 and statically typed GDScript.

## Screenshots

_Placeholder: a GIF of the flat-screen prototype will go here._

The current output is a text report. This is week 4 for a larder of only oats and rice:

```
Week 4
  Fiber: getting by for 5 of 5.
    Oatmeal supplies fiber. Legumes and vegetables also supply it; adding them would help.
  Vitamin C: low for 5 of 5.
    Fruits and vegetables supply vitamin C (for example banana, orange, baked potato and spinach). Your larder has none of them.
  Vitamin A: low for 5 of 5.
    Animal foods and vegetables supply vitamin A (for example milk, carrot and spinach). Your larder has none of them.
  Folate: low for 5 of 5.
    Legumes, nuts and seeds, and vegetables supply folate (for example chickpeas, lentils, sunflower seeds, baked potato and spinach). Your larder has none of them.
  Iron: getting by for 5 of 5.
    Oatmeal supplies iron. Legumes and vegetables also supply it; adding them would help.
  Calcium: low for 5 of 5.
    Animal foods and vegetables supply calcium (for example milk and spinach). Your larder has none of them.
  Everyone is getting enough energy and protein.
```

With one source from each group, every villager gets enough of all eight nutrients.

## How to run

Requires [Godot 4.7.x](https://godotengine.org/download) with the `godot` command on your PATH. These commands use the console build. On Windows, either point `godot` at `Godot_v4.7.x-stable_win64_console.exe` or call that file directly.

Run these from the project folder:

```sh
# First time only: import the project (builds Godot's class cache)
godot --headless --import

# Run all tests
godot --headless -s addons/gut/gut_cmdln.gd

# Run the scenario report (weekly tribe reports for each scenario in data/scenarios.json)
godot --headless -s res://tools/sim_report.gd
```

The test command exits with code 0 when all tests pass and 1 otherwise. CI runs the same commands on every push (see `.github/workflows/tests.yml`).

## How it works

- **The simulation is plain GDScript classes with no scenes** (`src/sim/`). They run headless and are unit-tested. Scenes and UI will be a thin layer on top. See [ARCHITECTURE.md](ARCHITECTURE.md).
- **Data drives the simulation.** Nutrients, foods and deficiency conditions live in `data/*.json` (schema in [docs/DATA_SCHEMA.md](docs/DATA_SCHEMA.md), sources in [docs/SOURCES.md](docs/SOURCES.md)).
- **One tick is one day.** Each day:
  1. the **larder** (up to six food sources, such as an oat field or a dairy herd) produces portions;
  2. villagers take turns drawing portions, each picking the food group they've eaten least of today, until they have enough energy;
  3. each villager's **7-day average intake** of each nutrient is compared with its daily target: **Enough** (100%+), **Getting by** (70–99%) or **Low**.
- **Every week** a tribe report names what's short and which food groups supply it, judged against what's actually in the larder. A food counts as a supplier when one portion gives at least 10% of the daily target (the US food-labeling "good source" rule).
- **Scurvy** is still modeled from a vitamin C body store, as the long-term consequence of a gap.

## Roadmap

The game gets harder by lifting its own simplifications one layer at a time: seasons and storage, then how foods pair for absorption, then body stores, then villagers at different life stages. See [docs/ROADMAP.md](docs/ROADMAP.md).

## What I learned

_Stub: to be written as the project grows._

## License

Code: [MIT](LICENSE). Third-party assets and libraries are listed in [ASSETS.md](ASSETS.md).
