SELECT
    o.order_ref,
    o.portfolio_id,
    o.isin,
    i.name                                              AS instrument_name,
    o.side,
    o.order_type,
    o.quantity                                          AS ordered_qty,
    t.quantity                                          AS fill_qty,
    t.price                                             AS fill_price,
    t.filled_at,
    t.broker,
    o.limit_price,
    CASE
        WHEN o.side = 'BUY'  AND o.limit_price IS NOT NULL
             THEN o.limit_price - t.price
        WHEN o.side = 'SELL' AND o.limit_price IS NOT NULL
             THEN t.price - o.limit_price
        ELSE NULL
    END                                                 AS price_improvement,
    t.commission                                        AS commission_amount,
    t.commission_currency
FROM order_management.oms_db.orders o
CROSS JOIN UNNEST(o.fills) AS t
LEFT JOIN portfolio_management.public.instruments i
    ON i.isin = o.isin
WHERE o.status IN ('FILLED', 'PARTIALLY_FILLED')