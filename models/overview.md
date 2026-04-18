{% docs __overview__ %}

## Jaffle Shop on DuckDB

`jaffle_shop` is the canonical dbt tutorial project: a fictional ecommerce
store with three raw sources (customers, orders, payments) that are cleaned in
a staging layer and joined into two mart tables (`customers`, `orders`).

This copy is ported to run locally against DuckDB, with data-quality tests
from `dbt-expectations` and `sqlfluff` linting enforced in CI.

Source: <https://github.com/toseekandfind/jaffle-shop-duckdb>

{% enddocs %}
