# Design: Balanced nutrition as the core of Larder of the Gods

Date: 2026-12-04 · Status: approved by Tad 2026-12-04

## Intent

Larder of the Gods should teach **how a varied diet comes together**: which kinds of food supply which nutrients, and why variety across them covers what a body needs. Deficiency diseases stay, but only as the long-term consequence of a gap. They are no longer the point of the game.

The audience is the general public. The game is also Tad's portfolio piece, aimed at a food science / R&D career, so the nutrition must be accurate, cited and free of diet-culture framing.

**What a player should take away:** "Each kind of food brings something different. A larder heavy in one kind can fill everyone up and still leave them short. Legumes, for example, bring protein, fiber, folate and iron." Players should be able to say roughly which food groups cover which nutrients.

## Goals

1. The player's main lever is the **larder**, meaning which food sources the tribe has. The feedback teaches in terms of food groups, and the nutrient detail is one click deeper.
2. Eight nutrients, chosen so that no single group covers all of them.
3. Feedback in plain language: what's short, and which groups would cover it.
4. All rules stay headless and tested, extending the existing `src/sim/` core.

## Non-goals (for now)

- Excess and limits (sodium, added sugar, saturated fat). The game only ever says "not enough X".
- Calorie counting, body weight, BMI, body size.
- Special diets (vegan, allergies), life stages (children, pregnancy, older adults), sex differences. One reference adult (S1).
- Supplements and fortification.
- Cooking losses, absorption differences, nutrient interactions (pairings are a possible later layer, approach C).
- Seasons, storage and spoilage. These are the **next** slice after this one; see Roadmap.
- Graphics, UI, villager movement, the work and economy loop.

## Anti-goals (failure even if it works)

- Any food labeled or treated as good, bad, junk, clean or cheat. Every food contributes something.
- Moralizing, shame, or weight-focused language anywhere, including code comments that end up in player text.
- Teaching something false, including false precision presented as fact.
- Tying the game's message to one political edition of a guideline.

## Approaches considered

**Game structure (Tad picked A):**
- **A. Food groups on the surface, nutrients underneath (picked).** It teaches the transferable pattern (variety across groups), fits the "larder" title and god-game role, and reuses the existing core as the underneath layer.
- B. Nutrient meters first. Precise, but plays like a spreadsheet and teaches numbers rather than patterns.
- C. Pairing discovery (beans plus grains, vitamin C plus plant iron). Memorable, but needs amino-acid and absorption modeling and is too narrow to carry the game. Kept as a possible later layer on top of A.

**Food-group framework (Tad picked 1):**
1. **Our own six groups, defined by what each contributes, with targets from the DRIs (picked).** Neutral, stable across guideline editions, and honest about being a teaching simplification (documented as S8).
2. US Dietary Guidelines 2025–2030 "New Pyramid" as written. Current and official, but its framing ("Real Food Wins", processed food "destroys" health) and its 1.2–1.6 g/kg protein target conflict with the project's framing rules and with the DRI protein RDA.
3. 2020–2025 MyPlate groups. Neutral but superseded.

SOURCES.md records how both DGA editions group foods, as context.

## Design

### Food groups (6)

Each group is a data entry. Its "typically supplies" text is **computed from the food data** (see "Source rule" below), not hand-written, so it can't drift from the numbers.

| Group | Examples (candidates) |
|---|---|
| Grains | oats, whole-wheat bulgur, white rice |
| Legumes | lentils, chickpeas |
| Nuts and seeds | almonds, sunflower seeds |
| Vegetables | carrot, spinach or kale, potato |
| Fruits | orange, a berry or banana |
| Animal foods | eggs, milk, fish |

Group membership is a game choice. Potato counts as a vegetable, and legumes are their own group rather than split between "protein" and "vegetables" as MyPlate does. Each such choice goes in SIMPLIFICATIONS as S8.

### Nutrients (8)

Energy, protein, fiber, vitamin C, vitamin A, folate, iron, calcium. **Thiamin is removed** because it isn't one of the eight and its values were placeholders.

Daily targets for one reference adult come from the DRIs (adult 19–50, higher of the men's and women's values, per S1). The values below are from memory and **must be checked against NASEM/ODS before entry, with anything unconfirmed marked TODO-VERIFY**:

| Nutrient | Target | Basis |
|---|---|---|
| Energy | 2,400 kcal | Estimated Energy Requirement varies with size and activity. This is a stated game choice (S9). |
| Protein | 56 g | RDA (men) |
| Fiber | 38 g | AI (men, 14 g/1,000 kcal) |
| Vitamin C | 90 mg | RDA (men) |
| Vitamin A | 900 mcg RAE | RDA (men) |
| Folate | 400 mcg DFE | RDA |
| Iron | 18 mg | RDA (women 19–50; higher than men's 8 mg) |
| Calcium | 1,000 mg | RDA |

Energy is described to players as **fuel for work and daily life**, never in relation to body weight.

### How nutrient status is tracked

- **Rolling intake (all 8 nutrients):** each villager keeps the last 7 days of intake. The 7-day average, as a percentage of target, sets a band:
  - **Enough:** 100% or more
  - **Getting by:** 70–99%
  - **Low:** under 70%

  The band cut-offs are a game choice (S10).
- **Body store (vitamin C only, for now):** the existing store model stays for vitamin C because scurvy depends on it. Other stored nutrients (vitamin A, iron) may get stores later when their diseases are added. Until then they use rolling intake only.
- **Vitality** = the number of nutrients in the Enough band (0–8). In this slice it's computed and reported only. Effects on work and mood come with the flat-screen slice.

### Larder and food sources

- A **food source** produces a fixed number of portions of one food per day. Examples: a lentil plot gives 10 lentil portions a day; a henhouse gives 5 egg portions a day.
- The larder has a fixed number of **slots** (6 in v1). Choosing which sources fill the slots is the player's decision. In this headless slice that choice is a scenario config.
- Each food has a **realistic portion size** (for example ½ cup cooked lentils, 1 medium orange), replacing the fixed 100 g portions of S6. Values come from USDA FDC portion data. This is needed because energy now limits how much a villager eats.
- Production goes into the day's stock. Leftovers are discarded at the end of the day: no storage or spoilage until the seasons slice (S11).
- **Yields are data, per source type** *(builder-check call)*: they live in `data/sources.json` and are documented openly as game tuning (S13), not as real agricultural figures. Scenarios choose which sources fill the slots, never the yields.
- **Food can run short.** When it does, villagers stop eating when the stock is empty, and energy shows as short. Turn order is rotated by the seeded RNG each day so no villager is always last. Success criteria 1–3 use larders with enough total food. A separate test covers the shortage case.

### Eating rule

Each day, villagers take turns drawing one portion at a time from the stock. Each one picks the in-stock group they've eaten least of today, with ties broken by seeded RNG. They stop when they reach their energy target or the stock runs out.

Why: it's simple, fair across villagers, and mirrors a real truth. If the larder is mostly one group, villagers fill up on it and are still short of other nutrients. "A full plate can still be missing something" emerges from the rules without being scripted.

### Source rule (what "a group supplies X" means)

We use the US food-labeling definitions from 21 CFR 101.54: one portion is a **good source** of a nutrient if it gives 10–19% of the Daily Value, and an **excellent source** at 20% or more. (Our target table replaces the DV; this is noted in S12.) A group supplies a nutrient if at least one of its foods in the data is a good or excellent source. This is computed, not hand-written.

**Energy is excluded from the source rule** *(builder-check call)*. The labeling rule has no calorie definition, and energy is about quantity: every food supplies some. An energy shortfall is reported as "the larder doesn't produce enough food for everyone", with no group named.

### Weekly tribe report

Every 7 days the simulation produces a report as plain data, which a formatter turns into text. Example:

```
Week 6
  Iron: low for 4 of 5 villagers. Folate: low for 4 of 5.
  Legumes and vegetables supply both. Your larder has no legumes.
  Everyone is getting enough energy, protein and vitamin C.
```

For each nutrient that is short, the report checks the **foods actually in the larder**, not the whole group *(builder-check call)*, and picks one of three messages:
- **No food in the larder supplies it.** Name the groups (and example foods from the data) that do. For example: "Legumes (lentils, chickpeas) and vegetables (spinach) supply iron. Your larder has none of them."
- **The larder has a group, but not the right food from it.** Name the specific food. For example: "Your vegetables (carrot) don't supply much folate. Spinach does."
- **The larder has a supplying food, but not enough of it.** Name it and suggest more. For example: "Lentils supply iron. More lentil portions would help." Suggesting more of something you already have counts as adding variety.

Copy rules:
- Name what is short and which groups supply it.
- Never call a food or group bad, and never suggest removing a food.
- Suggest *adding* variety.

### Deficiency conditions

Scurvy stays as it is (vitamin C store below 300 mg for 7 days). Other conditions (iron-deficiency anemia, night blindness) are later data entries, not part of this slice.

## Constraints

- Godot 4.7, static GDScript, `RefCounted` sim classes with no Nodes, GUT tests, headless CI. All existing locked decisions hold except the two changed below.
- Data rules: USDA FoodData Central for food values, NASEM DRIs / NIH ODS for targets, everything cited, TODO-VERIFY for anything unconfirmed, and every simplification documented with a status.
- Randomness only through the simulation's seeded RNG.

## Changes to locked decisions (CLAUDE.md)

- "Disease scope v1: deficiency diseases only" stays. The *focus* sentence changes to "teach balanced nutrition through food-group variety; deficiencies are consequences".
- "Out of scope: multiple diseases" stays for this slice.
- "1 villager" becomes a tribe of 5 in the simulation.

## Simplifications to add (docs/SIMPLIFICATIONS.md)

- **S6** is replaced by realistic portions.
- **S8:** our own six groups and their membership.
- **S9:** a single 2,400 kcal energy target.
- **S10:** band cut-offs.
- **S11:** no storage; leftovers discarded.
- **S12:** good/excellent-source percentages applied to our targets instead of the DV.

- **S13:** source yields are game tuning.

S1–S5 stay. S5 (scurvy timing) is deferred to the seasons slice.

Approving this document approves the locked-decision changes above and the thiamin removal. The implementation updates CLAUDE.md and SIMPLIFICATIONS.md as ordinary tasks.

## Success criteria for this slice

Run headless, scenario reports must show:
1. **Grains-only larder** (grains group only; potato is a vegetable and is excluded): energy Enough, and several nutrients (at least vitamin C, vitamin A, calcium) Low. The report names the missing groups.
2. **Varied larder (one source per group):** most or all nutrients Enough.
3. **Same larder, different seeds:** same bands. Results must not hinge on RNG.

All with GUT tests covering the rolling bands, the eating rule, the source rule, vitality, and report content (including a test that the report text never contains "bad", "junk", "unhealthy" or "cheat").

## Roadmap after this slice

1. Seasons, storage and spoilage. This is where variety becomes a real puzzle, and where S5 (scurvy timing) and vitamin C storage losses get decided.
2. Flat-screen prototype: larder slots and food sources as placeholder shapes, villagers showing vitality, using the `select`, `grab` and `place` actions. Web export.
3. More conditions and pairing lessons (approach C), more foods.
4. VR, last.

## Left to the builder

- The exact 12 foods, within the group table and these rules:
  - every group has at least one food that is a good source of something;
  - no group covers all eight nutrients;
  - values from FDC SR Legacy or Foundation records.
- Class names and file layout, keeping `src/sim/` free of Nodes.
- Report text formatting beyond the copy rules.
- Migrating the existing tests and the 100-day report to the new model.
