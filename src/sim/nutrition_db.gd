class_name NutritionDB
extends RefCounted
## Holds all nutrient, group, food, source and condition definitions.
## Load from the JSON files with `load_default()` or build from Dictionaries
## with `from_dicts()` (handy in tests).

const DEFAULT_NUTRIENTS_PATH := "res://data/nutrients.json"
const DEFAULT_GROUPS_PATH := "res://data/groups.json"
const DEFAULT_FOODS_PATH := "res://data/foods.json"
const DEFAULT_SOURCES_PATH := "res://data/sources.json"
const DEFAULT_CONDITIONS_PATH := "res://data/conditions.json"

var nutrients: Dictionary[String, NutrientDef] = {}
var groups: Dictionary[String, GroupDef] = {}
var foods: Dictionary[String, FoodDef] = {}
var sources: Dictionary[String, SourceDef] = {}
var conditions: Dictionary[String, ConditionDef] = {}
## Validation problems found while loading. Empty means the data is consistent.
var errors: Array[String] = []


static func load_default() -> NutritionDB:
	return load_files(DEFAULT_NUTRIENTS_PATH, DEFAULT_GROUPS_PATH, DEFAULT_FOODS_PATH,
		DEFAULT_SOURCES_PATH, DEFAULT_CONDITIONS_PATH)


static func load_files(nutrients_path: String, groups_path: String, foods_path: String,
		sources_path: String, conditions_path: String) -> NutritionDB:
	return from_dicts(
		DataUtil.load_json_dict(nutrients_path),
		DataUtil.load_json_dict(groups_path),
		DataUtil.load_json_dict(foods_path),
		DataUtil.load_json_dict(sources_path),
		DataUtil.load_json_dict(conditions_path))


static func from_dicts(nutrients_doc: Dictionary, groups_doc: Dictionary, foods_doc: Dictionary,
		sources_doc: Dictionary, conditions_doc: Dictionary) -> NutritionDB:
	var db := NutritionDB.new()
	for entry: Variant in nutrients_doc.get("nutrients", []):
		if entry is Dictionary:
			var n := NutrientDef.from_dict(entry as Dictionary)
			db._add_unique(db.nutrients, n.id, n, "nutrient")
			db.errors.append_array(n.validate())
	for entry: Variant in groups_doc.get("groups", []):
		if entry is Dictionary:
			var g := GroupDef.from_dict(entry as Dictionary)
			db._add_unique(db.groups, g.id, g, "group")
			db.errors.append_array(g.validate())
	var known_nutrients := db.nutrient_ids()
	var known_groups := db.group_ids()
	for entry: Variant in foods_doc.get("foods", []):
		if entry is Dictionary:
			var f := FoodDef.from_dict(entry as Dictionary)
			db._add_unique(db.foods, f.id, f, "food")
			db.errors.append_array(f.validate(known_nutrients, known_groups))
	var known_foods := db.food_ids()
	for entry: Variant in sources_doc.get("sources", []):
		if entry is Dictionary:
			var s := SourceDef.from_dict(entry as Dictionary)
			db._add_unique(db.sources, s.id, s, "source")
			db.errors.append_array(s.validate(known_foods))
	for entry: Variant in conditions_doc.get("conditions", []):
		if entry is Dictionary:
			var c := ConditionDef.from_dict(entry as Dictionary)
			db._add_unique(db.conditions, c.id, c, "condition")
			db.errors.append_array(c.validate(db.nutrients))
	return db


func is_valid() -> bool:
	return errors.is_empty()


func nutrient_ids() -> Array[String]:
	var ids: Array[String] = []
	ids.assign(nutrients.keys())
	return ids


func group_ids() -> Array[String]:
	var ids: Array[String] = []
	ids.assign(groups.keys())
	return ids


func food_ids() -> Array[String]:
	var ids: Array[String] = []
	ids.assign(foods.keys())
	return ids


func get_food(food_id: String) -> FoodDef:
	return foods.get(food_id) as FoodDef


## Foods belonging to `group_id`, sorted by id.
func foods_in_group(group_id: String) -> Array[FoodDef]:
	var out: Array[FoodDef] = []
	for f: FoodDef in foods.values():
		if f.group_id == group_id:
			out.append(f)
	out.sort_custom(func(a: FoodDef, b: FoodDef) -> bool: return a.id < b.id)
	return out


## Every value marked TODO-VERIFY in the data, as "kind:id.field" strings.
func todo_verify_list() -> Array[String]:
	var out: Array[String] = []
	for n: NutrientDef in nutrients.values():
		for field: String in n.todo_verify:
			out.append("nutrient:%s.%s" % [n.id, field])
	for g: GroupDef in groups.values():
		for field: String in g.todo_verify:
			out.append("group:%s.%s" % [g.id, field])
	for f: FoodDef in foods.values():
		for field: String in f.todo_verify:
			out.append("food:%s.%s" % [f.id, field])
	for s: SourceDef in sources.values():
		for field: String in s.todo_verify:
			out.append("source:%s.%s" % [s.id, field])
	for c: ConditionDef in conditions.values():
		for field: String in c.todo_verify:
			out.append("condition:%s.%s" % [c.id, field])
	return out


func _add_unique(target: Dictionary, key: String, value: RefCounted, kind: String) -> void:
	if target.has(key):
		errors.append("duplicate %s id '%s'" % [kind, key])
		return
	target[key] = value
