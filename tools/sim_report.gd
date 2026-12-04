extends SceneTree
## Text-only debug report: runs a 100-day simulation for one villager and prints
## their vitamin C store and scurvy state over time.
##
## Run from the project folder:
##   godot --headless -s res://tools/sim_report.gd
##
## Scenario: the villager eats only rice and lentils (filling, but almost no
## vitamin C) until RESCUE_DAY, then oranges and potatoes join the menu.

const DAYS := 100
const RESCUE_DAY := 75
const PRINT_EVERY := 5
const BAR_WIDTH := 40


func _init() -> void:
	var db := NutritionDB.load_default()
	if not db.is_valid():
		for e: String in db.errors:
			printerr("DATA ERROR: ", e)
		quit(1)
		return

	var staples: Array[String] = ["white_rice", "white_rice", "lentils"]
	var rescue: Array[String] = ["white_rice", "lentils", "orange", "potato"]
	var menu := staples
	var v := Villager.new(db, "Ana")
	var vit_c: NutrientDef = db.nutrients["vitamin_c"]
	var scurvy: ConditionDef = db.conditions["scurvy"]

	print("Larder of the Gods: 100-day vitamin C report (a game model, not medical advice)")
	print("Villager: %s | start store %.0f %s | scurvy threshold %.0f %s" % [
		v.villager_name, vit_c.store_initial, vit_c.unit, scurvy.threshold, vit_c.unit])
	print("Days 1-%d menu: %s" % [RESCUE_DAY - 1, ", ".join(staples)])
	print("Days %d-%d menu: %s" % [RESCUE_DAY, DAYS, ", ".join(rescue)])
	print("")
	print(" day | vit C (%s) | %-*s | scurvy" % [vit_c.unit, BAR_WIDTH, "store (| = threshold)"])
	print("-----+------------+-%s-+-------" % "-".repeat(BAR_WIDTH))

	for d: int in range(1, DAYS + 1):
		if d == RESCUE_DAY:
			menu = rescue
			print("     >>> day %d: oranges and potatoes added to the menu" % d)
		for food_id: String in menu:
			v.eat(db.get_food(food_id))
		var events := v.end_day()
		for e: String in events:
			print("     >>> day %d: %s" % [d, e])
		if d % PRINT_EVERY == 0 or d == 1 or not events.is_empty():
			var level := v.get_store("vitamin_c")
			print(" %3d | %10.1f | %s | %s" % [
				d, level, _bar(level, vit_c.store_max, scurvy.threshold),
				"YES" if v.has_condition("scurvy") else "no"])

	var todo := db.todo_verify_list()
	print("")
	print("Data values still marked TODO-VERIFY (%d):" % todo.size())
	for t: String in todo:
		print("  - ", t)
	quit(0)


func _bar(value: float, max_value: float, threshold: float) -> String:
	var filled := int(round(value / max_value * BAR_WIDTH))
	var mark := int(round(threshold / max_value * BAR_WIDTH))
	var chars := ""
	for i: int in BAR_WIDTH:
		if i == mark:
			chars += "|"
		elif i < filled:
			chars += "#"
		else:
			chars += "."
	return chars
