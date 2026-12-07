-- Grain: one SKU code.
-- Preserve original product keys when joining source tables.
-- Include unmatched SKU codes found on valid item lines.
-- Missing attributes remain Unknown; missing gender is not Unisex.
-- Brand grouping is an analytical working rule, not verified ownership.
-- Character brands: Disney, Hello Kitty and Bonbonribbon.
-- Own-brand proxy: Rabity with the Commercial source label.
-- Preserve original brand and license labels for review.
-- Brand comparisons must retain other and unknown groups in totals.

WITH product_keys AS (
    SELECT sku AS sku_code
    FROM masked_data.sku

    UNION

    SELECT d.item_code AS sku_code
    FROM masked_data.invoice_detail AS d
    JOIN masked_data.invoice AS i
      ON d.invoice_id = i.invoice_id
    WHERE i.is_revenue_valid = 'true'
      AND i.is_cancelled = 'false'
      AND d.line_type = 'item'
),
product_attributes AS (
    SELECT
        k.sku_code,
        s.sku_name,
        s.item_no,

        COALESCE(
            NULLIF(BTRIM(it.product_name), ''),
            NULLIF(BTRIM(s.sku_name), ''),
            k.sku_code
        ) AS product_name,

        NULLIF(NULLIF(BTRIM(it.group_cat), '(blank)'), '')
            AS group_cat,
        NULLIF(NULLIF(BTRIM(it.category), '(blank)'), '')
            AS category,
        NULLIF(NULLIF(BTRIM(it.subcat), '(blank)'), '')
            AS subcat,
        NULLIF(NULLIF(BTRIM(it.gender), '(blank)'), '')
            AS product_gender,
        NULLIF(NULLIF(BTRIM(it.season), '(blank)'), '')
            AS season,
        NULLIF(NULLIF(BTRIM(it.collection), '(blank)'), '')
            AS collection,
        NULLIF(NULLIF(BTRIM(it.characters), '(blank)'), '')
            AS characters,

        s.size_code,
        s.size_name AS size_name_raw,
        NULLIF(NULLIF(BTRIM(s.size_name), '(blank)'), '')
            AS size_name,
        NULLIF(NULLIF(BTRIM(s.color_name), '(blank)'), '')
            AS color_name,

        it.group_brand AS group_brand_raw,
        it.licenses AS licenses_raw,

        NULLIF(NULLIF(BTRIM(it.group_brand), '(blank)'), '')
            AS group_brand,
        NULLIF(NULLIF(BTRIM(it.licenses), '(blank)'), '')
            AS licenses,

        s.sku IS NULL AS is_sku_missing,

        (
            s.sku IS NOT NULL
            AND it.item IS NULL
        ) AS is_item_missing

    FROM product_keys AS k
    LEFT JOIN masked_data.sku AS s
      ON k.sku_code = s.sku
    LEFT JOIN masked_data.item AS it
      ON s.item_no = it.item
)
SELECT
    sku_code,
    sku_name,
    item_no,
    product_name,

    COALESCE(group_cat, 'Unknown') AS group_cat,
    COALESCE(category, 'Unknown') AS category,
    COALESCE(subcat, 'Unknown') AS subcat,
    COALESCE(product_gender, 'Unknown') AS product_gender,
    COALESCE(season, 'Unknown') AS season,
    COALESCE(collection, 'Unknown') AS collection,
    COALESCE(characters, 'Unknown') AS characters,

    size_code,
    size_name_raw,

    CASE
        WHEN is_sku_missing THEN 'Unknown'
        ELSE COALESCE(size_name, 'Unspecified size')
    END AS size_name,

    COALESCE(color_name, 'Unknown') AS color_name,

    group_brand_raw,
    licenses_raw,
    COALESCE(group_brand, 'Unknown') AS group_brand,
    COALESCE(licenses, 'Unknown') AS licenses,

    CASE
        WHEN LOWER(group_brand) IN (
            'disney', 'hello kitty', 'bonbonribbon'
        ) THEN 'Character brand'

        WHEN LOWER(group_brand) = 'rabity'
         AND LOWER(licenses) = 'commercial'
            THEN 'Own brand'

        WHEN LOWER(licenses) IN (
            'bản quyền', 'bản quyền khác'
        ) THEN 'Other licensed brand'

        WHEN group_brand IS NULL THEN 'Unknown'

        ELSE 'Other / unclassified'
    END AS brand_type,

    collection IS NULL AS is_collection_missing,
    product_gender IS NULL AS is_product_gender_missing,
    is_sku_missing,
    is_item_missing

FROM product_attributes;
