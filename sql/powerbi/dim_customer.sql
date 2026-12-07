-- Grain: one nonblank customer ID.
-- Snapshot: observed 2025 activity, referenced to 2025-12-31.
-- Latest observed transaction date: 2025-12-30.
-- Purchase definition: valid document types 550, 551 and 552.
-- Monetary value: net revenue from all valid document types.
-- RFM eligibility: at least one purchase and positive net spend.
-- R: NTILE(5), more recent purchases receive higher scores.
-- F: purchase counts 1, 2, 3, 4 and 5+ map to scores 1 through 5.
-- M: NTILE(5), higher net spend receives higher scores.
-- R/M ties are ordered by customer_id and may cross group boundaries.
-- Segment CASE rules are evaluated from top to bottom.
-- Risk labels are analytical segments, not confirmed customer churn.
-- Customers outside RFM scope remain in the dimension with null scores.
-- First observed cohort is not necessarily lifetime acquisition.
-- Snapshot metrics and segments do not recalculate with date slicers.

WITH customer_metrics AS (
    WITH customer_base AS (
    WITH customer_deduplicated AS (
    SELECT DISTINCT *
    FROM masked_data.customer
    WHERE customer_id IS NOT NULL
      AND BTRIM(customer_id) <> ''
),
customer_resolved AS (
    SELECT
        customer_id,
        CASE
            WHEN (
            COUNT(DISTINCT "customer_code")
            + CASE
                WHEN COUNT(*) > COUNT("customer_code") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("customer_code")
            ELSE NULL
        END AS "customer_code",
CASE
            WHEN (
            COUNT(DISTINCT "membership_code")
            + CASE
                WHEN COUNT(*) > COUNT("membership_code") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("membership_code")
            ELSE NULL
        END AS "membership_code",
CASE
            WHEN (
            COUNT(DISTINCT "member_level_id")
            + CASE
                WHEN COUNT(*) > COUNT("member_level_id") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("member_level_id")
            ELSE NULL
        END AS "member_level_id",
CASE
            WHEN (
            COUNT(DISTINCT "member_level_name")
            + CASE
                WHEN COUNT(*) > COUNT("member_level_name") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("member_level_name")
            ELSE NULL
        END AS "member_level_name",
CASE
            WHEN (
            COUNT(DISTINCT "customer_category_id")
            + CASE
                WHEN COUNT(*) > COUNT("customer_category_id") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("customer_category_id")
            ELSE NULL
        END AS "customer_category_id",
CASE
            WHEN (
            COUNT(DISTINCT "branch_id")
            + CASE
                WHEN COUNT(*) > COUNT("branch_id") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("branch_id")
            ELSE NULL
        END AS "branch_id",
CASE
            WHEN (
            COUNT(DISTINCT "birthday")
            + CASE
                WHEN COUNT(*) > COUNT("birthday") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("birthday")
            ELSE NULL
        END AS "birthday",
CASE
            WHEN (
            COUNT(DISTINCT "gender")
            + CASE
                WHEN COUNT(*) > COUNT("gender") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("gender")
            ELSE NULL
        END AS "gender",
CASE
            WHEN (
            COUNT(DISTINCT "district")
            + CASE
                WHEN COUNT(*) > COUNT("district") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("district")
            ELSE NULL
        END AS "district",
CASE
            WHEN (
            COUNT(DISTINCT "province")
            + CASE
                WHEN COUNT(*) > COUNT("province") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("province")
            ELSE NULL
        END AS "province",
CASE
            WHEN (
            COUNT(DISTINCT "is_inactive")
            + CASE
                WHEN COUNT(*) > COUNT("is_inactive") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("is_inactive")
            ELSE NULL
        END AS "is_inactive",
CASE
            WHEN (
            COUNT(DISTINCT "created_at")
            + CASE
                WHEN COUNT(*) > COUNT("created_at") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("created_at")
            ELSE NULL
        END AS "created_at",
CASE
            WHEN (
            COUNT(DISTINCT "updated_at")
            + CASE
                WHEN COUNT(*) > COUNT("updated_at") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("updated_at")
            ELSE NULL
        END AS "updated_at",
CASE
            WHEN (
            COUNT(DISTINCT "ingested_at")
            + CASE
                WHEN COUNT(*) > COUNT("ingested_at") THEN 1
                ELSE 0
              END
        ) <= 1
                THEN MIN("ingested_at")
            ELSE NULL
        END AS "ingested_at",

        COUNT(*) > 1 AS has_attribute_conflict,

        CONCAT_WS(
            ', ',
            CASE
            WHEN (
            COUNT(DISTINCT "customer_code")
            + CASE
                WHEN COUNT(*) > COUNT("customer_code") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'customer_code'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "membership_code")
            + CASE
                WHEN COUNT(*) > COUNT("membership_code") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'membership_code'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "member_level_id")
            + CASE
                WHEN COUNT(*) > COUNT("member_level_id") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'member_level_id'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "member_level_name")
            + CASE
                WHEN COUNT(*) > COUNT("member_level_name") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'member_level_name'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "customer_category_id")
            + CASE
                WHEN COUNT(*) > COUNT("customer_category_id") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'customer_category_id'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "branch_id")
            + CASE
                WHEN COUNT(*) > COUNT("branch_id") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'branch_id'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "birthday")
            + CASE
                WHEN COUNT(*) > COUNT("birthday") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'birthday'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "gender")
            + CASE
                WHEN COUNT(*) > COUNT("gender") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'gender'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "district")
            + CASE
                WHEN COUNT(*) > COUNT("district") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'district'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "province")
            + CASE
                WHEN COUNT(*) > COUNT("province") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'province'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "is_inactive")
            + CASE
                WHEN COUNT(*) > COUNT("is_inactive") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'is_inactive'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "created_at")
            + CASE
                WHEN COUNT(*) > COUNT("created_at") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'created_at'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "updated_at")
            + CASE
                WHEN COUNT(*) > COUNT("updated_at") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'updated_at'
            ELSE NULL
        END,
CASE
            WHEN (
            COUNT(DISTINCT "ingested_at")
            + CASE
                WHEN COUNT(*) > COUNT("ingested_at") THEN 1
                ELSE 0
              END
        ) > 1 THEN 'ingested_at'
            ELSE NULL
        END
        ) AS conflicting_columns

    FROM customer_deduplicated
    GROUP BY customer_id
),
customer_keys AS (
    SELECT customer_id
    FROM customer_resolved

    UNION

    SELECT customer_id
    FROM masked_data.customer_points
    WHERE customer_id IS NOT NULL
      AND BTRIM(customer_id) <> ''

    UNION

    SELECT customer_id
    FROM masked_data.invoice
    WHERE is_revenue_valid = 'true'
      AND is_cancelled = 'false'
      AND customer_id IS NOT NULL
      AND BTRIM(customer_id) <> ''
)
SELECT
    k.customer_id,
    c.customer_code,

    COALESCE(
        NULLIF(
            NULLIF(BTRIM(c.member_level_name), '(blank)'),
            ''
        ),
        'Unknown'
    ) AS member_level_name,

    COALESCE(
        NULLIF(
            NULLIF(BTRIM(c.gender), '(blank)'),
            ''
        ),
        'Unknown'
    ) AS customer_gender,

    NULLIF(
        NULLIF(BTRIM(c.district), '(blank)'),
        ''
    ) AS customer_district,

    NULLIF(
        NULLIF(BTRIM(c.province), '(blank)'),
        ''
    ) AS customer_province,

    COALESCE(
        NULLIF(
            NULLIF(BTRIM(cp.card_name), '(blank)'),
            ''
        ),
        'Unknown'
    ) AS loyalty_card_name,

    NULLIF(
        NULLIF(BTRIM(cp.total_point), '(blank)'),
        ''
    )::numeric AS loyalty_points,

    c.customer_id IS NOT NULL AS has_customer_record,
    cp.customer_id IS NOT NULL AS has_loyalty_record,
    c.customer_id IS NULL AS is_customer_missing,

    c.has_attribute_conflict,
    c.conflicting_columns,

    (
        NULLIF(
            NULLIF(BTRIM(cp.total_point), '(blank)'),
            ''
        )::numeric < 0
    ) AS is_negative_loyalty_points

FROM customer_keys AS k
LEFT JOIN customer_resolved AS c
  ON k.customer_id = c.customer_id
LEFT JOIN masked_data.customer_points AS cp
  ON k.customer_id = cp.customer_id
),
fact_invoice AS (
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

FROM typed_invoices
),
customer_activity AS (
    SELECT
        customer_id,

        COUNT(*) AS valid_invoice_count_2025,

        COUNT(*) FILTER (
            WHERE is_sale_invoice
        ) AS purchase_count_2025,

        SUM(revenue) AS net_spend_2025,

        MIN(invoice_date) FILTER (
            WHERE is_sale_invoice
        ) AS first_purchase_date_2025,

        MAX(invoice_date) FILTER (
            WHERE is_sale_invoice
        ) AS last_purchase_date_2025

    FROM fact_invoice
    WHERE customer_id IS NOT NULL
      AND invoice_date >= DATE '2025-01-01'
      AND invoice_date < DATE '2026-01-01'

    GROUP BY customer_id
)
SELECT
    b.*,

    COALESCE(
        a.valid_invoice_count_2025, 0
    ) AS valid_invoice_count_2025,

    COALESCE(
        a.purchase_count_2025, 0
    ) AS purchase_count_2025,

    COALESCE(
        a.net_spend_2025, 0::numeric
    ) AS net_spend_2025,

    a.first_purchase_date_2025,
    a.last_purchase_date_2025,

    DATE_TRUNC(
        'month',
        a.first_purchase_date_2025
    )::date AS first_observed_cohort_month,

    TO_CHAR(
        a.first_purchase_date_2025,
        'YYYY-MM'
    ) AS first_observed_cohort_label,

    DATE '2025-12-31' AS rfm_reference_date,

    DATE '2025-12-31' - a.last_purchase_date_2025
        AS recency_days_2025,

    COALESCE(
        a.purchase_count_2025, 0
    ) > 0 AS has_purchase_2025,

    COALESCE(
        a.purchase_count_2025, 0
    ) >= 2 AS is_repeat_customer_2025

FROM customer_base AS b
LEFT JOIN customer_activity AS a
  ON b.customer_id = a.customer_id
),
rfm_scores AS (
    SELECT
        customer_id,

        NTILE(5) OVER (
            ORDER BY recency_days_2025 DESC, customer_id
        ) AS r_score,

        LEAST(purchase_count_2025, 5)::integer AS f_score,

        NTILE(5) OVER (
            ORDER BY net_spend_2025, customer_id
        ) AS m_score

    FROM customer_metrics
    WHERE has_purchase_2025
      AND net_spend_2025 > 0
)
SELECT
    c.*,

    (
        c.has_purchase_2025
        AND c.net_spend_2025 > 0
    ) AS is_rfm_eligible,

    r.r_score,
    r.f_score,
    r.m_score,

    CASE
        WHEN r.customer_id IS NOT NULL
            THEN CONCAT(r.r_score, r.f_score, r.m_score)
        ELSE NULL
    END AS rfm_code,

    CASE
        WHEN NOT c.has_purchase_2025
            THEN 'No observed purchase'

        WHEN c.net_spend_2025 <= 0
            THEN 'Non-positive net spend'

        WHEN r.r_score >= 4
         AND r.f_score >= 4
         AND r.m_score >= 4
            THEN 'Champions'

        WHEN r.r_score >= 3
         AND r.f_score >= 2
            THEN 'Loyal customers'

        WHEN r.r_score <= 2
         AND r.m_score >= 4
            THEN 'High-value at risk'

        WHEN r.r_score <= 2
         AND r.f_score >= 2
            THEN 'At risk'

        WHEN r.r_score >= 4
         AND r.f_score = 1
            THEN 'Recent one-time customers'

        WHEN r.r_score <= 2
         AND r.f_score = 1
            THEN 'Inactive one-time customers'

        ELSE 'Potential / needs attention'
    END AS rfm_segment

FROM customer_metrics AS c
LEFT JOIN rfm_scores AS r
  ON c.customer_id = r.customer_id;
