class_name DataUtil
extends RefCounted
## Small helpers for turning untyped JSON values into typed GDScript values.


static func to_string_array(value: Variant) -> Array[String]:
	var out: Array[String] = []
	if value is Array:
		for item: Variant in value:
			out.append(str(item))
	return out


## Reads a JSON file and returns the top-level Dictionary.
## Returns an empty Dictionary and pushes an error if the file is missing or invalid.
static func load_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("Data file not found: %s" % path)
		return {}
	var text := FileAccess.get_file_as_string(path)
	var json := JSON.new()
	var err := json.parse(text)
	if err != OK:
		push_error("JSON parse error in %s at line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	if not (json.data is Dictionary):
		push_error("Top level of %s must be an object" % path)
		return {}
	return json.data as Dictionary
