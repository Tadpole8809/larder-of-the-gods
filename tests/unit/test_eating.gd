extends GutTest
## Eating a food raises the matching nutrient stores.

var db: NutritionDB


func before_each() -> void:
	db = TestFixtures.db()


func test_eating_adds_portion_amount() -> void:
	var v := Villager.new(db)
	v.eat(db.get_food("fruit"))
	assert_almost_eq(v.get_store("vitamin_c"), 1050.0, 0.001)


func test_portion_size_scales_amount() -> void:
	var v := Villager.new(db)
	v.eat(db.get_food("big_fruit"))  # 200 g at 50 mg/100 g
	assert_almost_eq(v.get_store("vitamin_c"), 1100.0, 0.001)


func test_eating_is_capped_at_store_max() -> void:
	var v := Villager.new(db)
	for i: int in 100:
		v.eat(db.get_food("fruit"))
	assert_almost_eq(v.get_store("vitamin_c"), 2000.0, 0.001)


func test_food_only_affects_its_nutrients() -> void:
	var v := Villager.new(db)
	v.eat(db.get_food("grain"))
	assert_almost_eq(v.get_store("vitamin_c"), 1000.0, 0.001)
	assert_false(v.stores.has("protein"), "protein is tracked by intake, not a store")


func test_daily_menu_offsets_loss() -> void:
	# Steady state for first-order loss: store = (store + intake) * (1 - k).
	# With intake 100/day and k 0.1, the fixed point is 900.
	var sim := Simulation.new(db)
	var menu: Array[String] = ["fruit", "fruit"]
	var v := sim.add_villager("Ana", menu)
	sim.run_days(200)
	assert_almost_eq(v.get_store("vitamin_c"), 900.0, 0.01)
