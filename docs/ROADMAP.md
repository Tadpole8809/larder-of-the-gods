# Roadmap

Approved by Tad on 2026-12-04.

The game gets harder by lifting its own simplifications (see [SIMPLIFICATIONS.md](SIMPLIFICATIONS.md)) one layer at a time. Each layer teaches one new idea and builds on the layer before it. Each layer gets its own design doc and plan when it starts.

## Next: flat-screen prototype (on layer 0)

Before adding any layer, make layer 0 playable as a web build: pick up to six food sources, run the weeks, read the tribe report. A playable demo is worth more to the portfolio than a deeper headless simulation, and it gives every later layer something real to test against.

## Layers

| Layer | Teaches | Adds | Lifts |
|---|---|---|---|
| 0 (done) | **Variety.** Different food groups supply different nutrients; one of each covers the basics. | Six groups, larder, bands, weekly report. | — |
| 1 | **Planning across the year.** Variety has to last through the seasons. | Seasons; sources produce only in some of them; storage; spoilage (dried grains, legumes, nuts and seeds keep, fresh greens and fruit don't). Winter is the vitamin C squeeze. | S5, S11, S13 |
| 2 | **Pairing.** How foods are combined matters, not just which foods. | Absorption: vitamin C at the same meal improves non-heme iron absorption; spinach's calcium is poorly absorbed (oxalate). | S2 |
| 3 | **Slow consequences.** Gaps catch up gradually; the body buffers some nutrients. | Body stores for vitamin A, iron and folate, and their deficiency conditions (for example night blindness, iron-deficiency anemia). **Needs Tad to unlock "multiple diseases"**, which CLAUDE.md lists as out of scope. | S7 (and S4's on/off scurvy, if severity stages come with it) |
| 4 | **Needs change across life.** | Villagers of different life stages (children, older adults, pregnancy), with their own DRI targets; energy needs by type of work folded in here. | S1, S9 |

Layer 2 comes after layer 1 on purpose: once winter makes vitamin C scarce, pairing it with iron foods becomes a real trade-off.

## Stays as fixed rules

These define how the game scores and teaches, so they don't change between layers: band cut-offs (S10), our six food groups (S8), and the "good source" rule (S12).

## Cut

- A separate energy-by-activity layer: it adds tuning without teaching much nutrition. Folded into layer 4 instead.

## Rules every layer keeps

The content rules in CLAUDE.md apply to every layer. Values come from USDA FoodData Central and the NIH ODS / DRIs, nothing is guessed, and player text only ever says "not enough X" and suggests adding variety. Diseases stay limited to deficiency diseases.
