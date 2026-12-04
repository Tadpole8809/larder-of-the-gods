# Gameplay simplifications

Each entry describes a deliberate difference between the simulation and real physiology. Status is one of **Proposed**, **Accepted** or **Rejected** (Tad decides), or **Planned** when a layer of the [roadmap](ROADMAP.md) turns it into a game mechanic. A Planned entry stays as described until that layer.

### S1. One "adult" villager, RDA = higher of the men's and women's values
**Real:** requirements differ by sex, age, pregnancy, lactation and smoking (smokers need +35 mg/day vitamin C).
**Game:** every villager uses one adult reference target per nutrient: the higher of the men's and women's adult values (for example iron 18 mg, the women's 19–50 RDA; vitamin C 90 mg, the men's RDA). These targets drive the nutrient bands.
**Status:** Planned: kept as is until layer 4 of the [roadmap](ROADMAP.md) lifts it.

### S2. 100% absorption
**Real:** how much of a nutrient the body absorbs depends on the food and the meal:
- vitamin C absorption is high at moderate intakes and drops at high doses;
- carotenoids are converted to vitamin A at variable rates (partly reflected by using RAE units);
- iron from plant foods (non-heme) is absorbed less well than iron from meat and fish (heme), and vitamin C eaten at the same meal improves it;
- calcium from spinach is poorly absorbed because spinach is high in oxalate. Spinach still counts as a calcium supplier in the game's labeling-based source rule (S12), and the weekly report can name it as an example.

**Game:** every amount on the plate counts in full toward intake (and toward the vitamin C store, up to `store_max`).
**Decided (Tad, 2026-12-04):** keep spinach as the plant calcium example for now, with this caveat. Adding a vegetable whose calcium is better absorbed (for example kale or bok choy) can be revisited later.
**Status:** Planned: kept as is until layer 2 of the [roadmap](ROADMAP.md) lifts it.

### S3. First-order depletion with a hard cap
**Real:** turnover rate varies with body pool size; at high intake, excess is excreted in urine.
**Game:** each day the store loses a fixed fraction (vitamin C: 3%), and intake above `store_max` (2,000 mg) is discarded. Steady state is intake ÷ loss fraction, so about 9 mg/day of vitamin C or less keeps the store below the 300 mg scurvy threshold. That matches the ODS figure of "below approximately 10 mg/day".
**Status:** Proposed.

### S4. Scurvy is on/off, with 7-day onset and recovery clocks
**Real:** signs develop gradually (fatigue first, then gum and skin changes), and recovery after vitamin C returns happens over days to weeks.
**Game:** scurvy starts after 7 days in a row below 300 mg and clears after 7 days in a row at or above it. There are no severity stages yet.
**Status:** Proposed.

### S5. Time to scurvy is slower than the ODS "within 1 month"
**Real (ODS):** signs can appear within about 1 month at under ~10 mg/day.
**Game:** a villager starting from a full store (1,500 mg) on a near-zero vitamin C menu gets scurvy on **day 64**.
**Options:** (a) keep it: the starting store is generous and real onset varies; (b) raise `daily_loss_fraction` to about 0.05; (c) start villagers at a lower store (about 800 mg).
**Status:** Planned: kept as is until layer 1 of the [roadmap](ROADMAP.md) lifts it.

### S6. Realistic household portions (replaces "fixed 100 g portions")
**Real:** people eat varied amounts.
**Game:** one portion is the household measure USDA lists for each food (1 cup cooked oatmeal, rice, lentils or chickpeas; 1 oz almonds or sunflower seeds; 1 medium potato, carrot or banana; 1 orange; 1 large egg; 1 cup milk; 3 oz salmon). Values are taken as listed, not halved or adjusted.
**Status:** Proposed.

### S7. Only vitamin C has a body store
**Real:** vitamin A (liver), iron (ferritin) and folate (about 15–30 mg, roughly half in the liver) are stored and buffer intake for weeks to months. Fiber is not stored. Protein is not stored as a reserve the way vitamins are.
**Game:** vitamin C keeps a body store because scurvy uses it. Every nutrient, vitamin C included, is also judged on its 7-day average intake. Stores for vitamin A, iron and folate are not modeled yet; they come with their deficiency conditions.
**Status:** Planned: kept as is until layer 3 of the [roadmap](ROADMAP.md) lifts it.

### S8. Our own six food groups
**Real:** guidelines group foods differently (MyPlate puts beans in both vegetables and protein foods, and nuts and seeds in protein foods; the 2025–2030 Dietary Guidelines use three tiers).
**Game:** six groups: grains, legumes, nuts and seeds, vegetables, fruits and animal foods (meat, fish, eggs and dairy). Potato counts as a vegetable; legumes are their own group.
**Status:** Proposed.

### S9. One 2,400 kcal energy target
**Real:** energy needs depend on age, size, sex and activity.
**Game:** every villager needs 2,400 kcal a day. Energy is presented as fuel for work and daily life, never in relation to body weight.
**Status:** Planned: kept as is until layer 4 of the [roadmap](ROADMAP.md) lifts it.

### S10. Band cut-offs
**Real:** RDAs cover the needs of about 97.5% of healthy people, so falling a bit short is not the same as being deficient.
**Game:** a 7-day average of 100% of target or more is **Enough**, 70–99% is **Getting by**, below 70% is **Low**. The 70% line is a game choice.
**Status:** Proposed.

### S11. No storage or spoilage
**Real:** food is stored, preserved and spoils.
**Game:** each source's portions are available for one day only; leftovers are discarded. Storage comes with seasons.
**Status:** Planned: kept as is until layer 1 of the [roadmap](ROADMAP.md) lifts it.

### S12. Labeling percentages applied to game portions
**Real:** 21 CFR 101.54 defines "good source" (10–19%) and "excellent source" (20% or more) against the Daily Value per reference amount customarily consumed.
**Game:** the same percentages are applied per game portion against our targets. This decides which foods and groups the weekly report names as suppliers. Energy is excluded.
**Status:** Proposed.

### S13. Source yields are game tuning
**Game:** every source produces 25 portions a day. This is a tuning number, not a real farm yield, chosen so that a six-slot larder can feed five villagers. It is enough for the success-criteria scenarios without adjustment.
**Status:** Planned: kept as is until layer 1 of the [roadmap](ROADMAP.md) lifts it.
