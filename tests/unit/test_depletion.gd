extends GutTest
## Nutrient stores fall over simulated days when nothing is eaten.

var db: NutritionDB


func before_each() -> void:
	db = TestFixtures.db()


func test_store_starts_at_initial_value() -> void:
	var v := Villager.new(db)
	assert_almost_eq(v.get_store("vitamin_c"), 1000.0, 0.001)


func test_one_day_loses_daily_fraction() -> void:
	var v := Villager.new(db)
	v.end_day()
	# 1000 * (1 - 0.1)
	assert_almost_eq(v.get_store("vitamin_c"), 900.0, 0.001)


func test_loss_is_first_order_over_many_days() -> void:
	var v := Villager.new(db)
	for i: int in 10:
		v.end_day()
	assert_almost_eq(v.get_store("vitamin_c"), 1000.0 * pow(0.9, 10), 0.001)


func test_store_never_goes_negative() -> void:
	var v := Villager.new(db)
	for i: int in 500:
		v.end_day()
	assert_gte(v.get_store("vitamin_c"), 0.0)


func test_zero_loss_nutrient_stays_constant() -> void:
	var v := Villager.new(db)
	for i: int in 30:
		v.end_day()
	assert_almost_eq(v.get_store("thiamin"), 30.0, 0.001)


func test_simulation_step_advances_day_and_depletes() -> void:
	var sim := Simulation.new(db)
	var v := sim.add_villager("Ana")
	sim.run_days(3)
	assert_eq(sim.day, 3)
	assert_almost_eq(v.get_store("vitamin_c"), 1000.0 * pow(0.9, 3), 0.001)
