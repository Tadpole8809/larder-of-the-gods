extends GutTest
## The real data files in data/ load and pass validation, and the loader
## reports inconsistent data instead of failing later.

const EMPTY_GROUPS := {"groups": []}
const EMPTY_FOODS := {"foods": []}
const EMPTY_SOURCES := {"sources": []}
const EMPTY_CONDITIONS := {"conditions": []}


func test_default_data_loads_without_errors() -> void:
	var db := NutritionDB.load_default()
	assert_eq(db.errors, [] as Array[String], "validation errors: %s" % [db.errors])


func test_default_data_has_expected_content() -> void:
	var db := NutritionDB.load_default()
	assert_eq(db.nutrients.size(), 8)
	assert_eq(db.groups.size(), 6)
	assert_eq(db.foods.size(), 14)
	assert_eq(db.sources.size(), 14)
	for f: FoodDef in db.foods.values():
		assert_gt(f.fdc_id, 0, f.id)
		assert_eq(f.per_100g.size(), 8, "%s lists all 8 nutrients" % f.id)
	assert_true(db.conditions.has("scurvy"))
	assert_eq(db.conditions["scurvy"].nutrient_id, "vitamin_c")


func test_targets_match_spec() -> void:
	var db := NutritionDB.load_default()
	var expected := {"energy": 2400.0, "protein": 56.0, "fiber": 38.0, "vitamin_c": 90.0,
		"vitamin_a": 900.0, "folate": 400.0, "iron": 18.0, "calcium": 1000.0}
	for id: String in expected:
		assert_almost_eq(db.nutrients[id].daily_target, float(expected[id]), 0.001, id)


func test_orange_vitamin_c_matches_usda_value() -> void:
	var db := NutritionDB.load_default()
	var orange := db.get_food("orange")
	# USDA FDC 169097: 53.2 mg vitamin C per 100 g.
	assert_almost_eq(orange.amount_per_portion("vitamin_c"), 53.2 * orange.portion_g / 100.0, 0.001)


func test_fixture_is_valid() -> void:
	var db := TestFixtures.db()
	assert_eq(db.errors, [] as Array[String], "fixture errors: %s" % [db.errors])


func test_unknown_nutrient_in_food_is_reported() -> void:
	var db := NutritionDB.from_dicts(
		{"nutrients": [{"id": "vitamin_c", "unit": "mg", "daily_target": 90.0}]},
		{"groups": [{"id": "g"}]},
		{"foods": [{"id": "x", "group_id": "g", "per_100g": {"vitamin_zz": 1.0}}]},
		EMPTY_SOURCES, EMPTY_CONDITIONS)
	assert_false(db.is_valid())


func test_duplicate_ids_are_reported() -> void:
	var db := NutritionDB.from_dicts(
		{"nutrients": [
			{"id": "vitamin_c", "unit": "mg", "daily_target": 90.0},
			{"id": "vitamin_c", "unit": "mg", "daily_target": 90.0}]},
		EMPTY_GROUPS, EMPTY_FOODS, EMPTY_SOURCES, EMPTY_CONDITIONS)
	assert_false(db.is_valid())


func test_condition_with_unknown_nutrient_is_reported() -> void:
	var db := NutritionDB.from_dicts(
		{"nutrients": []}, EMPTY_GROUPS, EMPTY_FOODS, EMPTY_SOURCES,
		{"conditions": [{"id": "scurvy", "nutrient_id": "vitamin_c", "threshold": 1.0}]})
	assert_false(db.is_valid())


func test_zero_target_is_reported() -> void:
	var db := NutritionDB.from_dicts(
		{"nutrients": [{"id": "x", "unit": "mg", "daily_target": 0.0}]},
		EMPTY_GROUPS, EMPTY_FOODS, EMPTY_SOURCES, EMPTY_CONDITIONS)
	assert_false(db.is_valid())


func test_condition_on_storeless_nutrient_is_reported() -> void:
	var db := NutritionDB.from_dicts(
		{"nutrients": [{"id": "x", "unit": "mg", "daily_target": 1.0}]},
		EMPTY_GROUPS, EMPTY_FOODS, EMPTY_SOURCES,
		{"conditions": [{"id": "c", "nutrient_id": "x", "threshold": 1.0}]})
	assert_false(db.is_valid())


func test_food_with_unknown_group_is_reported() -> void:
	var db := NutritionDB.from_dicts(
		{"nutrients": [{"id": "x", "unit": "mg", "daily_target": 1.0}]},
		EMPTY_GROUPS,
		{"foods": [{"id": "f", "group_id": "nope", "per_100g": {"x": 1.0}}]},
		EMPTY_SOURCES, EMPTY_CONDITIONS)
	assert_false(db.is_valid())


func test_source_with_unknown_food_is_reported() -> void:
	var db := NutritionDB.from_dicts(
		{"nutrients": []}, EMPTY_GROUPS, EMPTY_FOODS,
		{"sources": [{"id": "s", "food_id": "nope", "portions_per_day": 1}]},
		EMPTY_CONDITIONS)
	assert_false(db.is_valid())


func test_storeless_nutrient_has_no_villager_store() -> void:
	var v := Villager.new(TestFixtures.db())
	assert_false(v.stores.has("protein"))
	assert_true(v.stores.has("vitamin_c"))


func test_todo_verify_list_collects_flags() -> void:
	var db := NutritionDB.load_default()
	assert_has(db.todo_verify_list(), "nutrient:vitamin_c.store_initial")
