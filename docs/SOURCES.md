# Data sources

Each key below is referenced from the `sources` field in `data/*.json`.

| Key | Source | Used for | Accessed |
|---|---|---|---|
| `usda_fdc_sr_legacy` | U.S. Department of Agriculture, Agricultural Research Service. FoodData Central, SR Legacy dataset. https://fdc.nal.usda.gov/ | All values in `foods.json` (per 100 g). Each food records its `fdc_id`. | 2026-12-04, via the FDC API |
| `ods_vitamin_c` | NIH Office of Dietary Supplements. *Vitamin C: Fact Sheet for Health Professionals*. Updated July 31, 2025. https://ods.od.nih.gov/factsheets/VitaminC-HealthProfessional/ | RDA (90 mg men / 75 mg women, 19+); total body content ~300 mg "at near scurvy" to ~2 g (`store_max`, scurvy `threshold`); scurvy signs can appear within ~1 month at intakes below ~10 mg/day. | 2026-12-04 |
| `ods_thiamin` | NIH Office of Dietary Supplements. *Thiamin: Fact Sheet for Health Professionals*. Updated February 9, 2023. https://ods.od.nih.gov/factsheets/Thiamin-HealthProfessional/ | RDA (1.2 mg men / 1.1 mg women, 19+); ~25–30 mg total body thiamin; short half-life. | 2026-12-04 |
| `ods_vitamin_a` | NIH Office of Dietary Supplements. *Vitamin A and Carotenoids: Fact Sheet for Health Professionals*. Updated March 10, 2025. https://ods.od.nih.gov/factsheets/VitaminA-HealthProfessional/ | RDA (900 mcg RAE men / 700 mcg RAE women, 19+); most vitamin A is stored in the liver. | 2026-12-04 |
| `baker_1971` | Baker EM, Hodges RE, et al. "Metabolism of 14C- and 3H-labeled L-ascorbic acid in human scurvy." *Am J Clin Nutr* 1971;24(4):444–454. | Vitamin C body-pool turnover of roughly 3% per day (`daily_loss_fraction`). **TODO-VERIFY: citation and figure not yet checked against the paper.** | not yet read |

The ODS fact sheets summarize the Institute of Medicine Dietary Reference Intakes, which are the primary source for the RDAs.
