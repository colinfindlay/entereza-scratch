SELECT
    ca.ca_ref,
    i.name        AS instrument_name,
    ca.event_type,
    ca.status,
    ca.ex_date,
    ca.pay_date,
    ca.gross_amount,
    ca.currency
FROM corporate_actions.public.corporate_actions ca
JOIN views.instrument.instruments i ON i.isin = ca.isin
WHERE ca.status IN ('ANNOUNCED', 'CONFIRMED')