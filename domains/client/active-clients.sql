SELECT
    client_ref,
    first_name || ' ' || last_name   AS full_name,
    tier,
    risk_profile,
    rm_name,
    nationality,
    domicile,
    aum_chf,
    onboarded_at,
    CASE
        WHEN kyc_review_due < CURRENT_DATE                            THEN 'OVERDUE'
        WHEN kyc_review_due < CURRENT_DATE + INTERVAL '90' DAY        THEN 'DUE_SOON'
        ELSE 'CURRENT'
    END AS kyc_status
FROM core_banking.public.clients
WHERE status = 'ACTIVE'