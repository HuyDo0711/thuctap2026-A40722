-- Grain: one nonblank customer ID.
-- Remove fully identical source copies before resolving conflicts.
-- A null and a nonnull value count as different attribute variants.
-- Preserve consistent attributes; leave conflicting attributes null.
-- Membership tier comes from customer.member_level_name.
-- Include loyalty-only and transaction-only customer IDs.
-- Preserve missing and negative loyalty point values.
-- Guest invoices retain null customer_id in the fact tables.
-- Source membership tiers are not historical tiers at purchase time.
-- Purchase metrics will be added in the final customer dimension.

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
  ON k.customer_id = cp.customer_id;
