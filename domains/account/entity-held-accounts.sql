SELECT
    c.client_ref,
    c.first_name || ' ' || c.last_name  AS client_name,
    b.account_ref,
    b.holding_type,
    e.entity_name,
    e.entity_type,
    e.jurisdiction      AS entity_jurisdiction,
    e.incorporation_date,
    b.ownership_pct,
    b.verification_status,
    b.next_review_date
FROM legal_ownership.bank_owner.beneficial_owners b
JOIN core_banking.public.clients c  ON c.client_ref = b.client_ref
LEFT JOIN legal_ownership.bank_owner.entity_structures e ON e.entity_ref = b.entity_ref
WHERE b.holding_type = 'VIA_ENTITY'
ORDER BY c.aum_chf DESC