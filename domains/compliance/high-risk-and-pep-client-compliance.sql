SELECT
    c.client_ref,
    c.first_name || ' ' || c.last_name  AS client_name,
    c.tier,
    c.aum_chf,
    c.rm_name,
    k.risk_level,
    k.outcome           AS kyc_outcome,
    k.next_review_due,
    p.is_pep,
    p.pep_category,
    p.position          AS pep_position
FROM core_banking.public.clients c
JOIN compliance.dbo.kyc_reviews k
    ON k.client_ref = c.client_ref
   AND k.review_id = (SELECT MAX(review_id) FROM compliance.dbo.kyc_reviews WHERE client_ref = c.client_ref)
LEFT JOIN compliance.dbo.pep_flags p ON p.client_ref = c.client_ref
WHERE k.risk_level IN ('HIGH', 'VERY_HIGH') OR p.is_pep = true
ORDER BY c.aum_chf DESC