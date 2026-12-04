class_name Simulation
extends RefCounted
## Fixed-step simulation driver. One step() = one simulated day.
## Holds villagers and each villager's daily menu (list of food ids eaten per day).
## v1 uses no randomness; `rng` is seeded now so future random features stay reproducible.

var db: NutritionDB
var day: int = 0
var rng := RandomNumberGenerator.new()
var villagers: Array[Villager] = []
## Villager -> food ids eaten each day. Keyed by villager instance.
var _menus: Dictionary = {}


func _init(database: NutritionDB, seed_value: int = 0) -> void:
	db = database
	rng.seed = seed_value


func add_villager(villager_name: String, menu: Array[String] = []) -> Villager:
	var v := Villager.new(db, villager_name)
	villagers.append(v)
	_menus[v] = menu.duplicate()
	return v


func set_menu(villager: Villager, menu: Array[String]) -> void:
	_menus[villager] = menu.duplicate()


func get_menu(villager: Villager) -> Array[String]:
	var menu: Array[String] = []
	menu.assign(_menus.get(villager, []))
	return menu


## Advance one day. Returns events as "Name: condition_id:onset" strings.
func step() -> Array[String]:
	day += 1
	var events: Array[String] = []
	for v: Villager in villagers:
		for food_id: String in get_menu(v):
			var food := db.get_food(food_id)
			if food == null:
				push_error("Unknown food id '%s' on %s's menu" % [food_id, v.villager_name])
				continue
			v.eat(food)
		for e: String in v.end_day():
			events.append("%s: %s" % [v.villager_name, e])
	return events


func run_days(count: int) -> Array[String]:
	var events: Array[String] = []
	for i: int in count:
		events.append_array(step())
	return events
