extends GutTest
## Scurvy starts after the vitamin C store stays below threshold for onset_days,
## and resolves after it stays at/above threshold for recovery_days.
## Fixture: start 1000, lose 10%/day, threshold 300, onset 3 days, recovery 2 days.
## With no food the store first drops below 300 on day 12 (1000 * 0.9^12 = 282).

var db: NutritionDB
var sim: Simulation
var v: Villager


func before_each() -> void:
	db = TestFixtures.db()
	sim = Simulation.new(db)
	v = sim.add_villager("Ana")


func test_no_scurvy_while_store_is_high() -> void:
	sim.run_days(11)
	assert_false(v.has_condition("scurvy"))


func test_no_scurvy_before_onset_days_elapse() -> void:
	sim.run_days(13)  # below threshold on days 12 and 13 only
	assert_false(v.has_condition("scurvy"))


func test_scurvy_onset_after_onset_days_below_threshold() -> void:
	var events := sim.run_days(14)  # below on days 12, 13, 14
	assert_true(v.has_condition("scurvy"))
	assert_has(events, "Ana: scurvy:onset")


func test_onset_event_fires_only_once() -> void:
	var events := sim.run_days(60)
	assert_eq(events.count("Ana: scurvy:onset"), 1)


func test_brief_dip_does_not_trigger_scurvy() -> void:
	sim.run_days(13)  # two days below
	var menu: Array[String] = ["big_fruit", "big_fruit", "big_fruit", "big_fruit"]
	sim.set_menu(v, menu)  # back above threshold before the 3rd day
	sim.run_days(5)
	assert_false(v.has_condition("scurvy"))


func test_recovery_after_intake_restored() -> void:
	sim.run_days(20)
	assert_true(v.has_condition("scurvy"), "precondition: scurvy active")
	var menu: Array[String] = ["big_fruit", "big_fruit", "big_fruit"]  # 300 mg/day
	sim.set_menu(v, menu)
	var events := sim.run_days(1)
	assert_true(v.has_condition("scurvy"), "one day above threshold is not enough")
	events.append_array(sim.run_days(1))
	assert_false(v.has_condition("scurvy"))
	assert_has(events, "Ana: scurvy:recovered")


func test_insufficient_intake_does_not_cure() -> void:
	sim.run_days(20)
	# Eating, but foods with no vitamin C: a full plate does not prevent scurvy.
	var low_menu: Array[String] = ["grain", "grain", "grain"]
	sim.set_menu(v, low_menu)
	sim.run_days(30)
	assert_true(v.has_condition("scurvy"))


func test_scurvy_can_recur() -> void:
	sim.run_days(20)
	var menu: Array[String] = ["big_fruit", "big_fruit", "big_fruit"]
	sim.set_menu(v, menu)
	sim.run_days(10)
	assert_false(v.has_condition("scurvy"))
	var empty: Array[String] = []
	sim.set_menu(v, empty)
	var events := sim.run_days(40)
	assert_true(v.has_condition("scurvy"))
	assert_has(events, "Ana: scurvy:onset")
