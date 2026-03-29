WITH latest_prices AS (
  SELECT
    isin,
    close_price,
    ROW_NUMBER() OVER (PARTITION BY isin ORDER BY price_date DESC) AS rn
  FROM portfolio_management.public.prices
),
liquid_summary AS (
  SELECT
    p.client_ref,
    COUNT(DISTINCT p.portfolio_ref)       AS liquid_portfolios,
    COUNT(DISTINCT pos.isin)              AS liquid_positions,
    SUM(pos.quantity * lp.close_price)    AS liquid_market_value
  FROM portfolio_management.public.portfolios p
  JOIN portfolio_management.public.positions pos ON pos.portfolio_ref = p.portfolio_ref
  LEFT JOIN latest_prices lp          ON lp.isin = pos.isin AND lp.rn = 1
  GROUP BY p.client_ref
),
alts_summary AS (
  SELECT
    cfh.client_ref,
    COUNT(DISTINCT cfh.fund_ref)                                        AS alt_fund_count,
    SUM(cfh.commitment_usd)                                             AS total_committed_usd,
    SUM(cfh.called_usd)                                                 AS total_called_usd,
    SUM((cfh.called_usd / NULLIF(fp.called_usd, 0)) * fp.current_nav_usd) AS client_alts_nav_usd,
    ROUND(AVG(fp.irr), 2)                                               AS avg_irr,
    ROUND(AVG(fp.tvpi), 2)                                              AS avg_tvpi,
    ARRAY_JOIN(ARRAY_AGG(DISTINCT fp.strategy), ', ')                   AS alt_strategies
  FROM alternative_investments.default.client_fund_holdings cfh
  JOIN alternative_investments.default.fund_positions fp ON fp.fund_ref = cfh.fund_ref
  GROUP BY cfh.client_ref
)
SELECT
  c.client_ref,
  c.first_name || ' ' || c.last_name        AS client_name,
  c.tier,
  c.risk_profile,
  c.rm_name,
  c.aum_chf,
  COALESCE(ls.liquid_portfolios, 0)          AS liquid_portfolios,
  COALESCE(ls.liquid_positions, 0)           AS liquid_positions,
  ROUND(COALESCE(ls.liquid_market_value, 0), 2) AS liquid_market_value,
  COALESCE(als.alt_fund_count, 0)            AS alt_fund_count,
  COALESCE(als.total_committed_usd, 0)       AS total_committed_usd,
  COALESCE(als.total_called_usd, 0)          AS total_called_usd,
  ROUND(COALESCE(als.client_alts_nav_usd, 0), 2) AS client_alts_nav_usd,
  COALESCE(als.avg_irr, 0)                   AS avg_irr,
  COALESCE(als.avg_tvpi, 0)                  AS avg_tvpi,
  COALESCE(als.alt_strategies, 'None')       AS alt_strategies
FROM core_banking.public.clients c
LEFT JOIN liquid_summary ls  ON ls.client_ref  = c.client_ref
LEFT JOIN alts_summary als   ON als.client_ref = c.client_ref
WHERE c.status = 'ACTIVE'
ORDER BY c.aum_chf DESC