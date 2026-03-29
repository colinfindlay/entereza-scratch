SELECT
    c.client_ref,
    c.first_name || ' ' || c.last_name              AS full_name,
    c.tier,
    c.risk_profile,
    c.rm_name,
    c.aum_chf,
    COUNT(DISTINCT a.account_ref)                    AS total_accounts,
    SUM(CASE WHEN a.account_type = 'CASH' AND a.currency = 'CHF'
             THEN a.balance ELSE 0 END)              AS chf_cash_balance,
    COUNT(DISTINCT p.portfolio_ref)                  AS portfolios,
    MAX(p.mandate_type)                              AS mandate_type
FROM core_banking.public.clients c
LEFT JOIN core_banking.public.accounts a
    ON a.client_ref = c.client_ref
LEFT JOIN portfolio_management.public.portfolios p
    ON p.client_ref = c.client_ref
WHERE c.status = 'ACTIVE'
GROUP BY c.client_ref, c.first_name, c.last_name, c.tier,
         c.risk_profile, c.rm_name, c.aum_chf
ORDER BY c.aum_chf DESC