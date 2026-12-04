class_name TestFixtures
extends RefCounted
## Tiny hand-made dataset with round numbers so test expectations are easy to
## check by hand and don't change when the real data in data/*.json is corrected.


static func db() -> NutritionDB:
	var nutrients := {
		"nutrients": [
			{"id": "vitamin_c", "unit": "mg", "store_max": 2000.0, "store_initial": 1000.0, "daily_loss_fraction": 0.1},
			{"id": "thiamin", "unit": "mg", "store_max": 30.0, "store_initial": 30.0, "daily_loss_fraction": 0.0},
		]
	}
	var foods := {
		"foods": [
			{"id": "fruit", "portion_g": 100.0, "per_100g": {"vitamin_c": 50.0}},
			{"id": "big_fruit", "portion_g": 200.0, "per_100g": {"vitamin_c": 50.0}},
			{"id": "grain", "portion_g": 100.0, "per_100g": {"vitamin_c": 0.0, "thiamin": 1.0}},
		]
	}
	var conditions := {
		"conditions": [
			{"id": "scurvy", "nutrient_id": "vitamin_c", "threshold": 300.0, "onset_days": 3, "recovery_days": 2},
		]
	}
	return NutritionDB.from_dicts(nutrients, foods, conditions)
