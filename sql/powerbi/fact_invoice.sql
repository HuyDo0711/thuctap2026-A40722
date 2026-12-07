-- Grain: one valid invoice.
-- Revenue preserves the sign of actual_amount.
-- Analytical sale-invoice rule: types 550, 551 and 552.
-- This rule is not an official interpretation of document codes.
-- All valid invoice types remain available for revenue analysis.

WITH item_line_counts AS (
    SELECT
        invoice_id,
        COUNT(*) AS item_line_count
    FROM masked_data.invoice_detail
    WHERE line_type = 'item'
    GROUP BY invoice_id
),
typed_invoices AS (
    SELECT
        i.invoice_id,
        i.invoice_number,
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

        NULLIF(BTRIM(i.total_item_amount), '')::numeric
            AS total_item_amount,

        NULLIF(BTRIM(i.total_amount), '')::numeric
            AS total_amount,

        NULLIF(BTRIM(i.discount_amount), '')::numeric
            AS discount_amount,

        NULLIF(BTRIM(i.actual_amount), '')::numeric
            AS revenue,

        i.payment_status_label,

        COALESCE(l.item_line_count, 0) AS item_line_count

    FROM masked_data.invoice AS i
    LEFT JOIN item_line_counts AS l
      ON i.invoice_id = l.invoice_id

    WHERE i.is_revenue_valid = 'true'
      AND i.is_cancelled = 'false'
)
SELECT
    invoice_id,
    invoice_number,
    invoice_type,
    invoice_datetime,
    invoice_date,
    branch_code,
    customer_id,
    sale_channel,
    total_item_amount,
    total_amount,
    discount_amount,
    revenue,
    payment_status_label,
    item_line_count,

    COALESCE(
        invoice_type IN ('550', '551', '552'),
        FALSE
    ) AS is_sale_invoice,

    customer_id IS NOT NULL AS is_member_invoice,
    sale_channel IS NULL AS is_sale_channel_missing,
    revenue < 0 AS is_negative_revenue,
    ABS(discount_amount) >= 1000000000 AS is_extreme_discount,
    item_line_count = 0 AS is_item_detail_missing

FROM typed_invoices;
