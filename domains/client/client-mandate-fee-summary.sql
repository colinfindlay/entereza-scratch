SELECT
    c.client_ref,
    c.first_name || ' ' || c.last_name  AS client_name,
    c.tier,
    m.account_ref,
    a.account_type,
    a.currency,
    m.mandate_type,
    m.investment_policy,
    m.fee_rate_bps,
    m.relationship_mgr,
    m.start_date        AS mandate_since
FROM core_banking.public.clients c
JOIN core_banking.public.accounts a   ON a.client_ref = c.client_ref
JOIN legal_ownership.bank_owner.mandates m ON m.account_ref = a.account_ref
ORDER BY c.aum_chf DESC, a.account_ref