SELECT
    c.client_ref,
    c.first_name || ' ' || c.last_name  AS client_name,
    c.tier,
    c.aum_chf,
    c.rm_name,
    k.outcome            AS kyc_outcome,
    k.risk_level,
    k.next_review_due,
    p.is_pep,
    p.pep_category,
    CASE WHEN s.match_found = true AND s.status != 'CLEARED_BY_COMPLIANCE'
         THEN 'OPEN HIT' ELSE 'CLEAR' END AS sanctions_status
FROM core_banking.public.clients c
JOIN compliance.dbo.kyc_reviews k
    ON k.client_ref = c.client_ref
   AND k.review_id = (SELECT MAX(review_id) FROM compliance.dbo.kyc_reviews WHERE client_ref = c.client_ref)
LEFT JOIN compliance.dbo.pep_flags p
    ON p.client_ref = c.client_ref
LEFT JOIN compliance.dbo.sanctions_screening s
    ON s.client_ref = c.client_ref
   AND s.match_found = true
ORDER BY c.aum_chf DESC