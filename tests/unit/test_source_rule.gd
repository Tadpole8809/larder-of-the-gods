extends GutTest
## Good/excellent source rule (21 CFR 101.54 percentages applied to our targets).
## Fixture: vitamin C target 90 mg, protein target 50 g, energy excluded.

var db: NutritionDB


func before_each() -> void:
	db = TestFixtures.db()


func _level(food_id: String, nutrient_id: String) -> SourceRule.Level:
	return SourceRule.level(db.get_food(food_id), db.nutrients[nutrient_id])


func test_fruit_is_excellent_vitamin_c_source() -> void:
	# 50 / 90 = 0.556
	assert_eq(_level("fruit", "vitamin_c"), SourceRule.Level.EXCELLENT)


func test_food_without_nutrient_is_none() -> void:
	assert_eq(_level("grain", "vitamin_c"), SourceRule.Level.NONE)


func test_bean_is_good_protein_source() -> void:
	# 9 / 50 = 0.18
	assert_eq(_level("bean", "protein"), SourceRule.Level.GOOD)


func test_below_ten_percent_is_none() -> void:
	# 4 / 50 = 0.08
	assert_eq(_level("grain", "protein"), SourceRule.Level.NONE)


func test_energy_is_excluded() -> void:
	# 400 / 2000 = 0.2 would be EXCELLENT, but energy is excluded.
	assert_eq(_level("grain", "energy"), SourceRule.Level.NONE)
	assert_false(SourceRule.is_source(db.get_food("grain"), db.nutrients["energy"]))


func test_foods_supplying_vitamin_c_sorted() -> void:
	assert_eq(SourceRule.foods_supplying(db, "vitamin_c"), ["big_fruit", "fruit"] as Array[String])


func test_groups_supplying_protein() -> void:
	assert_eq(SourceRule.groups_supplying(db, "protein"), ["legume_group"] as Array[String])


func test_unknown_nutrient_supplies_nothing() -> void:
	assert_eq(SourceRule.foods_supplying(db, "nope"), [] as Array[String])


# --- Real data (data/*.json) ---------------------------------------------

func _real_nutrients(real: NutritionDB) -> Array[NutrientDef]:
	var out: Array[NutrientDef] = []
	for n: NutrientDef in real.nutrients.values():
		if not n.exclude_from_source_rule:
			out.append(n)
	return out


func test_every_group_supplies_something() -> void:
	var real := NutritionDB.load_default()
	for group_id: String in real.groups:
		var supplies := false
		for f: FoodDef in real.foods_in_group(group_id):
			for n: NutrientDef in _real_nutrients(real):
				supplies = supplies or SourceRule.is_source(f, n)
		assert_true(supplies, "%s supplies nothing" % group_id)


func test_no_group_supplies_everything() -> void:
	var real := NutritionDB.load_default()
	var nutrients := _real_nutrients(real)
	assert_eq(nutrients.size(), 7)
	for group_id: String in real.groups:
		var covered := 0
		for n: NutrientDef in nutrients:
			if SourceRule.groups_supplying(real, n.id).has(group_id):
				covered += 1
		assert_lt(covered, nutrients.size(), "%s covers all nutrients" % group_id)


func test_every_nutrient_has_a_supplier() -> void:
	var real := NutritionDB.load_default()
	for n: NutrientDef in _real_nutrients(real):
		assert_false(SourceRule.foods_supplying(real, n.id).is_empty(), "nothing supplies %s" % n.id)
