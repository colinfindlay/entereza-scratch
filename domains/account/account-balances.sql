SELECT
    a.account_ref,
    a.client_ref,
    a.account_type,
    a.currency,
    a.balance,
    a.credit_limit,
    CASE
        WHEN a.account_type = 'LOMBARD_CREDIT'
        THEN ROUND(ABS(a.balance) / a.credit_limit * 100, 2)
    END AS utilisation_pct,
    a.opened_at,
    a.status
FROM core_banking.public.accounts a
WHERE a.status = 'ACTIVE'