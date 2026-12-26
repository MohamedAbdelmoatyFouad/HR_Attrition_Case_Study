# HR Attrition Analytics

**Who leaves, what it costs, and where a limited HR budget actually pays.**

![Overview](dashboard/page-1.png)

---

## The question

Most attrition dashboards stop at a rate. This one is built around the three decisions an HR team
actually has to make:

1. **Who leaves?** Which people walk out, and at what point in their tenure.
2. **What does it cost?** Convert the headcount loss into money.
3. **Where do we act?** Find the one segment that is expensive *and* likely, so a small budget
   has somewhere to go.

And, deliberately, a fourth question that most dashboards skip: **what does not matter?**
Three dimensions the data says to stop worrying about.

---

## Data

| Table | Rows | Notes |
|---|---|---|
| `employees` | 3,000 | core HR extract |
| `employees_full` | 3,000 | same rows joined to company attributes |
| `companies` | 60 | industry, city, size, remote policy |

The three files are in `data/`: `employees.csv`, `employees_full.csv` and `companies.csv`.

> **The dataset is synthetic.** The distributions are plausible but the salary levels, names and
> company names are generated. It is used to demonstrate method, not to describe a real workforce.

Data quality notes carried through the build:

- `job_satisfaction` is null for 90 employees, `performance_rating` and `overtime_hours_month`
  for 60 each. Nulls are excluded from averages, never imputed.
- Salary is monthly EGP. Replacement cost is modelled at **6 months of salary** per leaver and
  is exposed as a Power BI what-if parameter, so the assumption can be changed live.

---

## Model

SQL Server, three tables with primary keys and a foreign key, plus one view that does the
reusable derivations:

```
companies (company_id PK)
    ├── employees        (employee_id PK, company_id FK)  -- source extract, loaded but not used by the view
    └── employees_full   (employee_id PK, company_id FK)
            └── vw_employees   -- adds is_leaver + salary / tenure / satisfaction bands
```

`vw_employees` is the single source for Power BI, so every visual and every SQL check share one
definition of "leaver".

---

## What the data says

**1. Attrition is 15.3% — 458 of 3,000 — and it is not evenly spread.**

| Job level | Attrition |
|---|---|
| Junior | 26.4% |
| Mid | 19.0% |
| Senior | 11.4% |
| Manager | 5.9% |

**2. Satisfaction is the strongest signal in the dataset.** Attrition falls from 71.9% for
employees scoring 1–2 out of 10 to 2.5% for those scoring 9–10, close to linear in between.
No other field in the data separates leavers that cleanly.

**3. Age and tenure decide *when* people leave; satisfaction decides *whether*.** Age band spans
27 points of attrition and tenure band 17 — but the shape is about life stage and the first two
years, not about who was hired.

**4. Gender, work mode and company size do not matter.** All three span under 3 points
(0.7, 2.7 and 2.1 respectively). They are the dimensions HR teams usually report first and
they carry almost no signal here.

**5. The cost is 43.15M EGP** in replacement cost at six months of salary — an average of
94.2K EGP per leaver. Four departments (IT, Operations, Sales, Finance) carry 74% of it.

**6. One segment is top-two on both rate and cost: juniors in their first year.**
304 people, 88 leavers, 28.9% attrition, 5.29M EGP. Everything else in the data trades one
of the two for the other, which is why this is the only place a limited budget should start.

---

## Dashboard

Four pages, built in Power BI on top of the SQL view.

**Page 1 — Attrition, and what it costs.** Headline KPIs, attrition by job level, the
satisfaction curve, where the cost sits, and the one segment to fix.

![Page 1](dashboard/page-1.png)

**Page 2 — Who leaves.** Age band, tenure, department and education, with the spread of each
dimension called out so the reader can see which ones separate leavers and which do not.

![Page 2](dashboard/page-2.png)

**Page 3 — What doesn't matter.** The null finding: gender, work mode and company size, set
against the satisfaction curve that does explain attrition.

![Page 3](dashboard/page-3.png)

**Page 4 — What it costs.** Replacement cost by department with a cumulative share, job level,
and tenure band, plus the size of the prize for removing a point of attrition.

![Page 4](dashboard/page-4.png)

---

## Reproduce it

1. Run `sql/01_tables.sql` (it creates the `HR_Analytics` database if it does not exist), then `sql/02_view.sql`.
2. Load `data/employees.csv`, `data/employees_full.csv` and `data/companies.csv` with `sql/03_load.sql` (or the Import Wizard).
3. Open `dashboard/hr-attrition-case-study.pbix`, point the connection at your server, refresh.
4. The what-if parameter **Replacement months** drives every cost figure (default 6).

Every DAX measure in the report, with the expression and the number it should produce, is in
`dax/measures.md`. The SQL view carries the sanity checks as commented queries, so the numbers
can be reproduced without opening Power BI.

---

## Method notes

- Every number in the dashboard was cross-checked against a SQL query on `vw_employees` before
  it was accepted. Where a visual and a query disagreed, the query won and the visual was fixed.
- Bands are derived in SQL, not in Power BI, so the same definitions hold for both.
- The cost model is deliberately simple and stated: six months of salary per leaver. It is a
  parameter, not a hidden constant.
