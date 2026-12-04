class_name SourceRule
extends RefCounted
## Decides whether one portion of a food is a "good" or "excellent" source of a
## nutrient, using the US labeling percentages from 21 CFR 101.54 (10-19% and
## >= 20% of the daily value), applied to our daily targets (SIMPLIFICATIONS S12).
## Nutrients flagged exclude_from_source_rule (energy) are never "supplied".

enum Level { NONE, GOOD, EXCELLENT }

const GOOD_RATIO := 0.10
const EXCELLENT_RATIO := 0.20


static func level(food: FoodDef, nutrient: NutrientDef) -> Level:
	if nutrient.exclude_from_source_rule or nutrient.daily_target <= 0.0:
		return Level.NONE
	var ratio := food.amount_per_portion(nutrient.id) / nutrient.daily_target
	if ratio >= EXCELLENT_RATIO:
		return Level.EXCELLENT
	if ratio >= GOOD_RATIO:
		return Level.GOOD
	return Level.NONE


static func is_source(food: FoodDef, nutrient: NutrientDef) -> bool:
	return level(food, nutrient) != Level.NONE


## Ids of foods that are a good or excellent source of `nutrient_id`, sorted.
static func foods_supplying(db: NutritionDB, nutrient_id: String) -> Array[String]:
	var out: Array[String] = []
	var n: NutrientDef = db.nutrients.get(nutrient_id)
	if n == null:
		return out
	for f: FoodDef in db.foods.values():
		if is_source(f, n):
			out.append(f.id)
	out.sort()
	return out


## Ids of groups with at least one food that supplies `nutrient_id`, sorted.
static func groups_supplying(db: NutritionDB, nutrient_id: String) -> Array[String]:
	var out: Array[String] = []
	for food_id: String in foods_supplying(db, nutrient_id):
		var group_id := db.get_food(food_id).group_id
		if not out.has(group_id):
			out.append(group_id)
	out.sort()
	return out
