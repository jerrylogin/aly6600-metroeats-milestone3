-- Business rule: every order line must satisfy line_total = unit_price * quantity.
-- Why it matters for MetroEats: Milestone 1 verified this identity on all 5,011 raw
-- lines; if dbt casting or intermediate ranking ever broke it, merchandise revenue
-- in fct_order_lines would disagree with priced quantity and M2 Query 1 rankings
-- would drift from the source extract.
-- Returns violating rows. Zero rows = pass.

select
    order_line_key,
    order_id,
    line_no,
    unit_price,
    quantity,
    line_total,
    cast(unit_price * quantity as decimal(12, 2)) as expected_line_total
from {{ ref('fct_order_lines') }}
where cast(unit_price * quantity as decimal(12, 2)) is distinct from line_total
