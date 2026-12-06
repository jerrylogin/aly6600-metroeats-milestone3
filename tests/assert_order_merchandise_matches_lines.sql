-- Business rule: fct_orders.merchandise_total must equal SUM(fct_order_lines.line_total)
-- for the same order_id.
-- Why it matters for MetroEats: tip lives only on fct_orders (M1 Observation 2). If the
-- order-grain merchandise rollup drifts from the line fact, tip-to-revenue ratios and
-- M2-style monthly trend queries disagree depending on which fact table is used.
-- Returns orders that violate the rule. Zero rows = pass.

with line_totals as (

    select
        order_id,
        sum(line_total) as line_merchandise_total,
        count(*) as line_rows
    from {{ ref('fct_order_lines') }}
    group by order_id

)

select
    orders.order_id,
    orders.merchandise_total as order_fact_merchandise,
    lines.line_merchandise_total,
    orders.line_count as order_fact_line_count,
    lines.line_rows
from {{ ref('fct_orders') }} as orders
join line_totals as lines
    on orders.order_id = lines.order_id
where orders.merchandise_total is distinct from lines.line_merchandise_total
   or orders.line_count is distinct from lines.line_rows
