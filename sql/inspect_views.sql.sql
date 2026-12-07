SELECT
    expected.view_name,
    v.table_name IS NOT NULL AS view_exists
FROM (
    VALUES
        ('v_sales_line'),
        ('v_customer_summary'),
        ('v_daily_sales')
) AS expected(view_name)
LEFT JOIN information_schema.views AS v
    ON v.table_schema = 'public'
   AND v.table_name = expected.view_name
ORDER BY expected.view_name;

SELECT
    table_name AS view_name,
    ordinal_position AS column_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN (
      'v_sales_line',
      'v_customer_summary',
      'v_daily_sales'
  )
ORDER BY table_name, ordinal_position;

SELECT
    table_name AS view_name,
    ordinal_position AS column_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN ('v_sales_line', 'v_daily_sales')
ORDER BY table_name, ordinal_position;

