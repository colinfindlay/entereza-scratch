SELECT
    isin,
    name,
    asset_class,
    currency,
    exchange,
    JSON_EXTRACT_SCALAR(attributes, '$.bloomberg_ticker')         AS bloomberg_ticker,
    -- Equity attributes
    JSON_EXTRACT_SCALAR(attributes, '$.sector')                   AS sector,
    JSON_EXTRACT_SCALAR(attributes, '$.country')                  AS country,
    CAST(JSON_EXTRACT_SCALAR(attributes, '$.dividend_yield') AS DOUBLE) AS dividend_yield,
    CAST(JSON_EXTRACT_SCALAR(attributes, '$.pe_ratio')       AS DOUBLE) AS pe_ratio,
    -- Bond attributes
    JSON_EXTRACT_SCALAR(attributes, '$.maturity_date')            AS maturity_date,
    CAST(JSON_EXTRACT_SCALAR(attributes, '$.coupon_rate')    AS DOUBLE) AS coupon_rate,
    JSON_EXTRACT_SCALAR(attributes, '$.rating_sp')                AS rating_sp,
    JSON_EXTRACT_SCALAR(attributes, '$.subordination')            AS subordination,
    CAST(JSON_EXTRACT_SCALAR(attributes, '$.callable')       AS BOOLEAN) AS callable,
    -- Fund attributes
    JSON_EXTRACT_SCALAR(attributes, '$.manager')                  AS fund_manager,
    CAST(JSON_EXTRACT_SCALAR(attributes, '$.ter')            AS DOUBLE) AS ter,
    JSON_EXTRACT_SCALAR(attributes, '$.benchmark')                AS benchmark,
    -- Structured product attributes
    JSON_EXTRACT_SCALAR(attributes, '$.product_type')             AS structured_type,
    CAST(JSON_EXTRACT_SCALAR(attributes, '$.coupon_pa')      AS DOUBLE) AS structured_coupon_pa,
    JSON_EXTRACT_SCALAR(attributes, '$.issuer')                   AS issuer
FROM portfolio_management.public.instruments
ORDER BY asset_class, isin