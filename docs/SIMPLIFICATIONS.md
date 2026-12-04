# Gameplay simplifications

Each entry describes a deliberate difference between the simulation and real physiology. Status is one of **Proposed**, **Accepted** or **Rejected** (Tad decides).

### S1. One "adult" villager, RDA = higher of the men's and women's values
**Real:** requirements differ by sex, age, pregnancy, lactation and smoking (smokers need +35 mg/day vitamin C).
**Game:** every villager uses one adult reference value (vitamin C 90 mg, thiamin 1.2 mg, vitamin A 900 mcg RAE). This is display-only for now; nothing in the rules uses it yet.
**Status:** Proposed.

### S2. 100% absorption
**Real:** vitamin C absorption is high at moderate intakes and drops at high doses, and carotenoids are converted to vitamin A at variable rates (already partly reflected by using RAE units).
**Game:** every mg on the plate goes into the store, up to `store_max`.
**Status:** Proposed.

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
**Status:** Proposed. **Decision needed.**

### S6. Fixed 100 g portions
**Real:** a medium orange is ~130 g and a serving of rice ~160 g cooked.
**Game:** every food portion is 100 g, so per-portion values equal USDA per-100 g values and are easy to check.
**Status:** Proposed.

### S7. Thiamin and vitamin A have stores but no disease yet
**Game:** they deplete and refill, but nothing happens when they run low. Their store sizes and loss rates are placeholders (TODO-VERIFY) until beriberi or night blindness is added.
**Status:** Proposed.
