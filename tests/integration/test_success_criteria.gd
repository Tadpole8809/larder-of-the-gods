extends GutTest
## The design's success criteria, run on the real data (data/*.json) and the
## scenarios in data/scenarios.json. Each run is 28 days; bands are read on day 28.

const DAYS := 28

var db: NutritionDB
var scenarios: Dictionary


func before_all() -> void:
	db = NutritionDB.load_default()
	scenarios = Scenario.load_all()


func _run(scenario_id: String, seed_value: int) -> Simulation:
	var sim := Scenario.build(db, scenarios[scenario_id] as Dictionary, seed_value)
	sim.run_days(DAYS)
	return sim


func _bands(sim: Simulation) -> Array[int]:
	var out: Array[int] = []
	for v: Villager in sim.villagers:
		for nutrient_id: String in db.nutrients:
			out.append(v.band(nutrient_id))
	return out


func test_scenarios_reference_real_sources() -> void:
	for id: String in ["grains_only", "varied"]:
		var sim := Scenario.build(db, scenarios[id] as Dictionary, 1)
		assert_eq(sim.villagers.size(), 5, id)
		assert_eq(sim.larder.slots.size(), 6, id)


func test_grains_only_starves_vitamins() -> void:
	var sim := _run("grains_only", 12345)
	for v: Villager in sim.villagers:
		assert_eq(v.band("energy"), NutrientBand.Band.ENOUGH, "%s energy" % v.villager_name)
		for nutrient_id: String in ["vitamin_c", "vitamin_a", "calcium"]:
			assert_eq(v.band(nutrient_id), NutrientBand.Band.LOW, "%s %s" % [v.villager_name, nutrient_id])
	var last: TribeReport = sim.reports[-1]
	for nutrient_id: String in ["vitamin_c", "vitamin_a", "calcium"]:
		var kind := -1
		for f: TribeReport.Finding in last.findings:
			if f.nutrient_id == nutrient_id:
				kind = f.kind
		assert_eq(kind, TribeReport.Kind.NONE_IN_LARDER, nutrient_id)


func test_varied_covers_most() -> void:
	var sim := _run("varied", 12345)
	for v: Villager in sim.villagers:
		assert_gte(v.vitality(), 7, v.villager_name)


func test_bands_independent_of_seed() -> void:
	for id: String in ["varied", "grains_only"]:
		var first := _bands(_run(id, 1))
		for seed_value: int in range(2, 6):
			assert_eq(_bands(_run(id, seed_value)), first, "%s seed %d" % [id, seed_value])


func test_report_copy_reads_naturally() -> void:
	var sim := _run("grains_only", 12345)
	var text := ReportText.format(sim.reports[-1], db)
	assert_string_contains(text, "Fruits and vegetables supply vitamin C")
	assert_string_contains(text, "Oatmeal supplies iron. Legumes and vegetables also supply it; adding them would help.")
	assert_false(text.contains("More portions would help"), "oats are plentiful; more of them changes nothing")


func test_group_names_with_and_get_oxford_comma() -> void:
	var text := ReportText.format(_run("grains_only", 12345).reports[-1], db)
	assert_string_contains(text, "Legumes, nuts and seeds, and vegetables supply folate")


func test_need_more_names_missing_supplying_groups() -> void:
	var last: TribeReport = _run("grains_only", 12345).reports[-1]
	for f: TribeReport.Finding in last.findings:
		if f.nutrient_id == "iron":
			assert_eq(f.kind, TribeReport.Kind.NEED_MORE)
			assert_eq(f.suggested_group_ids, ["legumes", "vegetables"] as Array[String])


func test_real_report_text_never_moralizes() -> void:
	for id: String in ["grains_only", "varied"]:
		for report: TribeReport in _run(id, 12345).reports:
			var text := ReportText.format(report, db).to_lower()
			for word: String in ["bad", "junk", "unhealthy", "cheat", "clean", "weight"]:
				assert_false(text.contains(word), "%s: '%s'" % [id, word])
