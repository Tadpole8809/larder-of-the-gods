class_name FoodDef
extends RefCounted
## Static definition of one food, loaded from data/foods.json.
## Nutrient amounts are stored per 100 g (as USDA FoodData Central reports them)
## and scaled to the game portion when eaten.

var id: String = ""
var display_name: String = ""
var group_id: String = ""
## Household measure for one portion, e.g. "1 medium" (from USDA FDC portion data).
var portion_description: String = ""
## Grams in one game portion (one "eat" action).
var portion_g: float = 100.0
var fdc_id: int = 0
## nutrient id -> amount per 100 g, in that nutrient's unit.
var per_100g: Dictionary[String, float] = {}
var todo_verify: Array[String] = []


static func from_dict(d: Dictionary) -> FoodDef:
	var f := FoodDef.new()
	f.id = str(d.get("id", ""))
	f.display_name = str(d.get("display_name", f.id))
	f.group_id = str(d.get("group_id", ""))
	f.portion_description = str(d.get("portion_description", ""))
	f.portion_g = float(d.get("portion_g", 100.0))
	f.fdc_id = int(d.get("fdc_id", 0))
	var raw: Variant = d.get("per_100g", {})
	if raw is Dictionary:
		var raw_dict := raw as Dictionary
		for key: Variant in raw_dict:
			f.per_100g[str(key)] = float(raw_dict[key])
	f.todo_verify = DataUtil.to_string_array(d.get("todo_verify", []))
	return f


## Amount of `nutrient_id` supplied by one portion. 0.0 if the food has none listed.
func amount_per_portion(nutrient_id: String) -> float:
	return per_100g.get(nutrient_id, 0.0) * portion_g / 100.0


func validate(known_nutrients: Array[String], known_groups: Array[String]) -> Array[String]:
	var errors: Array[String] = []
	if id.is_empty():
		errors.append("food has no id")
	if not known_groups.has(group_id):
		errors.append("food '%s': unknown group '%s'" % [id, group_id])
	if portion_g <= 0.0:
		errors.append("food '%s': portion_g must be > 0" % id)
	for nutrient_id: String in per_100g:
		if not known_nutrients.has(nutrient_id):
			errors.append("food '%s': unknown nutrient '%s'" % [id, nutrient_id])
		if per_100g[nutrient_id] < 0.0:
			errors.append("food '%s': negative amount for '%s'" % [id, nutrient_id])
	return errors
