# Jaffle Shop on DuckDB

[![CI](https://github.com/toseekandfind/jaffle-shop-duckdb/actions/workflows/ci.yml/badge.svg)](https://github.com/toseekandfind/jaffle-shop-duckdb/actions/workflows/ci.yml)
[![dbt](https://img.shields.io/badge/dbt-1.7%2B-FF694A?logo=dbt&logoColor=white)](https://www.getdbt.com/)
[![DuckDB](https://img.shields.io/badge/DuckDB-0.10%2B-FFF000?logo=duckdb&logoColor=black)](https://duckdb.org/)
[![sqlfluff](https://img.shields.io/badge/lint-sqlfluff-5f87af)](https://sqlfluff.com/)

A zero-setup port of the classic [dbt Labs `jaffle-shop`](https://github.com/dbt-labs/jaffle-shop-classic) tutorial project to **DuckDB**, extended with data-quality tests (`dbt-expectations`), SQL linting (`sqlfluff`), and a GitHub Actions CI pipeline that runs the full build on every push.

Built as a portfolio example for Analytics Engineering / Data Engineering work: small scope, realistic shape, green CI.

---

## What this repo shows

- **Dimensional modelling with dbt** — staging → mart layered transformations, with `ref()`-linked dependencies and tested contracts.
- **Local-first warehouse** — `dbt-duckdb` runs the whole pipeline against a single file (`jaffle_shop.duckdb`), no cloud credentials required.
- **Data quality beyond `unique`/`not_null`** — seven `dbt-expectations` tests covering regex (email format), type-checks, numeric bounds, aggregate sums, and table-level row counts.
- **Style enforcement** — `sqlfluff` configured for the DuckDB dialect with dbt Jinja templating.
- **CI that actually does something** — GitHub Actions installs deps, seeds DuckDB, runs `dbt build` (run + test in one), and lints the SQL. Must go green to merge.

---

## Architecture

```mermaid
flowchart LR
    subgraph Raw["Seeds (CSV)"]
        rc[raw_customers]
        ro[raw_orders]
        rp[raw_payments]
    end

    subgraph Staging["Staging (views)"]
        sc[stg_customers]
        so[stg_orders]
        sp[stg_payments]
    end

    subgraph Marts["Marts (tables)"]
        c[customers]
        o[orders]
    end

    rc --> sc
    ro --> so
    rp --> sp
    sc --> c
    so --> c
    sp --> c
    so --> o
    sp --> o
```

| Layer | Materialization | Role |
|---|---|---|
| `seeds/` | CSV loaded into DuckDB via `dbt seed` | Fixture data that stands in for raw source tables |
| `models/staging/` | Views | Rename, retype, light cleaning (1:1 with raw) |
| `models/` (marts) | Tables | Business entities: one row per customer, one row per order |

---

## Run it in 3 commands

Requires Python 3.11+ on macOS / Linux.

```bash
python -m venv .venv && source .venv/bin/activate && pip install -r requirements.txt
dbt deps && DBT_PROFILES_DIR=. dbt seed
DBT_PROFILES_DIR=. dbt build
```

That produces `jaffle_shop.duckdb` in the repo root. Poke at it with the DuckDB CLI:

```bash
duckdb jaffle_shop.duckdb "select * from customers limit 5"
```

---

## dbt packages used

| Package | What it brings |
|---|---|
| [`calogica/dbt_expectations`](https://github.com/calogica/dbt-expectations) | Great-Expectations-style column and table assertions on top of dbt's native tests |
| [`calogica/dbt_date`](https://github.com/calogica/dbt-date) | Transitive dependency of `dbt_expectations`; date utility macros |

See [`packages.yml`](packages.yml).

---

## Data quality tests

Beyond the stock `unique` / `not_null` / `relationships` / `accepted_values` tests that ship with dbt, this project adds:

- `expect_column_values_to_match_regex` on `stg_customers.email` and `customers.email` — fails if any row has a malformed email.
- `expect_column_values_to_be_of_type` on `stg_orders.order_date` — fails if the column drifts from `date`.
- `expect_column_values_to_be_between` on `stg_payments.amount` — fails if any payment falls outside `[0, 1000]`.
- `expect_column_values_to_be_between` on `customers.number_of_orders` — fails if any customer has more than 100 orders.
- `expect_column_sum_to_be_between` on `orders.amount` — fails if the total revenue aggregate drifts outside sane bounds.
- `expect_table_row_count_to_be_between` on `orders` — fails if the orders table becomes suspiciously empty or huge.

All tests run as part of `dbt build`.

---

## CI

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every push and PR against `main`:

1. Set up Python 3.11 with pip cache.
2. Install `dbt-duckdb`, `dbt-expectations` (via `dbt deps`), and `sqlfluff`.
3. `dbt seed` — load CSVs into a fresh DuckDB file.
4. `dbt build` — run models and execute all tests.
5. `sqlfluff lint models/` — enforce SQL style.

The pipeline is self-contained: no warehouse secrets, no external services.

---

## Layout

```
.
├── .github/workflows/ci.yml   # CI pipeline
├── .sqlfluff                  # Lint config (DuckDB dialect, dbt-jinja templater)
├── dbt_project.yml
├── packages.yml               # dbt_expectations
├── profiles.yml               # dbt-duckdb, local file path
├── requirements.txt           # Python deps
├── seeds/                     # raw_customers, raw_orders, raw_payments (CSV)
└── models/
    ├── schema.yml             # mart-layer tests
    ├── customers.sql
    ├── orders.sql
    └── staging/
        ├── schema.yml         # staging-layer tests
        ├── stg_customers.sql
        ├── stg_orders.sql
        └── stg_payments.sql
```

---

## Next steps (not yet built)

- **Evidence.dev dashboard** — a small `evidence/` page reading straight from `jaffle_shop.duckdb` would be a natural BI-layer capstone.
- **dbt docs** — `dbt docs generate` + GitHub Pages publishing of the lineage graph.
- **Incremental models** — the `orders` mart is a natural fit to demonstrate `materialized: incremental`.

---

## Credit

Data model adapted from [`dbt-labs/jaffle-shop-classic`](https://github.com/dbt-labs/jaffle-shop-classic) under the Apache 2.0 license.
