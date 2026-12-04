extends GutTest
## Scurvy starts after the vitamin C store stays below threshold for onset_days,
## and resolves after it stays at/above threshold for recovery_days.
## Fixture: start 1000, lose 10%/day, threshold 300, onset 3 days, recovery 2 days.
## With no food the store first drops below 300 on day 12 (1000 * 0.9^12 = 282).

var db: NutritionDB
var v: Villager


func before_each() -> void:
	db = TestFixtures.db()
	v = Villager.new(db, "Ana")


## Eat `menu` every day for `days` days. Returns the condition events.
func _live_days(menu: Array[String], days: int) -> Array[String]:
	var events: Array[String] = []
	for d: int in days:
		for food_id: String in menu:
			v.eat(db.get_food(food_id))
		events.append_array(v.end_day())
	return events


func _fast(days: int) -> Array[String]:
	return _live_days([] as Array[String], days)


func test_no_scurvy_while_store_is_high() -> void:
	_fast(11)
	assert_false(v.has_condition("scurvy"))


func test_no_scurvy_before_onset_days_elapse() -> void:
	_fast(13)  # below threshold on days 12 and 13 only
	assert_false(v.has_condition("scurvy"))


func test_scurvy_onset_after_onset_days_below_threshold() -> void:
	var events := _fast(14)  # below on days 12, 13, 14
	assert_true(v.has_condition("scurvy"))
	assert_has(events, "scurvy:onset")


func test_onset_event_fires_only_once() -> void:
	var events := _fast(60)
	assert_eq(events.count("scurvy:onset"), 1)


func test_brief_dip_does_not_trigger_scurvy() -> void:
	_fast(13)  # two days below
	_live_days(["big_fruit", "big_fruit", "big_fruit", "big_fruit"] as Array[String], 5)
	assert_false(v.has_condition("scurvy"))


func test_recovery_after_intake_restored() -> void:
	_fast(20)
	assert_true(v.has_condition("scurvy"), "precondition: scurvy active")
	var menu: Array[String] = ["big_fruit", "big_fruit", "big_fruit"]  # 300 mg/day
	var events := _live_days(menu, 1)
	assert_true(v.has_condition("scurvy"), "one day above threshold is not enough")
	events.append_array(_live_days(menu, 1))
	assert_false(v.has_condition("scurvy"))
	assert_has(events, "scurvy:recovered")


func test_insufficient_intake_does_not_cure() -> void:
	_fast(20)
	# Eating, but foods with no vitamin C: a full plate does not prevent scurvy.
	_live_days(["grain", "grain", "grain"] as Array[String], 30)
	assert_true(v.has_condition("scurvy"))


func test_scurvy_can_recur() -> void:
	_fast(20)
	_live_days(["big_fruit", "big_fruit", "big_fruit"] as Array[String], 10)
	assert_false(v.has_condition("scurvy"))
	var events := _fast(40)
	assert_true(v.has_condition("scurvy"))
	assert_has(events, "scurvy:onset")
