# PesaPap Growth Analytics

KPI scorecard, SQL analysis and A/B-test evaluation for **PesaPap**, a Kenyan digital-payments start-up. The Head of Growth needs to know how the business is performing and whether to roll out a simplified sign-up screen (group B in an onboarding experiment).

## Headline recommendation

**Roll out the simplified onboarding screen.** Group B converted at **13.81%** vs **10.46%** for group A (**+3.34 pp, +32% relative lift**; chi-square p = **0.005**; 95% CI for the uplift +1.0 to +5.7 pp). That is about **334 extra conversions per 10,000 signups**. Roll out in stages and keep a small holdback to confirm downstream retention. Full reasoning and caveats: [`reports/growth_memo.md`](reports/growth_memo.md).

## Key findings

* **Data-quality issue:** 3,737 of 12,000 transactions (**31.1%**, KES 5.0m) are dated **before the user's signup date**, affecting 1,749 users. They are excluded from every KPI (rows kept and flagged); raw totals would be about 45% too high.
* **Scale (valid transactions only):** 3,000 users, 90.5% activated, 8,263 transactions, TPV KES 10.96m, median ticket KES 895.
* **Retention:** about 54% of a signup cohort transacts in the month after signing up.
* **RFM:** Champions plus Loyal are 35% of users and 56% of TPV; 284 users (9.5%) never transacted after signup.

## Repository contents

| Path | Purpose |
|---|---|
| `generate_data.py` | Dataset generator (seed 77), unchanged from the brief. Creates the three CSVs. |
| `sql/queries.sql` | Validation query (V) and questions a to h, each preceded by a comment stating the business question. Queries g and h use a CTE, `CASE WHEN` and `LAG`. |
| `pesapap_analysis.ipynb` | Builds `pesapap.db`, runs every query with `pd.read_sql`, validation, RFM, cohort retention, KPI scorecard with metric dictionary, and the experiment analysis. Committed with all outputs. |
| `reports/growth_memo.md` | One-page memo: Result, Impact, Recommendation, Caveats. |
| `requirements.txt` | Python libraries used. |
| `.gitignore` | Excludes `*.db` and the generated CSVs. |

## Tables

All three tables are loaded into SQLite (`pesapap.db`) by the notebook with the keys below enforced.

**`users`**: one row per registered user (3,000 rows)

| Column | Type | Notes |
|---|---|---|
| `user_id` | INTEGER | **Primary key** |
| `signup_date` | TEXT (YYYY-MM-DD) | 1 Jan to 30 Apr 2026 |
| `county` | TEXT | Nairobi, Mombasa, Kisumu, Nakuru, Eldoret |
| `acquisition_channel` | TEXT | Referral, Social, Agent, Search |

**`transactions`**: one row per payment (12,000 rows)

| Column | Type | Notes |
|---|---|---|
| `txn_id` | INTEGER | **Primary key** |
| `user_id` | INTEGER | **Foreign key** to `users.user_id` |
| `txn_date` | TEXT (YYYY-MM-DD) | 15 Jan to 13 Jun 2026 |
| `product` | TEXT | Airtime, Bill Pay, Send Money, Merchant Pay |
| `amount` | REAL | KES |

**`experiment`**: one row per user in the onboarding test (3,000 rows)

| Column | Type | Notes |
|---|---|---|
| `user_id` | INTEGER | **Primary key** and **foreign key** to `users.user_id` (one-to-one) |
| `group` | TEXT | `A` = current screen, `B` = simplified screen |
| `converted` | INTEGER | 1 if the user converted, else 0 |

Relationships: `users` 1 to many `transactions`; `users` 1 to 1 `experiment`.

## How to run

```bash
git clone https://github.com/<username>/plp-da-a7-pesapap-growth-analytics.git
cd plp-da-a7-pesapap-growth-analytics
pip install -r requirements.txt

python generate_data.py          # creates users.csv, transactions.csv, experiment.csv
jupyter notebook pesapap_analysis.ipynb
# Kernel > Restart & Run All
```

The notebook regenerates the CSVs automatically if they are missing and rebuilds `pesapap.db` from scratch on every run. It must be run from the repository root. To run the SQL on its own, open `pesapap.db` in any SQLite client after the notebook has built it and paste a query from `sql/queries.sql`.

## Method notes

* **Valid transactions.** All analytical queries keep only transactions with `txn_date >= signup_date`. Rationale and alternatives considered are in Section 3 of the notebook.
* **Questions a to h.** (a) headline size, (b) product mix, (c) counties, (d) acquisition channels, (e) top-10 users, (f) monthly active users and TPV, (g) month-over-month TPV growth label (CTE + `LAG` + `CASE WHEN`), (h) repeat-usage gap buckets (CTE + `LAG` + `CASE WHEN`).
* **Incomplete data.** Transactions only start on 15 Jan and stop on 13 Jun, so January and June are partial months. They are flagged in the SQL output and in the cohort table (`*`).
* **Experiment.** H0: p_B = p_A; H1: p_B != p_A (two-sided, alpha 0.05). Pearson chi-square test on the 2x2 table, Wald 95% CI for the difference, delta-method CI for relative lift, plus balance checks on group size, county, channel and signup month.
* **TPV is payment volume, not revenue.** No fee data was provided.
