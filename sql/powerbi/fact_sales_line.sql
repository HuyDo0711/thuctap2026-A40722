-- Grain: one item line on a valid invoice.
-- Keep positive and negative quantities from all valid document types.
-- Preserve original SKU codes for joins.
-- Keep unmatched SKU lines and flag them.
-- Line revenue is a separate metric from invoice net revenue.

WITH typed_lines AS (
    SELECT
        d.detail_key,
        d.invoice_id,
        i.invoice_type,
        i.invoice_date::timestamp AS invoice_datetime,
        i.invoice_date::date AS invoice_date,
        i.branch_code,

        CASE
            WHEN NULLIF(BTRIM(i.customer_id), '') IS NULL
                THEN NULL
            ELSE i.customer_id
        END AS customer_id,

        NULLIF(BTRIM(i.sale_channel), '') AS sale_channel,

        d.item_code AS sku_code,

        NULLIF(BTRIM(d.quantity), '')::numeric AS quantity,
        NULLIF(BTRIM(d.unit_price), '')::numeric AS unit_price,
        NULLIF(BTRIM(d.discount_amount), '')::numeric
            AS line_discount,
        NULLIF(BTRIM(d.total_amount), '')::numeric
            AS line_revenue

    FROM masked_data.invoice_detail AS d
    JOIN masked_data.invoice AS i
      ON d.invoice_id = i.invoice_id

    WHERE i.is_revenue_valid = 'true'
      AND i.is_cancelled = 'false'
      AND d.line_type = 'item'
)
SELECT
    detail_key,
    invoice_id,
    invoice_type,
    invoice_datetime,
    invoice_date,
    branch_code,
    customer_id,
    sale_channel,
    sku_code,
    quantity,
    unit_price,
    line_discount,
    line_revenue,

    CASE
        WHEN quantity IS NULL THEN NULL
        WHEN quantity > 0 THEN quantity
        ELSE 0
    END AS sold_quantity,

    CASE
        WHEN quantity IS NULL THEN NULL
        WHEN quantity < 0 THEN -quantity
        ELSE 0
    END AS returned_quantity,

    COALESCE(
        invoice_type IN ('550', '551', '552'),
        FALSE
    ) AS is_sale_invoice,

    quantity < 0 AS is_return_line,
    ABS(unit_price) >= 1000000000 AS is_extreme_unit_price,
    ABS(quantity) >= 1000 AS is_extreme_quantity,

    NOT EXISTS (
        SELECT 1
        FROM masked_data.sku AS s
        WHERE s.sku = typed_lines.sku_code
    ) AS is_sku_missing

FROM typed_lines;
