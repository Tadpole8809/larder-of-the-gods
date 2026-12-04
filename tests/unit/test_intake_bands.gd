extends GutTest
## Rolling 7-day intake average, nutrient bands, and vitality.
## Fixture targets: energy 2000 kcal, protein 50 g, vitamin C 90 mg.

var db: NutritionDB


func before_each() -> void:
	db = TestFixtures.db()


func _eat(v: Villager, food_id: String, portions: int) -> void:
	for i: int in portions:
		v.eat(db.get_food(food_id))


func test_band_cutoffs() -> void:
	assert_eq(NutrientBand.for_ratio(1.0), NutrientBand.Band.ENOUGH)
	assert_eq(NutrientBand.for_ratio(0.99), NutrientBand.Band.GETTING_BY)
	assert_eq(NutrientBand.for_ratio(0.7), NutrientBand.Band.GETTING_BY)
	assert_eq(NutrientBand.for_ratio(0.69), NutrientBand.Band.LOW)


func test_band_labels() -> void:
	assert_eq(NutrientBand.label(NutrientBand.Band.LOW), "Low")
	assert_eq(NutrientBand.label(NutrientBand.Band.GETTING_BY), "Getting by")
	assert_eq(NutrientBand.label(NutrientBand.Band.ENOUGH), "Enough")


func test_no_history_is_low_not_error() -> void:
	var v := Villager.new(db)
	assert_eq(v.average_intake("protein"), 0.0)
	assert_eq(v.band("protein"), NutrientBand.Band.LOW)
	assert_eq(v.vitality(), 0)


func test_average_uses_recorded_days_only() -> void:
	var v := Villager.new(db)
	_eat(v, "bean", 6)  # 54 g protein
	v.end_day()
	assert_almost_eq(v.average_intake("protein"), 54.0, 0.001)
	assert_eq(v.band("protein"), NutrientBand.Band.ENOUGH)


func test_window_is_seven_days() -> void:
	var v := Villager.new(db)
	for d: int in 7:
		_eat(v, "bean", 6)
		v.end_day()
	v.end_day()  # one day of nothing
	assert_almost_eq(v.average_intake("protein"), 54.0 * 6.0 / 7.0, 0.001)
	for d: int in 6:
		v.end_day()
	assert_almost_eq(v.average_intake("protein"), 0.0, 0.001)


func test_energy_and_groups_today_reset_after_end_day() -> void:
	var v := Villager.new(db)
	v.eat(db.get_food("grain"))
	v.eat(db.get_food("bean"))
	assert_almost_eq(v.energy_today(), 520.0, 0.001)
	assert_eq(v.groups_eaten_today(), {"grain_group": 1, "legume_group": 1} as Dictionary[String, int])
	v.end_day()
	assert_almost_eq(v.energy_today(), 0.0, 0.001)
	assert_true(v.groups_eaten_today().is_empty())


func test_vitality_counts_enough_nutrients() -> void:
	var v := Villager.new(db)
	_eat(v, "grain", 5)  # 2000 kcal, 20 g protein
	_eat(v, "fruit", 2)  # 100 mg vitamin C, 100 kcal
	_eat(v, "bean", 6)   # 54 g protein, 720 kcal
	v.end_day()
	assert_eq(v.vitality(), 3)


func test_eating_still_feeds_vitamin_c_store() -> void:
	var v := Villager.new(db)
	v.eat(db.get_food("fruit"))
	assert_almost_eq(v.get_store("vitamin_c"), 1050.0, 0.001)
	v.end_day()
	assert_almost_eq(v.average_intake("vitamin_c"), 50.0, 0.001)
