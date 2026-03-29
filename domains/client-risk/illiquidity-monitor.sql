SELECT
  c.client_ref,
  c.first_name || ' ' || c.last_name                                         AS client_name,
  c.tier,
  c.rm_name,
  fp.fund_name,
  fp.strategy,
  fp.vintage_year,
  fp.status                                                                   AS fund_status,
  cfh.share_class,
  cfh.commitment_usd,
  cfh.called_usd,
  ROUND((cfh.called_usd / NULLIF(fp.called_usd, 0)) * fp.current_nav_usd, 2) AS client_nav_usd,
  lw.frequency,
  lw.next_window_date,
  lw.lock_up_remaining_days,
  lw.max_redemption_pct,
  lw.is_gated
FROM core_banking.public.clients c
JOIN alternative_investments.default.client_fund_holdings cfh ON cfh.client_ref = c.client_ref
JOIN alternative_investments.default.fund_positions fp        ON fp.fund_ref    = cfh.fund_ref
JOIN alternative_investments.default.liquidity_windows lw     ON lw.fund_ref    = fp.fund_ref
WHERE c.status = 'ACTIVE'
ORDER BY lw.lock_up_remaining_days DESC, c.aum_chf DESC