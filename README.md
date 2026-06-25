# Attrition Cost Model & Retention Risk Dashboard (SQL + Excel)

**A SQL + Excel case study that turns an HR attrition dataset (1,470 employees) into a dollar figure and a watchlist a manager can act on — not just a chart.**

> Note on the data: this dataset is **synthetically generated** (`generate_hr.py`, seeded for reproducibility), modeled on the structure of the well-known IBM HR Analytics Attrition dataset. Generating it myself let me bake in realistic, *verifiable* relationships — overtime and low satisfaction genuinely drive attrition in this data — so every number in this README and in the workbook is real output from the SQL/Excel, not invented.

---

## The workflow (mirrors what a junior analyst actually does)
1. **SQL layer** (`queries.sql`) — calculate attrition rates, the dollar cost of attrition, and a rule-based risk score, the same logic a real BI/analytics team would run against a warehouse table.
2. **Excel layer** (`HR_Attrition_Dashboard.xlsx`) — the same logic rebuilt with live Excel formulas (`SUMIFS`/`COUNTIFS`/`INDEX-MATCH`/nested `IF`) so a non-technical manager can open the file, change a number, and watch everything recalculate. **Zero hardcoded calculated values, zero formula errors** — verified with LibreOffice's recalculation engine.

## Tech stack
SQL (ANSI-standard, runs on PostgreSQL/MySQL/SQLite), Excel (openpyxl-built, native formulas — not a static export), Python/pandas (data generation only).

## How to run it
```bash
# SQL
sqlite3 hr.db < schema.sql      # or load data/hr_employees.csv into your DB of choice
sqlite3 hr.db < queries.sql

# Excel
# Just open HR_Attrition_Dashboard.xlsx — every number is a live formula.
```

---

## Key findings

**1. Overtime is the strongest attrition driver in the data — stronger than tenure, pay, or department.**
Employees working overtime leave at **31.3%**, vs. **12.8%** for those who don't — roughly **2.5x higher**. *(Query 3 / Tenure & Drivers Summary tab)*
→ *So what:* before spending on raises or perks, audit who's working overtime and why. This dataset suggests that's the lever that actually moves the needle.

**2. Attrition has a real, estimable dollar cost: ~$11.16M/year.**
Across 264 departing employees, using a conservative 50% of annual salary as a replacement-cost estimate (recruiting, onboarding, ramp-up productivity loss — a commonly cited range is 50%-200% of salary). *(Query 4 / Department Summary tab)*
→ *So what:* "18% attrition" doesn't move a budget conversation. "$11.16M a year" does — and it's the same underlying fact, just translated into a number leadership reacts to.

**3. Rate and cost point to different departments — and that matters for where you intervene.**
Human Resources has the *highest attrition rate* (19.3%), but Research & Development has the *highest dollar cost* ($7.04M) simply because it's the largest department. *(Department Summary tab)*
→ *So what:* if the goal is "fix the leakiest bucket," look at HR. If the goal is "protect the most dollars," R&D is the priority. A single dashboard number would have hidden this distinction.

**4. A simple rule-based flag (not a real ML model — yet) already identifies a usable watchlist.**
32 current employees are flagged High risk and 221 Medium risk, based on overtime + low job satisfaction/work-life balance. *(Risk Watchlist tab)*
→ *So what:* this is intentionally the kind of thing an analyst ships in week one — clear, explainable rules — before anyone builds a real classification model on top of it. It's also the natural bridge toward the AI/ML side of data work: the next step from here is literally "replace the CASE WHEN with a logistic regression and compare hit rates."

**5. Satisfaction has a clean, monotonic relationship with attrition.**
Level 1 (lowest) satisfaction: 33.1% attrition. Level 4 (highest): 9.6%. *(Tenure & Drivers Summary tab)*

---

## What's in the Excel workbook
| Tab | What it does |
|---|---|
| **Dashboard** | KPI cards (headcount, attritions, rate, cost) + 4 charts, all formula-driven |
| **Recommendations** | Executive summary — findings are text that *concatenates live formula results*, so the numbers update if the underlying data changes |
| **Department Summary** | Pivot-style table built with `SUMIFS`/`COUNTIFS`/`AVERAGEIFS` (not a native PivotTable — see note below) |
| **Tenure & Drivers Summary** | Attrition rate by tenure bucket, overtime, and satisfaction level |
| **Risk Watchlist** | 253 current employees flagged Medium/High risk, with `INDEX/MATCH` lookups pulling live fields and conditional-formatting heatmap (red = High, yellow = Medium) |
| **Raw Data** | Full 1,470-row dataset as an Excel Table, with two live formula columns (`TenureBucket`, `RiskTier`) |

**Why formulas instead of native PivotTables:** native Excel PivotTables aren't reliably scriptable outside Excel itself, so the summary tabs are built with `SUMIFS`/`COUNTIFS`/`AVERAGEIFS` referencing the Raw Data table directly — functionally the same end result (dynamic, recalculating breakdowns) and arguably a stronger signal in an interview, since it shows you understand the formulas a PivotTable is automating under the hood.

## What's in `queries.sql`
| # | Query | Technique |
|---|---|---|
| 1 | Attrition rate by department | `CASE WHEN` aggregation |
| 2 | Attrition rate by tenure bucket | Bucketing `CASE`, `GROUP BY` |
| 3 | Overtime / satisfaction as drivers | Aggregate comparison |
| 4 | Cost of attrition by department | `SUM(CASE WHEN...)`, business assumption applied in SQL |
| 5 | Rule-based risk flag | Nested `CASE WHEN` |
| 6 | Risk tier summary | CTE + aggregation |
| 7 | Income vs. attrition | Conditional `AVG()` |

## Repo structure
```
.
├── README.md
├── schema.sql
├── generate_hr.py                    # synthetic data generator (reproducible, seeded)
├── queries.sql                       # all 7 analytical queries, commented
├── HR_Attrition_Dashboard.xlsx       # the deliverable — open this first
└── data/
    └── hr_employees.csv
```
