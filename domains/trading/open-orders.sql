SELECT
    order_ref,
    portfolio_id,
    client_id,
    isin,
    asset_class,
    side,
    order_type,
    quantity,
    limit_price,
    currency,
    total_filled,
    quantity - total_filled  AS remaining_qty,
    avg_fill_price,
    status,
    created_at,
    updated_at
FROM order_management.oms_db.orders
WHERE status IN ('PENDING', 'PARTIALLY_FILLED')