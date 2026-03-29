SELECT
  c.client_ref,
  c.first_name || ' ' || c.last_name                                           AS client_name,
  c.tier,
  fp.fund_ref,
  fp.fund_name,
  fp.strategy,
  nh.nav_date,
  nh.nav_per_unit,
  nh.total_nav_usd                                                              AS fund_nav_usd,
  ROUND((cfh.called_usd / NULLIF(fp.called_usd, 0)) * nh.total_nav_usd, 2)    AS client_nav_usd
FROM core_banking.public.clients c
JOIN alternative_investments.default.client_fund_holdings cfh ON cfh.client_ref = c.client_ref
JOIN alternative_investments.default.fund_positions fp        ON fp.fund_ref    = cfh.fund_ref
JOIN alternative_investments.default.nav_history nh           ON nh.fund_ref    = fp.fund_ref
WHERE c.status = 'ACTIVE'
ORDER BY c.client_ref, fp.fund_name, nh.nav_date