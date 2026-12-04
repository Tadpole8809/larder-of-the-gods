class_name NutritionDB
extends RefCounted
## Holds all nutrient, food and condition definitions.
## Load from the JSON files with `load_default()` or build from Dictionaries
## with `from_dicts()` (handy in tests).

const DEFAULT_NUTRIENTS_PATH := "res://data/nutrients.json"
const DEFAULT_FOODS_PATH := "res://data/foods.json"
const DEFAULT_CONDITIONS_PATH := "res://data/conditions.json"

var nutrients: Dictionary[String, NutrientDef] = {}
var foods: Dictionary[String, FoodDef] = {}
var conditions: Dictionary[String, ConditionDef] = {}
## Validation problems found while loading. Empty means the data is consistent.
var errors: Array[String] = []


static func load_default() -> NutritionDB:
	return load_files(DEFAULT_NUTRIENTS_PATH, DEFAULT_FOODS_PATH, DEFAULT_CONDITIONS_PATH)


static func load_files(nutrients_path: String, foods_path: String, conditions_path: String) -> NutritionDB:
	return from_dicts(
		DataUtil.load_json_dict(nutrients_path),
		DataUtil.load_json_dict(foods_path),
		DataUtil.load_json_dict(conditions_path))


static func from_dicts(nutrients_doc: Dictionary, foods_doc: Dictionary, conditions_doc: Dictionary) -> NutritionDB:
	var db := NutritionDB.new()
	for entry: Variant in nutrients_doc.get("nutrients", []):
		if entry is Dictionary:
			var n := NutrientDef.from_dict(entry as Dictionary)
			db._add_unique(db.nutrients, n.id, n, "nutrient")
	var known := db.nutrient_ids()
	for n: NutrientDef in db.nutrients.values():
		db.errors.append_array(n.validate())
	for entry: Variant in foods_doc.get("foods", []):
		if entry is Dictionary:
			var f := FoodDef.from_dict(entry as Dictionary)
			db._add_unique(db.foods, f.id, f, "food")
			db.errors.append_array(f.validate(known))
	for entry: Variant in conditions_doc.get("conditions", []):
		if entry is Dictionary:
			var c := ConditionDef.from_dict(entry as Dictionary)
			db._add_unique(db.conditions, c.id, c, "condition")
			db.errors.append_array(c.validate(known))
	return db


func is_valid() -> bool:
	return errors.is_empty()


func nutrient_ids() -> Array[String]:
	var ids: Array[String] = []
	ids.assign(nutrients.keys())
	return ids


func get_food(food_id: String) -> FoodDef:
	return foods.get(food_id) as FoodDef


## Every value marked TODO-VERIFY in the data, as "kind:id.field" strings.
func todo_verify_list() -> Array[String]:
	var out: Array[String] = []
	for n: NutrientDef in nutrients.values():
		for field: String in n.todo_verify:
			out.append("nutrient:%s.%s" % [n.id, field])
	for f: FoodDef in foods.values():
		for field: String in f.todo_verify:
			out.append("food:%s.%s" % [f.id, field])
	for c: ConditionDef in conditions.values():
		for field: String in c.todo_verify:
			out.append("condition:%s.%s" % [c.id, field])
	return out


func _add_unique(target: Dictionary, key: String, value: RefCounted, kind: String) -> void:
	if target.has(key):
		errors.append("duplicate %s id '%s'" % [kind, key])
		return
	target[key] = value
