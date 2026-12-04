class_name NutrientDef
extends RefCounted
## Static definition of one nutrient, loaded from data/nutrients.json.
## Immutable after loading. Holds no per-villager state.

var id: String = ""
var display_name: String = ""
var unit: String = ""
## Adult reference intake per day (RDA), in `unit`. Used for display and tests.
var reference_daily_intake: float = 0.0
## Saturation cap for the body store, in `unit`.
var store_max: float = 0.0
## Store a new villager starts with, in `unit`.
var store_initial: float = 0.0
## Fraction of the current store lost per simulated day (first-order loss).
var daily_loss_fraction: float = 0.0
var todo_verify: Array[String] = []


static func from_dict(d: Dictionary) -> NutrientDef:
	var n := NutrientDef.new()
	n.id = str(d.get("id", ""))
	n.display_name = str(d.get("display_name", n.id))
	n.unit = str(d.get("unit", ""))
	n.reference_daily_intake = float(d.get("reference_daily_intake", 0.0))
	n.store_max = float(d.get("store_max", 0.0))
	n.store_initial = float(d.get("store_initial", 0.0))
	n.daily_loss_fraction = float(d.get("daily_loss_fraction", 0.0))
	n.todo_verify = DataUtil.to_string_array(d.get("todo_verify", []))
	return n


## Returns a list of human-readable problems; empty means valid.
func validate() -> Array[String]:
	var errors: Array[String] = []
	if id.is_empty():
		errors.append("nutrient has no id")
	if store_max <= 0.0:
		errors.append("nutrient '%s': store_max must be > 0" % id)
	if store_initial < 0.0 or store_initial > store_max:
		errors.append("nutrient '%s': store_initial must be within 0..store_max" % id)
	if daily_loss_fraction < 0.0 or daily_loss_fraction >= 1.0:
		errors.append("nutrient '%s': daily_loss_fraction must be within 0..<1" % id)
	return errors
