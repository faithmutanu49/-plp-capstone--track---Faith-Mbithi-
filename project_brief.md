# Project brief (Phase 1: Ask)

**Track C: Public Health.** Routine immunisation performance across Kenya's 47 counties, Jan 2024 to Dec 2025.
*Scenario: the analyst is engaged by the national immunisation programme. The stakeholder is role-played; the data are synthetic.*

## Stakeholder
Head, Division of Vaccines and Immunization (DVI), with county health management teams as the delivery partners.

## Business problem
Penta3 (third pentavalent dose) coverage is the standard marker of routine immunisation performance. Coverage is below the 90% programme target in most counties, but resources are limited. Nobody has analysed the facility-level monthly reports to show **where** the shortfall is, **why**, and **which levers** move it.

## Decision this analysis informs
Where to direct supply, defaulter follow-up and outreach in the next 12 months: which counties and facilities first, and which lever first.

## Analytical questions
| # | Question | Where answered | Method |
|---|---|---|---|
| Q1 | Which counties are furthest from 90% Penta3 coverage, and which hold the largest number of children below target? | SQL Q1, Q6; notebook 02 sec. 3.4; notebook 03 sec. 4 | Pooled coverage, RANK, Pareto |
| Q2 | Do arid and semi-arid (ASAL) counties differ, and what travels with low coverage (poverty, distance, dropout, reporting)? | Notebook 02 sec. 2-3; notebook 03 T1, T3; SQL Q4, Q7 | Mann-Whitney, Spearman, OLS with VIF |
| Q3 | How much coverage do stock-outs cost when each facility is compared with itself? | SQL Q2, Q5; notebook 03 T2 and sec. 4 | Paired Wilcoxon, cluster bootstrap |
| Q4 | Does outreach help once we avoid the selection trap? | SQL Q8; notebook 03 T4 | Facility and month fixed effects |

## Success criteria
*Analysis:* every KPI has a written definition; tests state hypotheses and interpret effect sizes; SQL matches pandas; recommendations are quantified; limitations are explicit; the work re-runs from a clean clone.
*Programme (proposed targets for the stakeholder):* Top-10 gap counties halfway to 90%; ASAL stock-out rate at or below the non-ASAL rate; Penta1-to-Penta3 dropout under 10%; timely reporting at or above 80%.

## Scope and assumptions
- Unit: facility-month. Headline year 2025; 2024 for comparison.
- Coverage = pooled Penta3 doses / children targeted (complete, valid facility-months only). Target 90% (aligned with Immunization Agenda 2030).
- On-time reporting = within 15 days of month end (assumption; confirm the real national deadline).
- "ASAL" is a synthetic flag on the 8 highest-poverty counties, not the official list.

## Deliverables
Repository with generator, cleaning pipeline and log, three notebooks, SQL, dashboard (Looker Studio guide and static preview), executive summary, slides, Excel stakeholder summary, speaker notes.
