class_name IntakeHistory
extends RefCounted
## The last WINDOW_DAYS days of one villager's intake (nutrient id -> amount).
## Averages cover recorded days only, so the first week is judged on what exists.

const WINDOW_DAYS := 7

var _days: Array[Dictionary] = []


func add_day(intake: Dictionary[String, float]) -> void:
	_days.append(intake.duplicate())
	while _days.size() > WINDOW_DAYS:
		_days.pop_front()


## Mean daily intake over recorded days; 0.0 when nothing is recorded.
func average(nutrient_id: String) -> float:
	if _days.is_empty():
		return 0.0
	var total := 0.0
	for day: Dictionary in _days:
		total += float(day.get(nutrient_id, 0.0))
	return total / _days.size()


func recorded_days() -> int:
	return _days.size()
