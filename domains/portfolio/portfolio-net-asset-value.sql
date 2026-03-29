WITH latest_prices AS (
    SELECT isin, price_date, close_price, currency AS price_currency
    FROM (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY isin ORDER BY price_date DESC) AS rn
        FROM prices
    ) t WHERE rn = 1
),
latest_fx AS (
    SELECT base_currency, mid_rate
    FROM (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY base_currency ORDER BY rate_date DESC) AS rn
        FROM fx_rates
    ) t WHERE rn = 1
)
SELECT
    pf.portfolio_ref,
    pf.name                                     AS portfolio_name,
    pf.client_ref,
    pf.mandate_type,
    pf.risk_profile,
    i.isin,
    i.name                                      AS instrument_name,
    i.asset_class,
    pos.quantity,
    lp.close_price,
    lp.price_currency,
    lp.price_date,
    pos.quantity * lp.close_price               AS market_value_local,
    CASE lp.price_currency
        WHEN 'CHF' THEN pos.quantity * lp.close_price
        ELSE            pos.quantity * lp.close_price * COALESCE(fx.mid_rate, 1)
    END                                         AS market_value_chf
FROM portfolio_management.public.positions pos
JOIN portfolio_management.public.instruments i   ON i.isin = pos.isin
JOIN portfolio_management.public.portfolios pf   ON pf.portfolio_ref = pos.portfolio_ref
JOIN latest_prices lp ON lp.isin = pos.isin
LEFT JOIN latest_fx fx ON fx.base_currency = lp.price_currency