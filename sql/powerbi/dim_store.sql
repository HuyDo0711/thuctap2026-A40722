-- Grain: one store code.
-- Include source stores and store codes on valid invoices.
-- Preserve unmatched transaction keys and flag missing attributes.
-- Keep geographic region separate from store channel.
-- Missing status is Unknown, not Active.
-- Raw opening and closing dates are retained without interpretation.
-- Closure status does not establish when a store closed.

WITH store_keys AS (
    SELECT location_code AS branch_code
    FROM masked_data.branch

    UNION

    SELECT branch_code
    FROM masked_data.invoice
    WHERE is_revenue_valid = 'true'
      AND is_cancelled = 'false'
)
SELECT
    k.branch_code,

    COALESCE(
        NULLIF(BTRIM(b.location_name), ''),
        k.branch_code
    ) AS branch_name,

    COALESCE(
        NULLIF(BTRIM(b.channel), ''),
        'Unknown'
    ) AS branch_channel,

    b.area AS branch_area_raw,

    CASE
        WHEN BTRIM(b.area) IN ('North', 'Middle', 'South')
            THEN BTRIM(b.area)
        ELSE 'Unknown'
    END AS geographic_region,

    COALESCE(
        NULLIF(BTRIM(b.door_type), ''),
        'Unknown'
    ) AS door_type,

    COALESCE(
        NULLIF(BTRIM(b.status), ''),
        'Unknown'
    ) AS store_status,

    b.city,
    b.address,
    b.open_date AS open_date_raw,
    b.close_date AS close_date_raw,

    b.location_code IS NULL AS is_branch_missing,

    CASE
        WHEN NULLIF(BTRIM(b.status), '') IS NULL THEN NULL
        ELSE LOWER(b.status) LIKE '%closed%'
    END AS is_branch_marked_closed

FROM store_keys AS k
LEFT JOIN masked_data.branch AS b
  ON k.branch_code = b.location_code;
