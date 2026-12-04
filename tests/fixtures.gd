class_name TestFixtures
extends RefCounted
## Tiny hand-made dataset with round numbers so test expectations are easy to
## check by hand and don't change when the real data in data/*.json is corrected.


static func nutrients_doc() -> Dictionary:
	return {
		"nutrients": [
			{"id": "vitamin_c", "unit": "mg", "daily_target": 90.0,
				"store": {"max": 2000.0, "initial": 1000.0, "daily_loss_fraction": 0.1}},
			{"id": "protein", "unit": "g", "daily_target": 50.0},
			{"id": "energy", "unit": "kcal", "daily_target": 2000.0, "exclude_from_source_rule": true},
		]
	}


static func groups_doc() -> Dictionary:
	return {
		"groups": [
			{"id": "fruit_group", "display_name": "Fruit"},
			{"id": "grain_group", "display_name": "Grain"},
			{"id": "legume_group", "display_name": "Legume"},
		]
	}


static func foods_doc() -> Dictionary:
	return {
		"foods": [
			{"id": "fruit", "group_id": "fruit_group", "portion_g": 100.0, "per_100g": {"vitamin_c": 50.0, "energy": 50.0}},
			{"id": "big_fruit", "group_id": "fruit_group", "portion_g": 200.0, "per_100g": {"vitamin_c": 50.0, "energy": 50.0}},
			{"id": "grain", "group_id": "grain_group", "portion_g": 100.0, "per_100g": {"energy": 400.0, "protein": 4.0}},
			{"id": "bean", "group_id": "legume_group", "portion_g": 100.0, "per_100g": {"protein": 9.0, "energy": 120.0}},
		]
	}


static func sources_doc() -> Dictionary:
	return {
		"sources": [
			{"id": "fruit_tree", "food_id": "fruit", "portions_per_day": 10},
			{"id": "grain_field", "food_id": "grain", "portions_per_day": 10},
			{"id": "bean_plot", "food_id": "bean", "portions_per_day": 10},
		]
	}


static func conditions_doc() -> Dictionary:
	return {
		"conditions": [
			{"id": "scurvy", "nutrient_id": "vitamin_c", "threshold": 300.0, "onset_days": 3, "recovery_days": 2},
		]
	}


static func db() -> NutritionDB:
	return NutritionDB.from_dicts(nutrients_doc(), groups_doc(), foods_doc(), sources_doc(), conditions_doc())
