extends GutTest
## The larder holds up to 6 food sources and produces their portions each day.

var db: NutritionDB


func before_each() -> void:
	db = TestFixtures.db()


func test_seventh_source_rejected() -> void:
	var larder := Larder.new()
	for i: int in 6:
		assert_true(larder.add_source(db.sources["grain_field"]))
	assert_false(larder.add_source(db.sources["bean_plot"]))
	assert_eq(larder.slots.size(), 6)


func test_duplicate_sources_sum() -> void:
	var larder := Larder.new()
	larder.add_source(db.sources["bean_plot"])
	larder.add_source(db.sources["bean_plot"])
	assert_eq(larder.produce_day(), {"bean": 20} as Dictionary[String, int])


func test_food_ids_unique_sorted() -> void:
	var larder := Larder.new()
	larder.add_source(db.sources["grain_field"])
	larder.add_source(db.sources["bean_plot"])
	larder.add_source(db.sources["grain_field"])
	assert_eq(larder.food_ids(), ["bean", "grain"] as Array[String])


func test_empty_larder_produces_nothing() -> void:
	assert_true(Larder.new().produce_day().is_empty())
