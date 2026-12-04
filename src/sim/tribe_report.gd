class_name TribeReport
extends RefCounted
## Weekly summary of the tribe's nutrition, as plain data (ReportText formats it).
## For each nutrient where any villager is Low or Getting by, one Finding says
## why, judged against the foods actually in the larder (spec: "Weekly tribe report").

enum Kind { NOT_ENOUGH_FOOD, NONE_IN_LARDER, WRONG_FOOD_IN_GROUP, NEED_MORE }

const ENERGY_ID := "energy"
const MAX_EXAMPLES_PER_GROUP := 2


class Finding extends RefCounted:
	var nutrient_id: String = ""
	var kind: Kind = Kind.NONE_IN_LARDER
	var low: int = 0
	var getting_by: int = 0
	var larder_food_ids: Array[String] = []
	var suggested_food_ids: Array[String] = []
	var suggested_group_ids: Array[String] = []


var week: int = 0
var villager_count: int = 0
var findings: Array[Finding] = []
## Nutrient ids every villager has Enough of (empty when there are no villagers).
var enough_for_all: Array[String] = []


static func build(week_number: int, villagers: Array[Villager], larder_food_ids: Array[String],
		db: NutritionDB) -> TribeReport:
	var r := TribeReport.new()
	r.week = week_number
	r.villager_count = villagers.size()
	if villagers.is_empty():
		return r
	for nutrient_id: String in db.nutrients:
		var low := 0
		var getting_by := 0
		for v: Villager in villagers:
			match v.band(nutrient_id):
				NutrientBand.Band.LOW:
					low += 1
				NutrientBand.Band.GETTING_BY:
					getting_by += 1
		if low == 0 and getting_by == 0:
			r.enough_for_all.append(nutrient_id)
			continue
		var f := _diagnose(nutrient_id, larder_food_ids, db)
		f.low = low
		f.getting_by = getting_by
		r.findings.append(f)
	return r


static func _diagnose(nutrient_id: String, larder_food_ids: Array[String], db: NutritionDB) -> Finding:
	var f := Finding.new()
	f.nutrient_id = nutrient_id
	if nutrient_id == ENERGY_ID:
		f.kind = Kind.NOT_ENOUGH_FOOD
		return f
	var nutrient: NutrientDef = db.nutrients[nutrient_id]

	var supplying_groups := SourceRule.groups_supplying(db, nutrient_id)
	var supplying_foods := SourceRule.foods_supplying(db, nutrient_id)

	# 1. A larder food already supplies it, but villagers are still short.
	# Villagers stop at their energy target, so more of the same food often
	# changes nothing; name the supplying groups the larder doesn't have yet.
	for food_id: String in larder_food_ids:
		if SourceRule.is_source(db.get_food(food_id), nutrient):
			f.larder_food_ids.append(food_id)
	if not f.larder_food_ids.is_empty():
		f.kind = Kind.NEED_MORE
		var larder_groups: Array[String] = []
		for food_id: String in larder_food_ids:
			larder_groups.append(db.get_food(food_id).group_id)
		for group_id: String in supplying_groups:
			if not larder_groups.has(group_id):
				f.suggested_group_ids.append(group_id)
		return f

	# 2. The larder has a group that supplies it, but not the right food from it.
	for food_id: String in larder_food_ids:
		var group_id := db.get_food(food_id).group_id
		if supplying_groups.has(group_id):
			f.larder_food_ids.append(food_id)
			if not f.suggested_group_ids.has(group_id):
				f.suggested_group_ids.append(group_id)
	if not f.suggested_group_ids.is_empty():
		f.kind = Kind.WRONG_FOOD_IN_GROUP
		f.suggested_group_ids.sort()
		for food_id: String in supplying_foods:
			if f.suggested_group_ids.has(db.get_food(food_id).group_id):
				f.suggested_food_ids.append(food_id)
		return f

	# 3. Nothing in the larder supplies it.
	f.kind = Kind.NONE_IN_LARDER
	f.suggested_group_ids = supplying_groups
	for group_id: String in supplying_groups:
		var examples := 0
		for food_id: String in supplying_foods:
			if examples < MAX_EXAMPLES_PER_GROUP and db.get_food(food_id).group_id == group_id:
				f.suggested_food_ids.append(food_id)
				examples += 1
	return f
