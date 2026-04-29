SELECT
    c.first_name || ' ' || c.last_name  AS client_name,
    c.tier,
    s.list_name,
    s.screened_at,
    s.match_found,
    s.match_score,
    s.match_name,
    s.status,
    s.cleared_by,
    s.cleared_at
FROM compliance.dbo.sanctions_screening s
JOIN core_banking.public.clients c ON c.client_ref = s.client_ref
ORDER BY s.screened_at DESC