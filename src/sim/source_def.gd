class_name SourceDef
extends RefCounted
## A food source the player can place in a larder slot (e.g. a lentil plot),
## loaded from data/sources.json. Yields are game tuning (SIMPLIFICATIONS S13).

var id: String = ""
var display_name: String = ""
var food_id: String = ""
var portions_per_day: int = 0
var todo_verify: Array[String] = []


static func from_dict(d: Dictionary) -> SourceDef:
	var s := SourceDef.new()
	s.id = str(d.get("id", ""))
	s.display_name = str(d.get("display_name", s.id))
	s.food_id = str(d.get("food_id", ""))
	s.portions_per_day = int(d.get("portions_per_day", 0))
	s.todo_verify = DataUtil.to_string_array(d.get("todo_verify", []))
	return s


func validate(known_foods: Array[String]) -> Array[String]:
	var errors: Array[String] = []
	if id.is_empty():
		errors.append("source has no id")
	if not known_foods.has(food_id):
		errors.append("source '%s': unknown food '%s'" % [id, food_id])
	if portions_per_day < 1:
		errors.append("source '%s': portions_per_day must be >= 1" % id)
	return errors
