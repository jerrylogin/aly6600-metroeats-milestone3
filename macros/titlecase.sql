{% macro titlecase(expr) -%}
trim(
    list_aggregate(
        list_transform(
            string_split(trim(cast({{ expr }} as varchar)), ' '),
            lambda x: upper(x[1]) || lower(substr(x, 2))
        ),
        'string_agg',
        ' '
    )
)
{%- endmacro %}
