# Data sources

Each key below is referenced from the `sources` field in `data/*.json`.

| Key | Source | Used for | Accessed |
|---|---|---|---|
| `usda_fdc_sr_legacy` | U.S. Department of Agriculture, Agricultural Research Service. FoodData Central, SR Legacy dataset. https://fdc.nal.usda.gov/ | All values in `foods.json` (per 100 g) and portion weights (`food_portion`). Each food records its `fdc_id`. | 2026-12-04, from the FDC API and the official SR Legacy CSV download (`FoodData_Central_sr_legacy_food_csv_2018-04.zip`) |
| `ods_vitamin_c` | NIH Office of Dietary Supplements. *Vitamin C: Fact Sheet for Health Professionals*. Updated July 31, 2025. https://ods.od.nih.gov/factsheets/VitaminC-HealthProfessional/ | RDA (90 mg men / 75 mg women, 19+); total body content ~300 mg "at near scurvy" to ~2 g (`store_max`, scurvy `threshold`); scurvy signs can appear within ~1 month at intakes below ~10 mg/day. | 2026-12-04 |
| `ods_vitamin_a` | NIH Office of Dietary Supplements. *Vitamin A and Carotenoids: Fact Sheet for Health Professionals*. Updated March 10, 2025. https://ods.od.nih.gov/factsheets/VitaminA-HealthProfessional/ | RDA (900 mcg RAE men / 700 mcg RAE women, 19+); most vitamin A is stored in the liver. | 2026-12-04 |
| `ods_folate` | NIH Office of Dietary Supplements. *Folate: Fact Sheet for Health Professionals*. Updated November 30, 2022. https://ods.od.nih.gov/factsheets/Folate-HealthProfessional/ | RDA 400 mcg DFE (men and women 19+). | 2026-12-04 |
| `ods_iron` | NIH Office of Dietary Supplements. *Iron: Fact Sheet for Health Professionals*. Updated September 4, 2025. https://ods.od.nih.gov/factsheets/Iron-HealthProfessional/ | RDA 8 mg (men 19–50) / 18 mg (women 19–50). | 2026-12-04 |
| `ods_calcium` | NIH Office of Dietary Supplements. *Calcium: Fact Sheet for Health Professionals*. Updated June 22, 2026. https://ods.od.nih.gov/factsheets/Calcium-HealthProfessional/ | RDA 1,000 mg (men and women 19–50). | 2026-12-04 |
| `nasem_dri` | National Academies of Sciences, Engineering, and Medicine. *Dietary Reference Intakes* (macronutrients: protein RDA 0.8 g/kg; fiber AI 14 g per 1,000 kcal). | Protein (56 g) and fiber (38 g) targets. **TODO-VERIFY: not yet checked against the DRI tables.** | not yet read |
| `usda_cfr_101_54` | 21 CFR 101.54, Nutrient content claims for "good source," "high," "more," and "high potency." eCFR, up to date as of 12/02/2026. https://www.ecfr.gov/current/title-21/chapter-I/subchapter-B/part-101/subpart-D/section-101.54 | "High"/"excellent source of": 20% or more of the RDI or DRV per reference amount customarily consumed; "good source": 10–19%. Used by the source rule, applied per game portion against our targets (SIMPLIFICATIONS S12). | 2026-12-04 |
| `baker_1971` | Baker EM, Hodges RE, et al. "Metabolism of 14C- and 3H-labeled L-ascorbic acid in human scurvy." *Am J Clin Nutr* 1971;24(4):444–454. | Vitamin C body-pool turnover of roughly 3% per day (`daily_loss_fraction`). **TODO-VERIFY: citation and figure not yet checked against the paper.** | not yet read |

The ODS fact sheets summarize the Institute of Medicine Dietary Reference Intakes, which are the primary source for the RDAs.

## Context: how US guidelines group foods

The game's six groups are our own (SIMPLIFICATIONS S8). For comparison:
- **Dietary Guidelines for Americans 2020–2025 (MyPlate):** fruits, vegetables (including a "beans, peas and lentils" subgroup), grains, dairy, protein foods (including nuts, seeds and soy).
- **Dietary Guidelines for Americans 2025–2030 ("New Pyramid", https://realfood.gov):** three tiers: protein, dairy and healthy fats; vegetables and fruits; whole grains. Accessed 2026-12-04.
