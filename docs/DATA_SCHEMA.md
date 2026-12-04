# Data schema

All game data lives in `data/` as JSON. Each file has a top-level `schema_version` (currently `1`) and one array. The loader (`src/sim/nutrition_db.gd`) validates everything and reports problems in `NutritionDB.errors`. `tests/unit/test_data_loading.gd` fails if the real data has any errors.

Fields common to every entry:

| Field | Type | Meaning |
|---|---|---|
| `id` | string | Unique snake_case id. Other entries refer to it. |
| `display_name` | string | Player-facing name. |
| `sources` | string[] | Keys into [SOURCES.md](SOURCES.md). |
| `todo_verify` | string[] | Names of fields in this entry that are **not yet verified** against a source. |
| `notes` | string | Free text for humans. Ignored by the loader. |

## `nutrients.json` → `nutrients[]`

| Field | Type | Unit | Meaning |
|---|---|---|---|
| `unit` | string | | Unit for all amounts of this nutrient (`kcal`, `g`, `mg`, `mcg RAE`, `mcg DFE`). |
| `daily_target` | number > 0 | unit/day | Reference adult target (DRI; the higher of the men's and women's values, 19–50). Rolling intake is compared against it. |
| `exclude_from_source_rule` | bool, optional | | `true` for energy: it is not judged by the good/excellent source rule. |
| `store` | object, optional | | Present only for nutrients with a modeled body store (currently vitamin C). |
| `store.max` | number | unit | Most the body store can hold. Extra intake is discarded. |
| `store.initial` | number | unit | Store level of a new villager. |
| `store.daily_loss_fraction` | number 0–<1 | 1/day | Fraction of the current store lost each day. |

## `groups.json` → `groups[]`

| Field | Type | Meaning |
|---|---|---|
| `id`, `display_name` | string | A food group (Grains, Legumes, Nuts and seeds, Vegetables, Fruits, Animal foods). What a group supplies is computed from its foods, never stored. |

## `foods.json` → `foods[]`

| Field | Type | Meaning |
|---|---|---|
| `group_id` | string | The food's group (must exist in `groups.json`). |
| `portion_g` | number | Grams in one game portion (one eat action). |
| `portion_description` | string | Household measure for the portion, e.g. "1 medium". |
| `fdc_id` | int | USDA FoodData Central id the values come from. |
| `fdc_description` | string | Exact FDC food description, for checking. |
| `per_100g` | object | `nutrient_id → amount per 100 g`, in that nutrient's unit. A missing nutrient counts as 0. |

## `sources.json` → `sources[]`

| Field | Type | Meaning |
|---|---|---|
| `food_id` | string | The food this source produces (must exist in `foods.json`). |
| `portions_per_day` | int ≥ 1 | Portions added to the larder each day. Game tuning (SIMPLIFICATIONS S13). |

## `conditions.json` → `conditions[]`

| Field | Type | Meaning |
|---|---|---|
| `nutrient_id` | string | Nutrient whose body store is watched. It must have a `store`. |
| `threshold` | number | Store level (nutrient unit) below which the deficiency clock runs. |
| `onset_days` | int ≥ 1 | Consecutive days below `threshold` before the condition starts. |
| `recovery_days` | int ≥ 1 | Consecutive days at or above `threshold` before an active condition clears. |
| `description` | string | Short, factual player-facing description. |

## `scenarios.json` → `scenarios[]`

Named starting setups used by tests and the text report. Not nutrition data.

| Field | Type | Meaning |
|---|---|---|
| `id`, `display_name` | string | Scenario name. |
| `villagers` | int | Number of villagers. |
| `source_ids` | string[] | Sources placed in the larder, in slot order (max 6; repeats allowed). |
