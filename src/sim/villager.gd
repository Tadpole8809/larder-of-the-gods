class_name Villager
extends RefCounted
## One villager's nutritional state. Pure data + rules, no Nodes.
##
## Daily order (driven by Simulation.step):
##   1. eat() for each portion: adds to today's intake and group counts, and to
##      body stores (capped at store_max) for nutrients that have one.
##   2. end_day(): today's intake goes into the 7-day history and is cleared,
##      every store loses daily_loss_fraction of itself, then every condition is
##      updated against the new store level.

var villager_name: String
var _db: NutritionDB
## nutrient id -> current body store, in that nutrient's unit (only nutrients with has_store).
var stores: Dictionary[String, float] = {}
## condition id -> tracking state.
var conditions: Dictionary[String, ConditionState] = {}
var history := IntakeHistory.new()
var _intake_today: Dictionary[String, float] = {}
var _groups_today: Dictionary[String, int] = {}
var _foods_today: Dictionary[String, int] = {}


func _init(db: NutritionDB, name_: String = "Villager") -> void:
	_db = db
	villager_name = name_
	for n: NutrientDef in db.nutrients.values():
		if n.has_store:
			stores[n.id] = n.store_initial
	for c: ConditionDef in db.conditions.values():
		conditions[c.id] = ConditionState.new(c)


func get_store(nutrient_id: String) -> float:
	return stores.get(nutrient_id, 0.0)


## Eat one portion of `food`. Assumes 100% absorption (see SIMPLIFICATIONS.md).
func eat(food: FoodDef) -> void:
	_groups_today[food.group_id] = _groups_today.get(food.group_id, 0) + 1
	_foods_today[food.id] = _foods_today.get(food.id, 0) + 1
	for nutrient_id: String in food.per_100g:
		_intake_today[nutrient_id] = _intake_today.get(nutrient_id, 0.0) + food.amount_per_portion(nutrient_id)
		var n: NutrientDef = _db.nutrients.get(nutrient_id)
		if n == null or not n.has_store:
			continue
		stores[nutrient_id] = minf(get_store(nutrient_id) + food.amount_per_portion(nutrient_id), n.store_max)


## Apply one day of nutrient loss, then update conditions.
## Returns a list of "condition_id:onset" / "condition_id:recovered" events.
func end_day() -> Array[String]:
	history.add_day(_intake_today)
	_intake_today = {}
	_groups_today = {}
	_foods_today = {}
	for n: NutrientDef in _db.nutrients.values():
		if n.has_store:
			stores[n.id] = get_store(n.id) * (1.0 - n.daily_loss_fraction)
	var events: Array[String] = []
	for state: ConditionState in conditions.values():
		match state.update(get_store(state.def.nutrient_id)):
			ConditionState.Change.ONSET:
				events.append("%s:onset" % state.def.id)
			ConditionState.Change.RECOVERED:
				events.append("%s:recovered" % state.def.id)
	return events


func has_condition(condition_id: String) -> bool:
	var state: ConditionState = conditions.get(condition_id)
	return state != null and state.active


func active_condition_ids() -> Array[String]:
	var out: Array[String] = []
	for state: ConditionState in conditions.values():
		if state.active:
			out.append(state.def.id)
	return out


func energy_today() -> float:
	return _intake_today.get("energy", 0.0)


## food id -> portions eaten so far today.
func foods_eaten_today() -> Dictionary[String, int]:
	return _foods_today.duplicate()


## group id -> portions eaten so far today.
func groups_eaten_today() -> Dictionary[String, int]:
	return _groups_today.duplicate()


func average_intake(nutrient_id: String) -> float:
	return history.average(nutrient_id)


func band(nutrient_id: String) -> NutrientBand.Band:
	var n: NutrientDef = _db.nutrients.get(nutrient_id)
	if n == null:
		return NutrientBand.Band.LOW
	return NutrientBand.for_ratio(average_intake(nutrient_id) / n.daily_target)


## Number of nutrients in the Enough band (0 .. nutrient count).
func vitality() -> int:
	var count := 0
	for nutrient_id: String in _db.nutrients:
		if band(nutrient_id) == NutrientBand.Band.ENOUGH:
			count += 1
	return count
