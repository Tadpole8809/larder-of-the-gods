class_name NutrientBand
extends RefCounted
## Bands for a nutrient's 7-day average intake as a fraction of its daily target.
## Cut-offs are a game choice (SIMPLIFICATIONS S10).

enum Band { LOW, GETTING_BY, ENOUGH }

const ENOUGH_RATIO := 1.0
const GETTING_BY_RATIO := 0.7


static func for_ratio(ratio: float) -> Band:
	if ratio >= ENOUGH_RATIO:
		return Band.ENOUGH
	if ratio >= GETTING_BY_RATIO:
		return Band.GETTING_BY
	return Band.LOW


static func label(band: Band) -> String:
	match band:
		Band.ENOUGH:
			return "Enough"
		Band.GETTING_BY:
			return "Getting by"
	return "Low"
