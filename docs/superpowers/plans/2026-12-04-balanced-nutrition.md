# Balanced Nutrition Slice Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the single-villager, menu-driven deficiency sim with a larder-driven tribe sim. It tracks 8 nutrients across 6 food groups, puts each nutrient in a band, and produces a weekly report that names what's short and which groups supply it.

**Architecture:** All rules stay in `src/sim/` as `RefCounted` classes with no Nodes. Data lives in `data/*.json`. Nutrient status comes from a rolling 7-day intake average. Vitamin C additionally keeps its body store for scurvy. A `Larder` of up to 6 sources produces daily stock. A static eating rule distributes the stock, and a `TribeReport` (data) plus `ReportText` (formatter) turns villager state into feedback.

**Tech Stack:** Godot 4.7.2, statically typed GDScript, GUT 9.7.1, GitHub Actions.

**Spec:** `docs/superpowers/specs/2026-12-04-balanced-nutrition-design.md`

## Global Constraints

- Static typing everywhere. `untyped_declaration` is an error. No `Node` or scene dependency anywhere under `src/sim/`.
- Randomness only through `Simulation.rng` (a seeded `RandomNumberGenerator`), passed explicitly to anything that needs it.
- Food values come from USDA FDC (SR Legacy or Foundation), and each food records its `fdc_id`. Targets come from NASEM DRIs / NIH ODS. Any value not confirmed against a source has its field name in that entry's `todo_verify`.
- Daily targets (reference adult): energy 2,400 kcal; protein 56 g; fiber 38 g; vitamin C 90 mg; vitamin A 900 mcg RAE; folate 400 mcg DFE; iron 18 mg; calcium 1,000 mg.
- Bands on the 7-day average ÷ target: Enough ≥ 1.00, Getting by 0.70–<1.00, Low < 0.70.
- Source rule (21 CFR 101.54 percentages applied to our targets): per portion ≥ 20% is excellent, 10–<20% is good. Energy is excluded.
- Larder: 6 slots. Leftover stock is discarded at the end of each day.
- Player text never contains "bad", "junk", "unhealthy", "cheat" or "clean", never suggests removing a food, and never mentions weight or body size. Energy is framed as fuel for work and daily life.
- Small commits, one logical change each, ending with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Test command (Git Bash): `G=/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe; $G --headless --import >/dev/null 2>&1; $G --headless -s addons/gut/gut_cmdln.gd`. Pass means `---- All tests passed! ----` and exit code 0. To run one file, add `-gtest=res://tests/unit/<file>.gd`. Re-run `--import` after adding any new `class_name` script.

## Review Focus

1. **Empty larder (no sources):** every villager eats nothing, energy is Low, and the report gives a "not enough food" finding with no crash. Test in Task 5 (`test_empty_larder_feeds_nobody`) and Task 6 (`test_empty_larder_reports_not_enough_food`).
2. **First week (fewer than 7 recorded days) and day zero:** the average covers recorded days only. With no history the average is 0, so the band is Low and vitality 0, with no division by zero. Test in Task 3 (`test_no_history_is_low_not_error`, `test_average_uses_recorded_days_only`).
3. **Zero villagers:** `step()` runs and the weekly report has zero counts and no findings. Test in Task 6 (`test_report_with_no_villagers`).
4. **Bad target data (`daily_target` ≤ 0) or a condition pointing at a nutrient with no store:** the loader reports a validation error instead of dividing by zero later. Test in Task 1 (`test_zero_target_is_reported`, `test_condition_on_storeless_nutrient_is_reported`).
5. **Seventh source, or the same source twice:** the 7th `add_source` returns false and changes nothing. Two identical sources sum their stock. Test in Task 5 (`test_seventh_source_rejected`, `test_duplicate_sources_sum`).

---

### Task 1: Data model v2 (groups, targets, optional stores, sources)

Reshapes definitions and the loader, and migrates the existing data and tests to the new shape **using the current values** (real values come in Task 2).

**Files:**
- Create: `src/sim/group_def.gd`, `src/sim/source_def.gd`, `data/groups.json`, `data/sources.json`
- Modify: `src/sim/nutrient_def.gd`, `src/sim/food_def.gd`, `src/sim/condition_def.gd` (validate), `src/sim/nutrition_db.gd`, `src/sim/villager.gd` (stores only for nutrients with a store), `data/nutrients.json`, `data/foods.json`, `tests/fixtures.gd`, `tests/unit/test_data_loading.gd`, `tests/unit/test_depletion.gd`, `docs/DATA_SCHEMA.md`

**Interfaces:**
- Produces:
  - `NutrientDef`: `id`, `display_name`, `unit: String`, `daily_target: float`, `has_store: bool`, `store_max: float`, `store_initial: float`, `daily_loss_fraction: float`, `exclude_from_source_rule: bool`, `todo_verify: Array[String]`.
    - JSON shape: `"daily_target"`, optional `"exclude_from_source_rule": true`, and optional `"store": {"max", "initial", "daily_loss_fraction"}`. `has_store` is true if and only if `"store"` is present.
    - `reference_daily_intake` is removed.
  - `GroupDef`: `id`, `display_name`, `todo_verify`; `static func from_dict(d: Dictionary) -> GroupDef`; `func validate() -> Array[String]`.
  - `FoodDef`: adds `group_id: String` and `portion_description: String`. Its `validate` takes `known_groups: Array[String]` as a second argument.
  - `SourceDef`: `id`, `display_name`, `food_id: String`, `portions_per_day: int`, `todo_verify`; `from_dict`; `validate(known_foods: Array[String]) -> Array[String]`.
  - `NutritionDB`: adds `groups: Dictionary[String, GroupDef]`, `sources: Dictionary[String, SourceDef]`, `func group_ids() -> Array[String]`, `func food_ids() -> Array[String]`, and `func foods_in_group(group_id: String) -> Array[FoodDef]` (sorted by id).
    - New signatures: `static func from_dicts(nutrients_doc, groups_doc, foods_doc, sources_doc, conditions_doc) -> NutritionDB` and `load_files(...)` with the same five paths. Default paths are `res://data/{nutrients,groups,foods,sources,conditions}.json`.
  - `Villager.stores` contains only nutrients with `has_store == true`.
  - `TestFixtures.db()` returns the new shape:
    - nutrients:
      - `vitamin_c`: store 2000/1000/0.1, target 90
      - `protein`: no store, target 50
      - `energy`: no store, target 2000, `exclude_from_source_rule`
    - groups: `fruit_group`, `grain_group`, `legume_group`
    - foods:
      - `fruit`: fruit_group, 100 g, vitamin_c 50, energy 50
      - `big_fruit`: fruit_group, 200 g, vitamin_c 50, energy 50
      - `grain`: grain_group, 100 g, energy 400, protein 4
      - `bean`: legume_group, 100 g, protein 9, energy 120
    - sources: `fruit_tree` (fruit, 10), `grain_field` (grain, 10), `bean_plot` (bean, 10)
    - scurvy condition as before (threshold 300, onset 3, recovery 2)

- [ ] **Step 1: Update the tests to the new shape and add the validation tests.** In `test_data_loading.gd`, replace every `from_dicts` call with the five-argument form. Change the "expected content" test to: nutrients 3 (vitamin_c, vitamin_a, energy, migrated as below), groups 6, foods 5, sources 5, and `db.foods["orange"].group_id == "fruits"`. Add:

```gdscript
func test_zero_target_is_reported() -> void:
	var db := NutritionDB.from_dicts({"nutrients": [{"id": "x", "unit": "mg", "daily_target": 0.0}]}, {"groups": []}, {"foods": []}, {"sources": []}, {"conditions": []})
	assert_false(db.is_valid())

func test_condition_on_storeless_nutrient_is_reported() -> void:
	var db := NutritionDB.from_dicts({"nutrients": [{"id": "x", "unit": "mg", "daily_target": 1.0}]}, {"groups": []}, {"foods": []}, {"sources": []}, {"conditions": [{"id": "c", "nutrient_id": "x", "threshold": 1.0}]})
	assert_false(db.is_valid())

func test_food_with_unknown_group_is_reported() -> void   # group_id "nope" -> invalid
func test_source_with_unknown_food_is_reported() -> void  # food_id "nope" -> invalid
func test_storeless_nutrient_has_no_villager_store() -> void:
	var v := Villager.new(TestFixtures.db())
	assert_false(v.stores.has("protein"))
	assert_true(v.stores.has("vitamin_c"))
```

In `test_depletion.gd`, delete `test_zero_loss_nutrient_stays_constant` (thiamin is gone). The other depletion tests are unchanged.

- [ ] **Step 2: Run the tests and confirm they fail.** Expect parse or argument-count errors on `from_dicts`.

- [ ] **Step 3: Implement the defs and loader changes listed in Interfaces.** Validation rules:
  - `daily_target > 0`.
  - If `has_store`: the same store rules as today.
  - A condition's nutrient must exist and have `has_store`.
  - A food's `group_id` must exist.
  - A source's `food_id` must exist, with `portions_per_day ≥ 1`.
  - Groups, foods and sources reject duplicate ids, as today.

  `todo_verify_list()` also covers groups and sources.

- [ ] **Step 4: Migrate the real data to the new schema with existing values.**
  - `nutrients.json`: drop thiamin. vitamin_c gets `daily_target` 90 and the nested `store` (2000 / 1500 / 0.03, keeping `todo_verify` on `store_initial` and `daily_loss_fraction`). vitamin_a gets `daily_target` 900 and no store. Add `energy` (unit `kcal`, target 2400, `exclude_from_source_rule: true`, notes pointing to S9).
  - `groups.json`: `grains`, `legumes`, `nuts_seeds`, `vegetables`, `fruits`, `animal_foods`, with display names Grains, Legumes, Nuts and seeds, Vegetables, Fruits, Animal foods.
  - `foods.json`: add `group_id` to the 5 foods (white_rice: grains, lentils: legumes, carrot and potato: vegetables, orange: fruits), keep `portion_g` 100, `portion_description` "100 g", and remove `thiamin` keys.
  - `sources.json`: one source per food, `portions_per_day` 10, `todo_verify: ["portions_per_day"]`.

- [ ] **Step 5: Update `docs/DATA_SCHEMA.md`.** Document the `daily_target`, `store` and `exclude_from_source_rule` fields, plus the new `groups.json` and `sources.json` tables.

- [ ] **Step 6: Run all tests and expect them to pass.** Run the test command. Expect all tests to pass, including the existing scurvy, eating and depletion tests (Villager behaviour is unchanged for vitamin C).

- [ ] **Step 7: Commit.** Message: "Reshape data model: food groups, daily targets, optional stores, food sources".

---

### Task 2: Real data, 8 nutrients and 14 foods

**Files:**
- Modify: `data/nutrients.json`, `data/foods.json`, `data/sources.json`, `docs/SOURCES.md`, `tests/unit/test_data_loading.gd`

**Interfaces:**
- Consumes: the Task 1 schema.
- Produces:
  - Nutrient ids: `energy`, `protein`, `fiber`, `vitamin_c`, `vitamin_a`, `folate`, `iron`, `calcium`.
  - Food ids and groups:

    | Group | Food ids |
    |---|---|
    | grains | `oats`, `white_rice` |
    | legumes | `lentils`, `chickpeas` |
    | nuts_seeds | `almonds`, `sunflower_seeds` |
    | vegetables | `carrot`, `spinach`, `potato` |
    | fruits | `orange`, `banana` |
    | animal_foods | `eggs`, `milk`, `salmon` |

  - Source ids (one per food): `oat_field`, `rice_paddy`, `lentil_plot`, `chickpea_plot`, `almond_grove`, `sunflower_patch`, `carrot_bed`, `spinach_bed`, `potato_field`, `orange_grove`, `banana_grove`, `henhouse`, `dairy_herd`, `fishing_spot`.

- [ ] **Step 1: Write the failing content tests.**

```gdscript
func test_default_data_has_expected_content() -> void:
	var db := NutritionDB.load_default()
	assert_eq(db.nutrients.size(), 8)
	assert_eq(db.groups.size(), 6)
	assert_eq(db.foods.size(), 14)
	assert_eq(db.sources.size(), 14)
	for f: FoodDef in db.foods.values():
		assert_gt(f.fdc_id, 0, f.id)
		assert_eq(f.per_100g.size(), 8, "%s lists all 8 nutrients" % f.id)

func test_targets_match_spec() -> void:
	var db := NutritionDB.load_default()
	var expected := {"energy": 2400.0, "protein": 56.0, "fiber": 38.0, "vitamin_c": 90.0, "vitamin_a": 900.0, "folate": 400.0, "iron": 18.0, "calcium": 1000.0}
	for id: String in expected:
		assert_almost_eq(db.nutrients[id].daily_target, float(expected[id]), 0.001, id)
```

Keep `test_orange_vitamin_c_matches_usda_value`, but compute the expected value from the orange's new `portion_g`: `53.2 * portion_g / 100`.

- [ ] **Step 2: Run the tests and confirm the counts fail.**

- [ ] **Step 3: Fetch the FDC values.** For each food, take the FDC SR Legacy record that matches the food as eaten:
  - cooked oatmeal (water, unenriched where a choice exists)
  - boiled lentils and chickpeas
  - dry-roasted almonds and sunflower kernels
  - raw carrot
  - boiled spinach
  - baked potato with skin
  - raw orange and banana
  - hard-boiled egg
  - whole milk
  - cooked farmed Atlantic salmon

  Use the FDC API (`https://api.nal.usda.gov/fdc/v1/food/<id>?api_key=DEMO_KEY`). Take the 8 nutrients per 100 g using these FDC fields:
  - Energy (KCAL)
  - Protein
  - "Fiber, total dietary"
  - "Vitamin C, total ascorbic acid"
  - "Vitamin A, RAE"
  - "Folate, DFE"
  - "Iron, Fe"
  - "Calcium, Ca"

  Set `portion_g` and `portion_description` from the record's `foodPortions`, choosing the common household measure (for example "1 medium", "½ cup", "1 oz"). Record `fdc_id` and `fdc_description`. A nutrient missing from the record is entered as 0, with that nutrient id added to `todo_verify`.

- [ ] **Step 4: Check the targets.** Confirm the 8 targets against NIH ODS fact sheets or NASEM DRI tables. FDC's API works directly; ODS pages need a browser. Cite each in `docs/SOURCES.md`. Fiber (AI) and energy (game choice, S9) may stay `todo_verify` if no primary page confirms them. Add a SOURCES row noting how the DGA 2020–2025 (MyPlate) and 2025–2030 editions group foods, as context only.

- [ ] **Step 5: Set source yields.** Set `portions_per_day` to 25 for every source, keeping `todo_verify: ["portions_per_day"]`. Yields are game tuning (S13) and are only revisited in Task 7.

- [ ] **Step 6: Run all tests and expect them to pass.**

- [ ] **Step 7: Commit.** Message: "Expand data to 8 nutrients and 14 foods from USDA FDC with DRI targets".

---

### Task 3: Rolling intake, bands and vitality

**Files:**
- Create: `src/sim/intake_history.gd`, `src/sim/nutrient_band.gd`, `tests/unit/test_intake_bands.gd`
- Modify: `src/sim/villager.gd`

**Interfaces:**
- Consumes: `NutrientDef.daily_target`, `FoodDef.group_id`.
- Produces:
  - `IntakeHistory`:
    - `const WINDOW_DAYS := 7`
    - `func add_day(intake: Dictionary[String, float]) -> void` keeps the last 7 days
    - `func average(nutrient_id: String) -> float` is the mean over recorded days, or 0.0 with none
    - `func recorded_days() -> int`
  - `NutrientBand`:
    - `enum Band { LOW, GETTING_BY, ENOUGH }`
    - `const ENOUGH_RATIO := 1.0`
    - `const GETTING_BY_RATIO := 0.7`
    - `static func for_ratio(ratio: float) -> Band`
    - `static func label(band: Band) -> String` returns "Low", "Getting by" or "Enough"
  - `Villager` additions:
    - `func energy_today() -> float`
    - `func groups_eaten_today() -> Dictionary[String, int]`
    - `func average_intake(nutrient_id: String) -> float`
    - `func band(nutrient_id: String) -> NutrientBand.Band`
    - `func vitality() -> int` (count of ENOUGH across all nutrients)
  - `eat()` adds the portion to today's intake and group count, and to stores as before.
  - `end_day()` pushes today's intake into history and clears today *before* depleting stores and updating conditions.

- [ ] **Step 1: Write the failing tests** in `test_intake_bands.gd` (fixture DB):
  - `test_band_cutoffs`: `for_ratio(1.0)==ENOUGH`, `for_ratio(0.99)==GETTING_BY`, `for_ratio(0.7)==GETTING_BY`, `for_ratio(0.69)==LOW`.
  - `test_no_history_is_low_not_error`: fresh villager, `band("protein")==LOW`, `vitality()==0`.
  - `test_average_uses_recorded_days_only`: eat `bean` ×6 (protein 54) then `end_day()` once, so `average_intake("protein")` is 54 and the band is ENOUGH (target 50).
  - `test_window_is_seven_days`: 7 days of 6 beans, then 7 days of nothing, so the average is 0. After 7 days of 6 beans and 1 day of nothing, the average is 54×6/7.
  - `test_energy_and_groups_today_reset_after_end_day`: eat grain and bean, so `energy_today()==520` and `groups_eaten_today()=={"grain_group":1,"legume_group":1}`. After `end_day()` both are empty or 0.
  - `test_vitality_counts_enough_nutrients`: a day of grain ×5, fruit ×2 and bean ×6 gives energy 2000+100+720 ≥ 2000, protein 20+54 ≥ 50 and vitamin C 100 ≥ 90, so `vitality()==3`.

- [ ] **Step 2: Run the tests and confirm they fail** (unknown classes).

- [ ] **Step 3: Implement the interfaces above.** IntakeHistory is an array of dictionaries, trimmed from the front.

- [ ] **Step 4: Run all tests and expect them to pass.** The existing scurvy and depletion tests must still pass.

- [ ] **Step 5: Commit.** Message: "Track rolling 7-day intake, nutrient bands and vitality per villager".

---

### Task 4: Source rule

**Files:**
- Create: `src/sim/source_rule.gd`, `tests/unit/test_source_rule.gd`

**Interfaces:**
- Consumes: `NutritionDB.foods`, `foods_in_group`, `NutrientDef.exclude_from_source_rule`, `FoodDef.amount_per_portion`.
- Produces: `SourceRule` (static):
  - `enum Level { NONE, GOOD, EXCELLENT }`
  - `const GOOD_RATIO := 0.10`
  - `const EXCELLENT_RATIO := 0.20`
  - `static func level(food: FoodDef, nutrient: NutrientDef) -> Level` returns NONE when the nutrient is excluded
  - `static func is_source(food, nutrient) -> bool` (GOOD or EXCELLENT)
  - `static func foods_supplying(db: NutritionDB, nutrient_id: String) -> Array[String]` (sorted ids)
  - `static func groups_supplying(db: NutritionDB, nutrient_id: String) -> Array[String]` (sorted ids)

- [ ] **Step 1: Write the failing tests.**
  - Fixture: `fruit` gives 50 mg vitamin C against a target of 90, a ratio of 0.556, so EXCELLENT. `grain` gives 0 vitamin C, so NONE. Protein: `bean` gives 9 against 50 (0.18), so GOOD, and `grain` gives 4 (0.08), so NONE. Energy: `grain` is NONE even though it is 400 kcal (excluded).
  - `test_groups_supplying_protein` returns `["legume_group"]` on the fixture.
  - Real-data tests:
    - `test_every_group_supplies_something`: each group has at least one food that is a source of at least one nutrient.
    - `test_no_group_supplies_everything`: no group's foods together cover all 7 non-energy nutrients.
    - `test_every_nutrient_has_a_supplier`: each non-energy nutrient has a non-empty `foods_supplying`.

    If a real-data test fails, report it. Don't change food values to make it pass: change the food choice in Task 2's list, and flag that to Tad.

- [ ] **Step 2: Run the tests and confirm they fail.**

- [ ] **Step 3: Implement `SourceRule`.**

- [ ] **Step 4: Run all tests and expect them to pass.**

- [ ] **Step 5: Commit.** Message: "Add good/excellent source rule (21 CFR 101.54 percentages)".

---

### Task 5: Larder, eating rule and simulation rewiring

**Files:**
- Create: `src/sim/larder.gd`, `src/sim/eating_rule.gd`, `tests/unit/test_larder.gd`, `tests/unit/test_eating_rule.gd`
- Modify: `src/sim/simulation.gd` (remove menus), `tests/unit/test_scurvy.gd`, `tests/unit/test_eating.gd`, `tests/unit/test_depletion.gd` (drive `Villager.eat`/`end_day` directly instead of `set_menu`)

**Interfaces:**
- Consumes: `SourceDef`, `Villager.energy_today()`, `groups_eaten_today()`, `eat()`, `end_day()`.
- Produces:
  - `Larder`:
    - `const SLOT_COUNT := 6`
    - `var slots: Array[SourceDef]`
    - `func add_source(source: SourceDef) -> bool` (false when full)
    - `func produce_day() -> Dictionary[String, int]` (food_id → portions, summed)
    - `func food_ids() -> Array[String]` (unique, sorted)
  - `EatingRule`: `static func feed(villagers: Array[Villager], stock: Dictionary[String, int], db: NutritionDB, rng: RandomNumberGenerator) -> void` mutates `stock`.
  - `Simulation`:
    - `var larder := Larder.new()`
    - `func add_villager(villager_name: String) -> Villager`
    - `func step() -> Array[String]`: day += 1, produce, feed, then `end_day()` for each villager
    - `func run_days(count: int) -> Array[String]`
    - `set_menu`, `get_menu` and `_menus` are removed.

**Eating rule algorithm** (the spec fixes the behaviour; this pins the order):

```
start = rng.randi_range(0, villagers.size() - 1)   # skip when empty
order = villagers rotated so index `start` is first
hungry = order where v.energy_today() < energy target
while hungry not empty and any stock > 0:
    for v in hungry (copy):
        if no stock left: break
        if v.energy_today() >= target: remove v from hungry; continue
        candidates = in-stock food ids, sorted
        min_count = min over candidates of v.groups_eaten_today().get(food.group_id, 0)
        tied = candidates whose group count == min_count
        food = tied[rng.randi_range(0, tied.size() - 1)]
        v.eat(food); stock[food] -= 1
```

- [ ] **Step 1: Write the failing tests.**
  - `test_larder.gd`:
    - `test_seventh_source_rejected`: 6 adds return true, the 7th returns false, and `slots.size()==6`.
    - `test_duplicate_sources_sum`: two `bean_plot` give `{"bean": 20}`.
    - `test_food_ids_unique_sorted`.
  - `test_eating_rule.gd` (fixture, energy target 2000):
    - `test_stops_at_energy_target`: stock `{"grain": 100}` and one villager, so the villager eats 5 grain (2000 kcal) and stock is 95.
    - `test_prefers_least_eaten_group`: stock `{"grain": 1, "bean": 1, "fruit": 0}` and one villager with a full day of appetite, so `groups_eaten_today()=={"grain_group":1,"legume_group":1}`. Then, with stock `{"grain": 5, "bean": 1}`, check that the second portion of the day is a bean: assert `legume_group` is 1 once at least 2 portions have been eaten.
    - `test_shortage_shares_round_robin`: stock `{"grain": 3}` and 3 villagers, so each eats exactly 1.
    - `test_empty_larder_feeds_nobody`: an empty stock leaves every villager's `energy_today()==0`.
    - `test_same_seed_same_result`: two runs with seed 7 give identical stores and history averages.
  - Migrate `test_scurvy.gd`, `test_eating.gd` and `test_depletion.gd` from `sim.set_menu`/`add_villager(name, menu)` to calling `v.eat(db.get_food(id))` per portion and `v.end_day()` per day.
    - Keep every assertion value. A small local helper `_live_days(v, menu: Array[String], days: int) -> Array[String]` that returns events is fine.
    - Replace `test_simulation_step_advances_day_and_depletes` with one that uses an empty larder: `sim.run_days(3)`, then `sim.day == 3`.

- [ ] **Step 2: Run the tests and confirm they fail.**

- [ ] **Step 3: Implement `Larder`, `EatingRule` and the new `Simulation.step()`.** Stock is a local variable inside `step()`, produced fresh each day and dropped at the end. That is how S11 ("leftovers discarded") is implemented.

- [ ] **Step 4: Run all tests and expect them to pass.**

- [ ] **Step 5: Commit.** Message: "Feed villagers from a 6-slot larder with a variety-seeking eating rule".

---

### Task 6: Weekly tribe report (data + text)

**Files:**
- Create: `src/sim/tribe_report.gd`, `src/sim/report_text.gd`, `tests/unit/test_tribe_report.gd`
- Modify: `src/sim/simulation.gd` (`var reports: Array[TribeReport]`; on `day % 7 == 0`, append `TribeReport.build(...)`)

**Interfaces:**
- Consumes: `Villager.band()`, `Larder.food_ids()`, `SourceRule.*`, `NutritionDB.foods_in_group`.
- Produces:
  - `TribeReport`:
    - `enum Kind { NOT_ENOUGH_FOOD, NONE_IN_LARDER, WRONG_FOOD_IN_GROUP, NEED_MORE }`
    - Inner class `Finding extends RefCounted` with fields: `nutrient_id: String`, `kind: Kind`, `low: int`, `getting_by: int`, `larder_food_ids: Array[String]`, `suggested_food_ids: Array[String]`, `suggested_group_ids: Array[String]`
    - `var week: int`
    - `var villager_count: int`
    - `var findings: Array[Finding]` (nutrient order as in `db.nutrients`)
    - `var enough_for_all: Array[String]`
    - `static func build(week: int, villagers: Array[Villager], larder_food_ids: Array[String], db: NutritionDB) -> TribeReport`
  - `ReportText`: `static func format(report: TribeReport, db: NutritionDB) -> String`

**Finding rule** for each nutrient where at least one villager is LOW or GETTING_BY:
1. If it's energy: NOT_ENOUGH_FOOD.
2. If any larder food is a source: NEED_MORE, where `larder_food_ids` = those foods.
3. If any group that supplies it is present in the larder: WRONG_FOOD_IN_GROUP.
   - `larder_food_ids` = the larder's foods in those groups.
   - `suggested_food_ids` = supplying foods in those groups.
   - `suggested_group_ids` = those groups.
4. Otherwise: NONE_IN_LARDER.
   - `suggested_group_ids` = `groups_supplying`.
   - `suggested_food_ids` = up to 2 supplying foods per group.

**Copy (exact templates):** names come from `display_name`, the nutrient is lower-cased inside sentences, and lists are joined with ", " and " and ".

```
Week {week}
  {Nutrient}: low for {low} of {n}[, getting by for {getting_by}].        (omit a zero part; "getting by for G of N" if low == 0)
    NOT_ENOUGH_FOOD:      The larder doesn't produce enough food for everyone. More food sources would help.
    NONE_IN_LARDER:       {Groups} supply {nutrient} (for example {foods}). Your larder has none of them.
    WRONG_FOOD_IN_GROUP:  Your {group, lower} ({larder foods}) don't supply much {nutrient}. {Suggested foods} do.
    NEED_MORE:            {Larder foods} supply {nutrient}. More portions would help.
  Everyone is getting enough {list}.                                           (only if enough_for_all is non-empty)
```

- [ ] **Step 1: Write the failing tests** (fixture DB plus hand-built villager states via `eat`/`end_day`):
  - `test_report_with_no_villagers`: no findings, `villager_count==0`, and the text contains "Week 1".
  - `test_empty_larder_reports_not_enough_food`: kind NOT_ENOUGH_FOOD for energy.
  - `test_none_in_larder`: the larder has only `grain_field`, villagers eat grain, so vitamin C is NONE_IN_LARDER with `suggested_group_ids==["fruit_group"]`.
  - `test_wrong_food_in_group`: a fixture variant adds a `pear` food in `fruit_group` with 0 vitamin C. A larder with only a pear source gives WRONG_FOOD_IN_GROUP with `larder_food_ids==["pear"]` and `suggested_food_ids==["big_fruit","fruit"]`.
  - `test_need_more`: a larder with `fruit_tree` where villagers ate 1 fruit/day gives NEED_MORE with `larder_food_ids==["fruit"]`.
  - `test_text_never_moralizes`: format every report above. For each of `["bad","junk","unhealthy","cheat","clean","weight"]`, assert that `text.to_lower()` does not contain it.
  - `test_simulation_emits_weekly_reports`: `run_days(14)` gives `reports.size()==2` with weeks 1 and 2.

- [ ] **Step 2: Run the tests and confirm they fail.**

- [ ] **Step 3: Implement `TribeReport.build`, `ReportText.format` and the `Simulation` hook.**

- [ ] **Step 4: Run all tests and expect them to pass.**

- [ ] **Step 5: Commit.** Message: "Add weekly tribe report with group-based feedback".

---

### Task 7: Scenarios, success criteria, report tool and docs

**Files:**
- Create: `data/scenarios.json`, `src/sim/scenario.gd`, `tests/integration/test_success_criteria.gd`
- Modify: `tools/sim_report.gd` (rewrite), `docs/SIMPLIFICATIONS.md`, `docs/DATA_SCHEMA.md`, `README.md`, `ARCHITECTURE.md`, `CLAUDE.md`

**Interfaces:**
- Consumes: everything above.
- Produces:
  - `Scenario`:
    - `static func load_all() -> Dictionary` (id → dict, from `res://data/scenarios.json`)
    - `static func build(db: NutritionDB, scenario: Dictionary, seed_value: int) -> Simulation`, which adds `villagers` villagers named from a fixed list ("Ana", "Bo", "Cai", "Dee", "Eli") and the scenario's `source_ids` to the larder
  - Scenarios:
    - `grains_only`: `oat_field` ×3, `rice_paddy` ×3, 5 villagers
    - `varied`: `oat_field`, `lentil_plot`, `almond_grove`, `spinach_bed`, `orange_grove`, `dairy_herd`, 5 villagers

- [ ] **Step 1: Write the failing integration tests.** All of them run 28 days and read bands from the last state.
  - `test_grains_only_starves_vitamins`: for every villager, energy is ENOUGH and vitamin C, vitamin A and calcium are LOW. The last report has NONE_IN_LARDER findings for those three.
  - `test_varied_covers_most`: every villager has `vitality() >= 7`.
  - `test_bands_independent_of_seed`: for seeds 1–5, `varied` gives identical bands for every villager and nutrient. Repeat for `grains_only`.

- [ ] **Step 2: Run the tests and confirm they fail.**

- [ ] **Step 3: Implement `Scenario` and `data/scenarios.json`.**

- [ ] **Step 4: Run the tests and tune if needed.** If a criterion fails only because of supply, raise `portions_per_day` uniformly (not per food) and note the final value in S13. If it fails on nutrient content (for example varied still Low in something), stop and report it: that is a design question for Tad, not a tuning problem.

- [ ] **Step 5: Rewrite `tools/sim_report.gd`.** For each scenario it runs 28 days with seed 12345 and prints each weekly `ReportText.format`, followed by a per-villager table of the 8 bands on day 28. It keeps the "a game model, not medical advice" header and the TODO-VERIFY list footer.

- [ ] **Step 6: Update the docs.**
  - `SIMPLIFICATIONS.md`:
    - Replace S6 with realistic portions.
    - Rewrite S7: vitamin A and iron have no store yet.
    - Add S8 (own six groups and membership), S9 (2,400 kcal target), S10 (band cut-offs), S11 (no storage), S12 (labeling percentages on our targets) and S13 (yields are tuning).
    - All of these have status Proposed. Mark S5 as deferred to the seasons slice.
  - `CLAUDE.md`: the focus sentence becomes "teach balanced nutrition through food-group variety; deficiencies are consequences". The sim runs a tribe of 5.
  - `README.md`: update the "What it is", "How it works" and sample output sections.
  - `ARCHITECTURE.md`: update the class table and diagram.

- [ ] **Step 7: Run all tests and the report, and expect a pass.** Run the test command, then `$G --headless -s res://tools/sim_report.gd`. Expect all tests to pass and the report to show NONE_IN_LARDER lines for grains_only and mostly "Enough" for varied.

- [ ] **Step 8: Commit and push.** Use two commits: "Add scenarios and success-criteria tests; rewrite sim report", then "Update docs for balanced-nutrition model". Push with `git push`, then check that CI passes with `gh run watch`.
