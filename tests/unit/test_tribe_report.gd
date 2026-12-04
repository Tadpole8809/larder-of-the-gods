extends GutTest
## Weekly tribe report: which nutrients are short, and which groups/foods
## would supply them, judged against the foods actually in the larder.
## Fixture targets: energy 2000, protein 50, vitamin C 90.

var db: NutritionDB


func before_each() -> void:
	db = TestFixtures.db()


## Fixture plus a "pear": a fruit-group food with no vitamin C.
func _db_with_pear() -> NutritionDB:
	var foods := TestFixtures.foods_doc()
	(foods["foods"] as Array).append({"id": "pear", "group_id": "fruit_group", "portion_g": 100.0,
		"per_100g": {"energy": 100.0}})
	var sources := TestFixtures.sources_doc()
	(sources["sources"] as Array).append({"id": "pear_tree", "food_id": "pear", "portions_per_day": 10})
	return NutritionDB.from_dicts(TestFixtures.nutrients_doc(), TestFixtures.groups_doc(), foods,
		sources, TestFixtures.conditions_doc())


## A villager who ate `menu` every day for 7 days.
func _villager_eating(database: NutritionDB, menu: Array[String]) -> Villager:
	var v := Villager.new(database, "Ana")
	for d: int in 7:
		for food_id: String in menu:
			v.eat(database.get_food(food_id))
		v.end_day()
	return v


func _finding(report: TribeReport, nutrient_id: String) -> TribeReport.Finding:
	for f: TribeReport.Finding in report.findings:
		if f.nutrient_id == nutrient_id:
			return f
	return null


func _all_texts() -> Array[String]:
	var texts: Array[String] = []
	var grain_only: Array[String] = ["grain", "grain", "grain", "grain", "grain"]
	var vs: Array[Villager] = [_villager_eating(db, grain_only)]
	texts.append(ReportText.format(TribeReport.build(1, vs, ["grain"] as Array[String], db), db))
	var pdb := _db_with_pear()
	var pears: Array[String] = []
	for i: int in 20:
		pears.append("pear")
	vs = [_villager_eating(pdb, pears)]
	texts.append(ReportText.format(TribeReport.build(1, vs, ["pear"] as Array[String], pdb), pdb))
	vs = [_villager_eating(db, ["fruit"] as Array[String])]
	texts.append(ReportText.format(TribeReport.build(1, vs, ["fruit"] as Array[String], db), db))
	vs = [Villager.new(db, "Ana")]
	texts.append(ReportText.format(TribeReport.build(1, vs, [] as Array[String], db), db))
	return texts


func test_report_with_no_villagers() -> void:
	var report := TribeReport.build(1, [] as Array[Villager], [] as Array[String], db)
	assert_eq(report.villager_count, 0)
	assert_true(report.findings.is_empty())
	assert_string_contains(ReportText.format(report, db), "Week 1")


func test_empty_larder_reports_not_enough_food() -> void:
	var vs: Array[Villager] = [_villager_eating(db, [] as Array[String])]
	var report := TribeReport.build(1, vs, [] as Array[String], db)
	var f := _finding(report, "energy")
	assert_not_null(f)
	assert_eq(f.kind, TribeReport.Kind.NOT_ENOUGH_FOOD)
	assert_eq(f.low, 1)


func test_none_in_larder() -> void:
	var menu: Array[String] = ["grain", "grain", "grain", "grain", "grain"]
	var vs: Array[Villager] = [_villager_eating(db, menu)]
	var report := TribeReport.build(1, vs, ["grain"] as Array[String], db)
	var f := _finding(report, "vitamin_c")
	assert_eq(f.kind, TribeReport.Kind.NONE_IN_LARDER)
	assert_eq(f.suggested_group_ids, ["fruit_group"] as Array[String])
	assert_eq(f.suggested_food_ids, ["big_fruit", "fruit"] as Array[String])
	assert_null(_finding(report, "energy"), "5 grain = 2000 kcal is enough")
	assert_has(report.enough_for_all, "energy")


func test_wrong_food_in_group() -> void:
	var pdb := _db_with_pear()
	var menu: Array[String] = []
	for i: int in 20:
		menu.append("pear")
	var vs: Array[Villager] = [_villager_eating(pdb, menu)]
	var report := TribeReport.build(1, vs, ["pear"] as Array[String], pdb)
	var f := _finding(report, "vitamin_c")
	assert_eq(f.kind, TribeReport.Kind.WRONG_FOOD_IN_GROUP)
	assert_eq(f.larder_food_ids, ["pear"] as Array[String])
	assert_eq(f.suggested_food_ids, ["big_fruit", "fruit"] as Array[String])
	assert_eq(f.suggested_group_ids, ["fruit_group"] as Array[String])


func test_need_more() -> void:
	var vs: Array[Villager] = [_villager_eating(db, ["fruit"] as Array[String])]
	var report := TribeReport.build(1, vs, ["fruit"] as Array[String], db)
	var f := _finding(report, "vitamin_c")
	assert_eq(f.kind, TribeReport.Kind.NEED_MORE)
	assert_eq(f.larder_food_ids, ["fruit"] as Array[String])


func test_counts_low_and_getting_by() -> void:
	var a := _villager_eating(db, [] as Array[String])                      # vitamin C 0 -> Low
	var b := _villager_eating(db, ["fruit"] as Array[String])               # 50/90 -> Low
	var c := _villager_eating(db, ["fruit", "fruit"] as Array[String])      # 100/90 -> Enough
	# 2 fruit on 5 of 7 days: 500/7 = 71.4 mg, 0.79 of target -> Getting by
	var d := Villager.new(db, "Dee")
	for day: int in 7:
		if day < 5:
			d.eat(db.get_food("fruit"))
			d.eat(db.get_food("fruit"))
		d.end_day()
	var report := TribeReport.build(1, [a, b, c, d] as Array[Villager], ["fruit"] as Array[String], db)
	var f := _finding(report, "vitamin_c")
	assert_eq(f.low, 2)
	assert_eq(f.getting_by, 1)
	assert_eq(report.villager_count, 4)
	assert_string_contains(ReportText.format(report, db), "Vitamin_c: low for 2 of 4, getting by for 1.")


func test_text_matches_templates() -> void:
	var menu: Array[String] = ["grain", "grain", "grain", "grain", "grain"]
	var vs: Array[Villager] = [_villager_eating(db, menu)]
	var text := ReportText.format(TribeReport.build(2, vs, ["grain"] as Array[String], db), db)
	assert_string_contains(text, "Week 2")
	assert_string_contains(text, "Vitamin_c: low for 1 of 1.")
	assert_string_contains(text, "Fruit supplies vitamin_c (for example big_fruit and fruit). Your larder has none of them.")
	assert_string_contains(text, "Everyone is getting enough energy.")


func test_single_food_takes_singular_verb() -> void:
	var vs: Array[Villager] = [_villager_eating(db, ["fruit"] as Array[String])]
	var text := ReportText.format(TribeReport.build(1, vs, ["fruit"] as Array[String], db), db)
	assert_string_contains(text, "Fruit supplies vitamin_c. More portions would help.")


func test_wrong_food_single_suggestion_is_singular() -> void:
	var r := TribeReport.new()
	r.week = 1
	r.villager_count = 1
	var f := TribeReport.Finding.new()
	f.nutrient_id = "vitamin_c"
	f.kind = TribeReport.Kind.WRONG_FOOD_IN_GROUP
	f.low = 1
	f.larder_food_ids = ["big_fruit"] as Array[String]
	f.suggested_food_ids = ["fruit"] as Array[String]
	f.suggested_group_ids = ["fruit_group"] as Array[String]
	r.findings.append(f)
	assert_string_contains(ReportText.format(r, db), "Your fruit (big_fruit) don't supply much vitamin_c. Fruit does.")


func test_text_never_moralizes() -> void:
	for text: String in _all_texts():
		for word: String in ["bad", "junk", "unhealthy", "cheat", "clean", "weight"]:
			assert_false(text.to_lower().contains(word), "'%s' found in:\n%s" % [word, text])


func test_simulation_emits_weekly_reports() -> void:
	var sim := Simulation.new(db)
	sim.add_villager("Ana")
	sim.run_days(14)
	assert_eq(sim.reports.size(), 2)
	assert_eq(sim.reports[0].week, 1)
	assert_eq(sim.reports[1].week, 2)


func test_simulation_events_name_the_villager() -> void:
	var sim := Simulation.new(db)
	sim.add_villager("Ana")
	var events := sim.run_days(20)
	assert_has(events, "Ana: scurvy:onset")
