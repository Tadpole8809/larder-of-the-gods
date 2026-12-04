extends SceneTree
## Text-only report: runs each scenario in data/scenarios.json for 28 days and
## prints the weekly tribe reports, then each villager's nutrient bands on day 28.
##
## Run from the project folder:
##   godot --headless -s res://tools/sim_report.gd

const DAYS := 28
const SEED := 12345
const COL := 11


func _init() -> void:
	var db := NutritionDB.load_default()
	if not db.is_valid():
		for e: String in db.errors:
			printerr("DATA ERROR: ", e)
		quit(1)
		return

	print("Larder of the Gods: scenario report (a game model, not medical advice)")
	var scenarios := Scenario.load_all()
	for id: String in scenarios:
		var scenario := scenarios[id] as Dictionary
		var sim := Scenario.build(db, scenario, SEED)
		print("")
		print("=".repeat(72))
		print("Scenario: %s" % scenario.get("display_name", id))
		var names: Array[String] = []
		for s: SourceDef in sim.larder.slots:
			names.append(s.display_name)
		print("Larder: %s" % ", ".join(names))
		print("Villagers: %d | %d days | seed %d" % [sim.villagers.size(), DAYS, SEED])
		print("=".repeat(72))
		sim.run_days(DAYS)
		for report: TribeReport in sim.reports:
			print("")
			print(ReportText.format(report, db))
		print("")
		_print_bands(sim, db)

	var todo := db.todo_verify_list()
	print("")
	print("Data values still marked TODO-VERIFY (%d):" % todo.size())
	for t: String in todo:
		print("  - ", t)
	quit(0)


func _print_bands(sim: Simulation, db: NutritionDB) -> void:
	var header := "Day %d bands  " % sim.day
	for nutrient_id: String in db.nutrients:
		header += db.nutrients[nutrient_id].display_name.left(COL - 1).rpad(COL)
	print(header + "Vitality")
	for v: Villager in sim.villagers:
		var row := ("  " + v.villager_name).rpad(14)
		for nutrient_id: String in db.nutrients:
			row += NutrientBand.label(v.band(nutrient_id)).rpad(COL)
		print(row + "%d/%d" % [v.vitality(), db.nutrients.size()])
