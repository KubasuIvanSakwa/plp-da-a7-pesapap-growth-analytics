# PesaPap Growth Analytics Memo: Onboarding Flow Rollout & H1 Platform Performance

**To:** Head of Growth, PesaPap  
**From:** Growth Analytics Team  
**Subject:** Recommendation to Roll Out Simplified Onboarding Screen (Experiment Group B)

## Result
In our randomized A/B test across **3,000** new PesaPap signups, the simplified onboarding screen (**Group B**) increased conversion from **[A_CR]%** (`[C_A]` / `[N_A]` users) to **[B_CR]%** (`[C_B]` / `[N_B]` users)—an absolute lift of **+[ABS_LIFT] percentage points** and a **+[REL_LIFT]% relative lift** ($\chi^2 = [CHI2]$, $p = [P_VAL]$; 95% CI: `+[CI_LOW]` to `+[CI_HIGH]` pp). Both groups were balanced across sample size, county, and acquisition channel.

## Impact
Across our clean baseline of **[VALID_TXNS]** post-signup transactions, PesaPap generated **KES [TOTAL_GTV]** in Gross Transaction Value (GTV) with a **[ACTIVATION_RATE]%** user activation rate and **KES [ARPU_ACTIVE]** in GTV per active user. Scaling Group B's conversion lift to every **10,000** future signups is projected to generate roughly **[EXTRA_CONV] incremental converted users**, translating to approximately **KES [EXTRA_GTV]** in additional GTV at current active-user monetization rates.

## Recommendation
**Roll out the simplified onboarding screen (Group B) to 100% of new PesaPap users immediately.** Because the UI simplification reduces signup friction without requiring paid acquisition spend, it provides an immediate, zero-marginal-cost boost to funnel conversion. Pair the rollout with a 30-day cohort holdout check to confirm that newly acquired Group B users maintain historical repeat-transaction rates (`[REPEAT_RATE]%`).

## Caveats
1. **Downstream Monetization vs. Initial Conversion:** The experiment measured initial onboarding conversion (`converted`), not 90-day transaction retention; simplified onboarding can occasionally admit lower-intent users who convert once but churn early.
2. **Data Hygiene & Right-Censoring:** **[PRE_SIGNUP_PCT]%** (`[PRE_SIGNUP_COUNT]` rows) of raw legacy transaction logs carried timestamps predating user `signup_date` and were excluded from baseline GTV calculations, while June 2026 cohort figures reflect partial-month activity through June 13.
3. **Novelty & Channel Mix:** Experiment participants were evaluated over a single Jan–Apr 2026 acquisition window; conversion lift should be re-verified if marketing shifts heavily toward offline Agent signups.
