class_name ConditionDef
extends RefCounted
## Static definition of a deficiency condition (e.g. scurvy), loaded from data/conditions.json.
## Onset: the nutrient store stays below `threshold` for `onset_days` days in a row.
## Recovery: while active, the store stays at or above `threshold` for `recovery_days` days in a row.

var id: String = ""
var display_name: String = ""
var nutrient_id: String = ""
## Body-store level (in the nutrient's unit) below which the deficiency clock runs.
var threshold: float = 0.0
var onset_days: int = 1
var recovery_days: int = 1
var description: String = ""
var todo_verify: Array[String] = []


static func from_dict(d: Dictionary) -> ConditionDef:
	var c := ConditionDef.new()
	c.id = str(d.get("id", ""))
	c.display_name = str(d.get("display_name", c.id))
	c.nutrient_id = str(d.get("nutrient_id", ""))
	c.threshold = float(d.get("threshold", 0.0))
	c.onset_days = int(d.get("onset_days", 1))
	c.recovery_days = int(d.get("recovery_days", 1))
	c.description = str(d.get("description", ""))
	c.todo_verify = DataUtil.to_string_array(d.get("todo_verify", []))
	return c


func validate(nutrients: Dictionary[String, NutrientDef]) -> Array[String]:
	var errors: Array[String] = []
	if id.is_empty():
		errors.append("condition has no id")
	var n: NutrientDef = nutrients.get(nutrient_id)
	if n == null:
		errors.append("condition '%s': unknown nutrient '%s'" % [id, nutrient_id])
	elif not n.has_store:
		errors.append("condition '%s': nutrient '%s' has no body store" % [id, nutrient_id])
	if threshold <= 0.0:
		errors.append("condition '%s': threshold must be > 0" % id)
	if onset_days < 1 or recovery_days < 1:
		errors.append("condition '%s': onset_days and recovery_days must be >= 1" % id)
	return errors
