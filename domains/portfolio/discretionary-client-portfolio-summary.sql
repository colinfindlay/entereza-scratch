WITH latest_prices AS (
    SELECT isin, close_price, currency AS price_currency
    FROM (
        SELECT isin, close_price, currency,
               ROW_NUMBER() OVER (PARTITION BY isin ORDER BY price_date DESC) AS rn
        FROM portfolio_management.public.prices
    ) t WHERE rn = 1
)
SELECT
    c.client_ref,
    c.first_name || ' ' || c.last_name   AS client_name,
    c.aum_chf,
    m.investment_policy,
    m.fee_rate_bps,
    m.benchmark,
    COUNT(pos.position_id)               AS open_positions,
    SUM(pos.quantity * lp.close_price)   AS portfolio_market_value
FROM core_banking.public.clients c
JOIN legal_ownership.bank_owner.mandates m
    ON m.client_ref = c.client_ref AND m.mandate_type = 'DISCRETIONARY'
LEFT JOIN portfolio_management.public.portfolios p   ON p.client_ref = c.client_ref
LEFT JOIN portfolio_management.public.positions pos  ON pos.portfolio_ref = p.portfolio_ref
LEFT JOIN latest_prices lp                             ON lp.isin = pos.isin
GROUP BY c.client_ref, c.first_name, c.last_name, c.aum_chf,
         m.investment_policy, m.fee_rate_bps, m.benchmark
ORDER BY c.aum_chf DESC