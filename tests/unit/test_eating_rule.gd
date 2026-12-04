extends GutTest
## Villagers draw portions from the day's stock, one at a time in rotating
## order, preferring the group they've eaten least of today, until they reach
## their energy target (fixture: 2000 kcal) or the stock runs out.

var db: NutritionDB
var rng: RandomNumberGenerator


func before_each() -> void:
	db = TestFixtures.db()
	rng = RandomNumberGenerator.new()
	rng.seed = 1


func _villagers(count: int) -> Array[Villager]:
	var out: Array[Villager] = []
	for i: int in count:
		out.append(Villager.new(db, "V%d" % i))
	return out


func test_stops_at_energy_target() -> void:
	var vs := _villagers(1)
	var stock: Dictionary[String, int] = {"grain": 100}
	EatingRule.feed(vs, stock, db, rng)
	assert_eq(vs[0].groups_eaten_today(), {"grain_group": 5} as Dictionary[String, int])
	assert_eq(stock["grain"], 95)


func test_prefers_least_eaten_group() -> void:
	var vs := _villagers(1)
	var stock: Dictionary[String, int] = {"grain": 5, "bean": 1}
	EatingRule.feed(vs, stock, db, rng)
	# Whatever came first, the second portion is from the other group,
	# so the single bean is always eaten.
	assert_eq(stock["bean"], 0)
	assert_eq(vs[0].groups_eaten_today().get("legume_group", 0), 1)


func test_spreads_across_groups() -> void:
	var vs := _villagers(1)
	var stock: Dictionary[String, int] = {"grain": 1, "bean": 1, "fruit": 1}
	EatingRule.feed(vs, stock, db, rng)
	assert_eq(vs[0].groups_eaten_today(),
		{"grain_group": 1, "legume_group": 1, "fruit_group": 1} as Dictionary[String, int])


func test_alternates_foods_within_a_group() -> void:
	# fruit and big_fruit share fruit_group: within a group the villager takes
	# the food they've eaten least of today, not a random one.
	for seed_value: int in range(1, 11):
		rng.seed = seed_value
		var vs := _villagers(1)
		var stock: Dictionary[String, int] = {"fruit": 30, "big_fruit": 30}
		EatingRule.feed(vs, stock, db, rng)
		var fruit_eaten := 30 - stock["fruit"]
		var big_eaten := 30 - stock["big_fruit"]
		assert_lte(absi(fruit_eaten - big_eaten), 1, "seed %d: %d vs %d" % [seed_value, fruit_eaten, big_eaten])


func test_shortage_shares_round_robin() -> void:
	var vs := _villagers(3)
	var stock: Dictionary[String, int] = {"grain": 3}
	EatingRule.feed(vs, stock, db, rng)
	for v: Villager in vs:
		assert_eq(v.groups_eaten_today().get("grain_group", 0), 1, v.villager_name)


func test_empty_larder_feeds_nobody() -> void:
	var vs := _villagers(3)
	var stock: Dictionary[String, int] = {}
	EatingRule.feed(vs, stock, db, rng)
	for v: Villager in vs:
		assert_eq(v.energy_today(), 0.0)


func test_no_villagers_is_fine() -> void:
	var stock: Dictionary[String, int] = {"grain": 3}
	EatingRule.feed([] as Array[Villager], stock, db, rng)
	assert_eq(stock["grain"], 3)


func test_same_seed_same_result() -> void:
	var a := _run_week(7)
	var b := _run_week(7)
	assert_eq(a, b)


func _run_week(seed_value: int) -> Array[float]:
	var sim := Simulation.new(db, seed_value)
	sim.larder.add_source(db.sources["grain_field"])
	sim.larder.add_source(db.sources["fruit_tree"])
	sim.larder.add_source(db.sources["bean_plot"])
	for i: int in 3:
		sim.add_villager("V%d" % i)
	sim.run_days(7)
	var out: Array[float] = []
	for v: Villager in sim.villagers:
		out.append(v.get_store("vitamin_c"))
		out.append(v.average_intake("protein"))
		out.append(v.average_intake("energy"))
	return out
