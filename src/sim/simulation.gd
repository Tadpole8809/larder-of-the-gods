class_name Simulation
extends RefCounted
## Fixed-step simulation driver. One step() = one simulated day:
##   1. the larder produces today's stock,
##   2. villagers eat from it (EatingRule),
##   3. each villager ends the day (history, store loss, conditions),
##   4. every 7th day, a TribeReport is added to `reports`.
## Stock is local to step(), so leftovers are discarded (SIMPLIFICATIONS S11).
## All randomness goes through `rng`, seeded at construction.

var db: NutritionDB
var day: int = 0
var rng := RandomNumberGenerator.new()
var larder := Larder.new()
var villagers: Array[Villager] = []
## One TribeReport per completed week, oldest first.
var reports: Array[TribeReport] = []


func _init(database: NutritionDB, seed_value: int = 0) -> void:
	db = database
	rng.seed = seed_value


func add_villager(villager_name: String) -> Villager:
	var v := Villager.new(db, villager_name)
	villagers.append(v)
	return v


## Advance one day. Returns condition events as "Name: condition_id:onset" strings.
func step() -> Array[String]:
	day += 1
	var stock := larder.produce_day()
	EatingRule.feed(villagers, stock, db, rng)
	var events: Array[String] = []
	for v: Villager in villagers:
		for e: String in v.end_day():
			events.append("%s: %s" % [v.villager_name, e])
	if day % IntakeHistory.WINDOW_DAYS == 0:
		reports.append(TribeReport.build(day / IntakeHistory.WINDOW_DAYS, villagers, larder.food_ids(), db))
	return events


func run_days(count: int) -> Array[String]:
	var events: Array[String] = []
	for i: int in count:
		events.append_array(step())
	return events
