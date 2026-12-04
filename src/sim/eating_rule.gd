class_name EatingRule
extends RefCounted
## How villagers share the day's stock (spec: "Eating rule").
## Round-robin, one portion per villager per round, starting from a villager
## chosen by the seeded RNG so nobody is always last. Each villager takes a food
## from the group they've eaten least of today (group ties broken by RNG; within
## a group, the food they've eaten least of) and stops at
## their energy target. If the larder is mostly one group, villagers fill up on
## it and still fall short elsewhere; that lesson emerges from the rule.

const ENERGY_ID := "energy"


static func feed(villagers: Array[Villager], stock: Dictionary[String, int],
		db: NutritionDB, rng: RandomNumberGenerator) -> void:
	if villagers.is_empty():
		return
	var energy: NutrientDef = db.nutrients.get(ENERGY_ID)
	var target := energy.daily_target if energy != null else 0.0

	var start := rng.randi_range(0, villagers.size() - 1)
	var hungry: Array[Villager] = []
	for i: int in villagers.size():
		var v := villagers[(start + i) % villagers.size()]
		if v.energy_today() < target:
			hungry.append(v)

	while not hungry.is_empty() and _has_stock(stock):
		for v: Villager in hungry.duplicate():
			if not _has_stock(stock):
				break
			if v.energy_today() >= target:
				hungry.erase(v)
				continue
			var food_id := _pick(v, stock, db, rng)
			v.eat(db.get_food(food_id))
			stock[food_id] -= 1


static func _has_stock(stock: Dictionary[String, int]) -> bool:
	for food_id: String in stock:
		if stock[food_id] > 0:
			return true
	return false


## Picks the next portion for `v`:
##   1. among in-stock foods, keep those whose group v has eaten least of today;
##   2. if several groups tie, pick one group with the seeded RNG;
##   3. within that group, take the food v has eaten least of today (then by id).
## Step 3 is deterministic so that results don't hinge on RNG (success criterion 3).
static func _pick(v: Villager, stock: Dictionary[String, int], db: NutritionDB,
		rng: RandomNumberGenerator) -> String:
	var candidates: Array[String] = []
	for food_id: String in stock:
		if stock[food_id] > 0:
			candidates.append(food_id)
	candidates.sort()
	var groups_eaten := v.groups_eaten_today()
	var min_count := 1 << 30
	for food_id: String in candidates:
		min_count = mini(min_count, groups_eaten.get(db.get_food(food_id).group_id, 0))
	var tied_groups: Array[String] = []
	for food_id: String in candidates:
		var group_id := db.get_food(food_id).group_id
		if groups_eaten.get(group_id, 0) == min_count and not tied_groups.has(group_id):
			tied_groups.append(group_id)
	tied_groups.sort()
	var group := tied_groups[rng.randi_range(0, tied_groups.size() - 1)]
	var foods_eaten := v.foods_eaten_today()
	var best := ""
	for food_id: String in candidates:
		if db.get_food(food_id).group_id != group:
			continue
		if best.is_empty() or foods_eaten.get(food_id, 0) < foods_eaten.get(best, 0):
			best = food_id
	return best
