class_name ReportText
extends RefCounted
## Turns a TribeReport into player-facing text.
## Copy rules: name what's short and which groups supply it; never call a food
## bad, never suggest removing a food, never mention weight; suggest adding variety.


static func format(report: TribeReport, db: NutritionDB) -> String:
	var lines: Array[String] = ["Week %d" % report.week]
	for f: TribeReport.Finding in report.findings:
		var nutrient: NutrientDef = db.nutrients[f.nutrient_id]
		lines.append("  " + _status_line(nutrient, f, report.villager_count))
		lines.append("    " + _advice_line(nutrient, f, db))
	if not report.enough_for_all.is_empty():
		var names: Array[String] = []
		for nutrient_id: String in report.enough_for_all:
			names.append(_lower_first(db.nutrients[nutrient_id].display_name))
		lines.append("  Everyone is getting enough %s." % _join(names))
	return "\n".join(lines)


static func _status_line(nutrient: NutrientDef, f: TribeReport.Finding, n: int) -> String:
	var name := _upper_first(nutrient.display_name)
	if f.low == 0:
		return "%s: getting by for %d of %d." % [name, f.getting_by, n]
	if f.getting_by == 0:
		return "%s: low for %d of %d." % [name, f.low, n]
	return "%s: low for %d of %d, getting by for %d." % [name, f.low, n, f.getting_by]


static func _advice_line(nutrient: NutrientDef, f: TribeReport.Finding, db: NutritionDB) -> String:
	var nutrient_name := _lower_first(nutrient.display_name)
	match f.kind:
		TribeReport.Kind.NOT_ENOUGH_FOOD:
			return "The larder doesn't produce enough food for everyone. More food sources would help."
		TribeReport.Kind.NEED_MORE:
			var have := "%s %s %s." % [
				_upper_first(_join(_food_names(f.larder_food_ids, db))),
				_supply(f.larder_food_ids.size()), nutrient_name]
			if f.suggested_group_ids.is_empty():
				return have + " More portions would help."
			return have + " %s also %s it; adding %s would help." % [
				_upper_first(_join(_group_names(f.suggested_group_ids, db))),
				_supply(f.suggested_group_ids.size()),
				"it" if f.suggested_group_ids.size() == 1 else "them"]
		TribeReport.Kind.WRONG_FOOD_IN_GROUP:
			return "Your %s (%s) don't supply much %s. %s %s." % [
				_lower_first(_join(_group_names(f.suggested_group_ids, db))),
				_join(_food_names(f.larder_food_ids, db)), nutrient_name,
				_upper_first(_join(_food_names(f.suggested_food_ids, db))),
				"does" if f.suggested_food_ids.size() == 1 else "do"]
	# NONE_IN_LARDER
	if f.suggested_group_ids.is_empty():
		return "No food in the larder supplies %s." % nutrient_name
	return "%s %s %s (for example %s). Your larder has none of them." % [
		_upper_first(_join(_group_names(f.suggested_group_ids, db))),
		_supply(f.suggested_group_ids.size()), nutrient_name,
		_join(_food_names(f.suggested_food_ids, db))]


static func _food_names(ids: Array[String], db: NutritionDB) -> Array[String]:
	var out: Array[String] = []
	for id: String in ids:
		out.append(_lower_first(db.get_food(id).display_name))
	return out


static func _group_names(ids: Array[String], db: NutritionDB) -> Array[String]:
	var out: Array[String] = []
	for id: String in ids:
		out.append(_lower_first(db.groups[id].display_name))
	return out


## Verb agreement: "Oatmeal supplies", "Fruits and vegetables supply".
static func _supply(count: int) -> String:
	return "supplies" if count == 1 else "supply"


## "a", "a and b", "a, b and c". Uses an Oxford comma ("a, b and c, and d")
## when any item itself contains " and ", so "nuts and seeds" stays readable.
static func _join(items: Array[String]) -> String:
	if items.size() <= 1:
		return "".join(items)
	var last_sep := " and "
	if items.size() > 2:
		for item: String in items:
			if item.contains(" and "):
				last_sep = ", and "
	return ", ".join(items.slice(0, items.size() - 1)) + last_sep + items[-1]


static func _lower_first(s: String) -> String:
	return s.left(1).to_lower() + s.substr(1) if not s.is_empty() else s


static func _upper_first(s: String) -> String:
	return s.left(1).to_upper() + s.substr(1) if not s.is_empty() else s
