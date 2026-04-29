SELECT
    c.first_name || ' ' || c.last_name  AS client_name,
    c.nationality,
    c.domicile,
    r.mifid_category,
    r.mifid_opted_up,
    r.fatca_status,
    r.crs_reportable,
    r.tax_residency_1,
    r.tax_residency_2,
    r.last_reviewed
FROM compliance.dbo.regulatory_classifications r
JOIN core_banking.public.clients c ON c.client_ref = r.client_ref
ORDER BY c.tier DESC, c.aum_chf DESC