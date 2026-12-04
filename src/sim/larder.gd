class_name Larder
extends RefCounted
## The tribe's food supply: up to SLOT_COUNT food sources, each producing a
## fixed number of portions per day. Choosing the sources is the player's lever.

const SLOT_COUNT := 6

var slots: Array[SourceDef] = []


## Adds a source to the next free slot. Returns false (and changes nothing) when full.
func add_source(source: SourceDef) -> bool:
	if slots.size() >= SLOT_COUNT:
		return false
	slots.append(source)
	return true


## Today's production: food id -> portions, summed over all slots.
func produce_day() -> Dictionary[String, int]:
	var stock: Dictionary[String, int] = {}
	for s: SourceDef in slots:
		stock[s.food_id] = stock.get(s.food_id, 0) + s.portions_per_day
	return stock


## Unique food ids this larder produces, sorted.
func food_ids() -> Array[String]:
	var out: Array[String] = []
	for s: SourceDef in slots:
		if not out.has(s.food_id):
			out.append(s.food_id)
	out.sort()
	return out
