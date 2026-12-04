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
| `unit` | string | | Unit for all amounts of this nutrient (`mg`, `mcg RAE`). |
| `reference_daily_intake` | number | unit/day | Adult RDA (the higher of the men's and women's values, 19+). |
| `store_max` | number | unit | Most the body store can hold. Extra intake is discarded. |
| `store_initial` | number | unit | Store level of a new villager. |
| `daily_loss_fraction` | number 0–<1 | 1/day | Fraction of the current store lost each day. |

## `foods.json` → `foods[]`

| Field | Type | Meaning |
|---|---|---|
| `portion_g` | number | Grams in one game portion (one eat action). Currently 100 for all foods. |
| `fdc_id` | int | USDA FoodData Central id the values come from. |
| `fdc_description` | string | Exact FDC food description, for checking. |
| `per_100g` | object | `nutrient_id → amount per 100 g`, in that nutrient's unit. A missing nutrient counts as 0. |

## `conditions.json` → `conditions[]`

| Field | Type | Meaning |
|---|---|---|
| `nutrient_id` | string | Nutrient whose store is watched. |
| `threshold` | number | Store level (nutrient unit) below which the deficiency clock runs. |
| `onset_days` | int ≥ 1 | Consecutive days below `threshold` before the condition starts. |
| `recovery_days` | int ≥ 1 | Consecutive days at or above `threshold` before an active condition clears. |
| `description` | string | Short, factual player-facing description. |
