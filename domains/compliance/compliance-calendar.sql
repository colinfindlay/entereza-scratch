SELECT
    c.client_ref,
    c.first_name || ' ' || c.last_name  AS client_name,
    c.tier,
    c.rm_name,
    k.risk_level,
    k.next_review_due,
    k.outcome           AS last_outcome,
    k.reviewer          AS last_reviewer,
    p.is_pep
FROM core_banking.public.clients c
JOIN compliance.dbo.kyc_reviews k
    ON k.client_ref = c.client_ref
   AND k.review_id = (SELECT MAX(review_id) FROM compliance.dbo.kyc_reviews WHERE client_ref = c.client_ref)
LEFT JOIN compliance.dbo.pep_flags p
    ON p.client_ref = c.client_ref
WHERE k.next_review_due <= current_date + INTERVAL '90' DAY
ORDER BY k.next_review_due ASC