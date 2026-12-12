# Growth Memo: Simplified Onboarding Screen

**To:** Head of Growth, PesaPap  **Re:** Roll out the new sign-up screen?  **Data:** 3,000 users in the experiment (1,443 control A, 1,557 simplified B)

## Result
The simplified screen (B) converted **13.81%** of users (215 of 1,557) against **10.46%** for the current screen (151 of 1,443). That is **+3.34 percentage points, a 32% relative lift**. The difference is statistically significant (chi-square = 7.82, **p = 0.005**), so we reject the hypothesis that the two screens perform the same. The 95% confidence interval for the true uplift is **+1.0 to +5.7 percentage points** (about +9% to +60% relative). Groups were balanced on county, acquisition channel and signup month.

## Impact
Per **10,000 new signups**, B should add about **334 extra conversions** (plausible range 101 to 567). At our current pace of roughly 750 signups a month, that is about **25 extra conversions a month** (8 to 43). As an illustration only: valuing each conversion at the average TPV of an active user (KES 4,034 over the observed period) puts the gain near **KES 1.3m of additional payment volume per 10,000 signups** (KES 0.4m to 2.3m). TPV is gross volume, not revenue, so finance should apply our fee rate before this is used in a business case.

## Recommendation
**Roll out the simplified screen to all new users.** The gain is significant, the whole confidence interval is positive, and the change is cheap to reverse. Roll out in two steps (50%, then 100% after one week with no drop in guardrail metrics) and keep a 5% holdback on the old screen for four weeks to confirm the effect and to track what happens after conversion: activation, 30-day retention and fraud or verification failures.

## Caveats
- **Data quality:** 31% of transactions (3,737 of 12,000, KES 5.0m) are dated before the user's signup date. They were excluded from all KPIs; data engineering should find the cause. This does not affect the experiment result, which uses only the `converted` flag.
- **"Conversion" is not defined in the brief**, and no downstream outcomes were provided. We cannot yet say whether B's extra converters stay active as long as A's.
- **Group sizes are slightly uneven** (1,443 vs 1,557; p = 0.037 against an even split). This is below the usual 0.001 alarm level and covariates are balanced, but it is worth checking the assignment code.
- **The interval is wide.** The true effect could be a modest +1 point or a large +5.7 points. One short test cannot rule out novelty effects.
- **Platform growth figures are inflated** by the signup ramp-up and by January and June being partial months (for example, May vs April TPV growth of +19.8% should not be read as organic momentum).
