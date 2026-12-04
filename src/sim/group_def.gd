class_name GroupDef
extends RefCounted
## A food group (e.g. Legumes), loaded from data/groups.json.
## What a group "supplies" is computed from its foods (see SourceRule), not stored here.

var id: String = ""
var display_name: String = ""
var todo_verify: Array[String] = []


static func from_dict(d: Dictionary) -> GroupDef:
	var g := GroupDef.new()
	g.id = str(d.get("id", ""))
	g.display_name = str(d.get("display_name", g.id))
	g.todo_verify = DataUtil.to_string_array(d.get("todo_verify", []))
	return g


func validate() -> Array[String]:
	var errors: Array[String] = []
	if id.is_empty():
		errors.append("group has no id")
	return errors
