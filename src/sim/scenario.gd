class_name Scenario
extends RefCounted
## Named starting setups (larder sources + villager count) from data/scenarios.json,
## used by tests and the text report. A scenario never changes yields.

const DEFAULT_PATH := "res://data/scenarios.json"
const VILLAGER_NAMES: Array[String] = ["Ana", "Bo", "Cai", "Dee", "Eli", "Fen", "Gus", "Hal"]


## scenario id -> scenario Dictionary.
static func load_all(path: String = DEFAULT_PATH) -> Dictionary:
	var out := {}
	for entry: Variant in DataUtil.load_json_dict(path).get("scenarios", []):
		if entry is Dictionary:
			var d := entry as Dictionary
			out[str(d.get("id", ""))] = d
	return out


static func build(db: NutritionDB, scenario: Dictionary, seed_value: int) -> Simulation:
	var sim := Simulation.new(db, seed_value)
	for source_id: Variant in scenario.get("source_ids", []):
		var source: SourceDef = db.sources.get(str(source_id))
		if source == null:
			push_error("Scenario '%s': unknown source '%s'" % [scenario.get("id", ""), source_id])
			continue
		sim.larder.add_source(source)
	var count := int(scenario.get("villagers", 0))
	for i: int in count:
		sim.add_villager(VILLAGER_NAMES[i % VILLAGER_NAMES.size()])
	return sim
