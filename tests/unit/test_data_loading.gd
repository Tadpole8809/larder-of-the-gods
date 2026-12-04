extends GutTest
## The real data files in data/ load and pass validation.


func test_default_data_loads_without_errors() -> void:
	var db := NutritionDB.load_default()
	assert_eq(db.errors, [] as Array[String], "validation errors: %s" % [db.errors])


func test_default_data_has_expected_content() -> void:
	var db := NutritionDB.load_default()
	assert_eq(db.nutrients.size(), 3)
	assert_eq(db.foods.size(), 5)
	assert_true(db.conditions.has("scurvy"))
	assert_eq(db.conditions["scurvy"].nutrient_id, "vitamin_c")


func test_orange_vitamin_c_matches_usda_value() -> void:
	var db := NutritionDB.load_default()
	# USDA FDC 169097: 53.2 mg vitamin C per 100 g.
	assert_almost_eq(db.get_food("orange").amount_per_portion("vitamin_c"), 53.2, 0.001)


func test_unknown_nutrient_in_food_is_reported() -> void:
	var db := NutritionDB.from_dicts(
		{"nutrients": [{"id": "vitamin_c", "store_max": 10.0, "store_initial": 5.0}]},
		{"foods": [{"id": "x", "per_100g": {"vitamin_zz": 1.0}}]},
		{"conditions": []})
	assert_false(db.is_valid())


func test_duplicate_ids_are_reported() -> void:
	var db := NutritionDB.from_dicts(
		{"nutrients": [
			{"id": "vitamin_c", "store_max": 10.0, "store_initial": 5.0},
			{"id": "vitamin_c", "store_max": 10.0, "store_initial": 5.0}]},
		{"foods": []},
		{"conditions": []})
	assert_false(db.is_valid())


func test_condition_with_unknown_nutrient_is_reported() -> void:
	var db := NutritionDB.from_dicts(
		{"nutrients": []},
		{"foods": []},
		{"conditions": [{"id": "scurvy", "nutrient_id": "vitamin_c", "threshold": 1.0}]})
	assert_false(db.is_valid())


func test_todo_verify_list_collects_flags() -> void:
	var db := NutritionDB.load_default()
	assert_has(db.todo_verify_list(), "nutrient:vitamin_c.daily_loss_fraction")
