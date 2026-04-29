SELECT
    pos.portfolio_ref,
    i.isin,
    i.name,
    i.currency,
    pos.quantity,
    pos.quantity * pos.avg_cost / 100                                        AS cost_value_nominal,
    JSON_EXTRACT_SCALAR(i.attributes, '$.rating_sp')                         AS rating_sp,
    JSON_EXTRACT_SCALAR(i.attributes, '$.rating_moodys')                     AS rating_moodys,
    JSON_EXTRACT_SCALAR(i.attributes, '$.subordination')                     AS subordination,
    CAST(JSON_EXTRACT_SCALAR(i.attributes, '$.coupon_rate')   AS DOUBLE)     AS coupon_rate,
    JSON_EXTRACT_SCALAR(i.attributes, '$.maturity_date')                     AS maturity_date,
    CAST(JSON_EXTRACT_SCALAR(i.attributes, '$.callable')      AS BOOLEAN)    AS callable,
    JSON_EXTRACT_SCALAR(i.attributes, '$.call_date')                         AS call_date
FROM portfolio_management.public.positions pos
JOIN portfolio_management.public.instruments i ON i.isin = pos.isin
JOIN portfolio_management.public.portfolios p  ON p.portfolio_ref = pos.portfolio_ref
WHERE i.asset_class = 'BOND'
ORDER BY pos.portfolio_ref, JSON_EXTRACT_SCALAR(i.attributes, '$.maturity_date')