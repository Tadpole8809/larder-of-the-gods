class_name ConditionState
extends RefCounted
## Per-villager tracking for one ConditionDef: is it active, and how many
## consecutive days the store has been below / at-or-above the threshold.

enum Change { NONE, ONSET, RECOVERED }

var def: ConditionDef
var active: bool = false
var days_below: int = 0
var days_above: int = 0


func _init(condition: ConditionDef) -> void:
	def = condition


## Call once per simulated day with the end-of-day store level.
## Returns ONSET or RECOVERED on the day the state flips, otherwise NONE.
func update(store_level: float) -> Change:
	if store_level < def.threshold:
		days_below += 1
		days_above = 0
	else:
		days_above += 1
		days_below = 0

	if not active and days_below >= def.onset_days:
		active = true
		return Change.ONSET
	if active and days_above >= def.recovery_days:
		active = false
		return Change.RECOVERED
	return Change.NONE
