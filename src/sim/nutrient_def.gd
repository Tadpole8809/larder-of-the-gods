class_name NutrientDef
extends RefCounted
## Static definition of one nutrient, loaded from data/nutrients.json.
## Immutable after loading. Holds no per-villager state.
##
## Every nutrient has a daily target (judged against a rolling intake average).
## Nutrients with a "store" object in the data also get a body store that
## depletes daily; deficiency conditions watch that store.

var id: String = ""
var display_name: String = ""
var unit: String = ""
## Reference adult daily target, in `unit`.
var daily_target: float = 0.0
## True when the data defines a body store for this nutrient.
var has_store: bool = false
## Saturation cap for the body store, in `unit`. Only meaningful if has_store.
var store_max: float = 0.0
## Store a new villager starts with, in `unit`. Only meaningful if has_store.
var store_initial: float = 0.0
## Fraction of the current store lost per simulated day (first-order loss).
var daily_loss_fraction: float = 0.0
## Energy is excluded from the good/excellent source rule (spec: "Source rule").
var exclude_from_source_rule: bool = false
var todo_verify: Array[String] = []


static func from_dict(d: Dictionary) -> NutrientDef:
	var n := NutrientDef.new()
	n.id = str(d.get("id", ""))
	n.display_name = str(d.get("display_name", n.id))
	n.unit = str(d.get("unit", ""))
	n.daily_target = float(d.get("daily_target", 0.0))
	n.exclude_from_source_rule = bool(d.get("exclude_from_source_rule", false))
	var store: Variant = d.get("store", null)
	if store is Dictionary:
		var s := store as Dictionary
		n.has_store = true
		n.store_max = float(s.get("max", 0.0))
		n.store_initial = float(s.get("initial", 0.0))
		n.daily_loss_fraction = float(s.get("daily_loss_fraction", 0.0))
	n.todo_verify = DataUtil.to_string_array(d.get("todo_verify", []))
	return n


## Returns a list of human-readable problems; empty means valid.
func validate() -> Array[String]:
	var errors: Array[String] = []
	if id.is_empty():
		errors.append("nutrient has no id")
	if daily_target <= 0.0:
		errors.append("nutrient '%s': daily_target must be > 0" % id)
	if has_store:
		if store_max <= 0.0:
			errors.append("nutrient '%s': store max must be > 0" % id)
		if store_initial < 0.0 or store_initial > store_max:
			errors.append("nutrient '%s': store initial must be within 0..max" % id)
		if daily_loss_fraction < 0.0 or daily_loss_fraction >= 1.0:
			errors.append("nutrient '%s': daily_loss_fraction must be within 0..<1" % id)
	return errors
