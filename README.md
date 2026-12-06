# MetroEats star schema (ALY6600 Milestone 3)

Jerry Sun · DuckDB + dbt. One row per order line in `fct_order_lines`. Tip stays on `fct_orders`. Customer city, state, ZIP, and loyalty tier are SCD Type 2.

## Lineage, tests, and query results

dbt Docs lineage. Seeds and sources feed staging, then the star schema, then the two business-rule tests.

![dbt lineage graph](submission/8_dbt_dag.png)

`dbt test` on 2026-12-05: 51 passed, 0 warnings, 0 errors.

![dbt test results](submission/9_dbt_tests_pass.png)

Q1 ranks delivered restaurant merchandise for the latest 90 dataset days.

![Q1 ranking](submission/10_query_q1_ranking.png)

Q2 is monthly merchandise by restaurant city, with a year-to-date total and month-over-month change. Austin 2024 is shown in full.

![Q2 running total](submission/10_query_q2_running_total.png)

Q3 compares each Gold customer's delivered order with their next delivered order.

![Q3 lead](submission/10_query_q3_lead.png)

## Written design and SQL

| File | What it is |
| --- | --- |
| [1_Kimball_Four_Step.docx](submission/1_Kimball_Four_Step.docx) | Business process, grain, dimensions, facts |
| [2_Star_Schema_ERD.png](submission/2_Star_Schema_ERD.png) | Star schema diagram |
| [3_SCD_Decisions.docx](submission/3_SCD_Decisions.docx) | SCD type for each attribute, with the Jack Ito move |
| [4_Dimensional_Modeling_QA.docx](submission/4_Dimensional_Modeling_QA.docx) | Grain, Type 2, star versus 3NF, lifetime value |
| [5_Evolution_Note.docx](submission/5_Evolution_Note.docx) | What changed across the three milestones |
| [6_create_star_schema.sql](submission/6_create_star_schema.sql) | DDL for the star schema |
| [7_analytical_queries.sql](submission/7_analytical_queries.sql) | The three window-function queries |

![Star schema ERD](submission/2_Star_Schema_ERD.png)

## Run the project

From this directory:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export DBT_PROFILES_DIR=$PWD
dbt deps
dbt seed
dbt snapshot
dbt run
dbt test
```

`profiles.yml` points DuckDB at `metroeats.duckdb` in this directory. Staging and intermediate models are views. Marts are tables. `customers_snapshot` uses the check strategy on city, state, ZIP, loyalty tier, email, and phone.

After `dbt run`, the queries in `submission/7_analytical_queries.sql` read `fct_order_lines`, `fct_orders`, and the `dim_*` tables.
