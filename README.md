# Larder of the Gods

[![tests](https://github.com/Tadpole8809/larder-of-the-gods/actions/workflows/tests.yml/badge.svg)](https://github.com/Tadpole8809/larder-of-the-gods/actions/workflows/tests.yml)

**Larder of the Gods is a nutrition-education game**, not to be confused with similarly named titles. You guide a small tribe of villagers in a god-game in the spirit of Populous and Black & White, and learn which foods supply which nutrients and what happens when villagers go without them.

> **This is a game, not medical advice.** Nutrient values come from USDA FoodData Central and the NIH Office of Dietary Supplements, but the simulation simplifies real physiology to make it playable (every simplification is listed in [docs/SIMPLIFICATIONS.md](docs/SIMPLIFICATIONS.md)). Talk to a qualified health professional about your own diet.

## What it is

- A god-game where your villagers' health depends on what they eat.
- Built on real food-composition data, with each data source cited.
- Currently a **headless simulation prototype**: one villager, three nutrients (vitamin C, thiamin, vitamin A), five foods and one deficiency disease (scurvy). There are no graphics yet.

Built with Godot 4.7 and statically typed GDScript.

## Screenshots

_Placeholder: a GIF of the flat-screen prototype will go here._

The current output is a text report:

```
 day | vit C (mg) | store (| = threshold)                    | scurvy
  60 |      281.9 | ######|................................. | no
     >>> day 64: Ana: scurvy:onset
     >>> day 75: oranges and potatoes added to the menu
     >>> day 82: Ana: scurvy:recovered
 100 |     1228.3 | ######|##################............... | no
```

## How to run

Requires [Godot 4.7.x](https://godotengine.org/download) with the `godot` command on your PATH. These commands use the console build. On Windows, either point `godot` at `Godot_v4.7.x-stable_win64_console.exe` or call that file directly.

Run these from the project folder:

```sh
# First time only: import the project (builds Godot's class cache)
godot --headless --import

# Run all tests
godot --headless -s addons/gut/gut_cmdln.gd

# Run the 100-day vitamin C / scurvy report
godot --headless -s res://tools/sim_report.gd
```

The test command exits with code 0 when all tests pass and 1 otherwise. CI runs the same commands on every push (see `.github/workflows/tests.yml`).

## How it works

- **The simulation is plain GDScript classes with no scenes** (`src/sim/`). They run headless and are unit-tested. Scenes and UI will be a thin layer on top. See [ARCHITECTURE.md](ARCHITECTURE.md).
- **Data drives the simulation.** Nutrients, foods and deficiency conditions live in `data/*.json` (schema in [docs/DATA_SCHEMA.md](docs/DATA_SCHEMA.md), sources in [docs/SOURCES.md](docs/SOURCES.md)).
- **One tick is one day.** Each day a villager:
  1. eats their menu, which raises nutrient stores up to a cap;
  2. loses a fixed fraction of each store;
  3. has each deficiency condition checked. Scurvy starts after the vitamin C store spends 7 days in a row below 300 mg, and clears after 7 days in a row above it.

## What I learned

_Stub: to be written as the project grows._

## License

Code: [MIT](LICENSE). Third-party assets and libraries are listed in [ASSETS.md](ASSETS.md).
