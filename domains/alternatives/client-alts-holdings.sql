SELECT
  c.client_ref,
  c.first_name || ' ' || c.last_name AS client_name,
  c.tier,
  c.rm_name,
  fp.fund_name,
  fp.strategy,
  fp.vintage_year,
  cfh.share_class,
  cfh.commitment_usd,
  cfh.called_usd,
  fp.current_nav_usd,
  fp.irr,
  fp.tvpi,
  fp.status AS fund_status
FROM core_banking.public.clients c
JOIN alternative_investments.default.client_fund_holdings cfh ON cfh.client_ref = c.client_ref
JOIN alternative_investments.default.fund_positions fp        ON fp.fund_ref = cfh.fund_ref
ORDER BY c.client_ref, fp.strategy