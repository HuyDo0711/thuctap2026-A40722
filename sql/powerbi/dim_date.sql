-- Grain: one calendar day, covering the full year 2025.
-- Holiday reference: Vietnamese public-administration calendar.
-- Weekend extensions and swapped days off are excluded from is_holiday.
-- Holiday flags do not represent store closure dates.
-- Source: Government announcement 6150/TB-BLDTBXH, 2024-12-03.
-- Hung Kings Commemoration date: 2025-04-07.
-- ISO week numbers must be used with iso_year.

WITH calendar AS (
    SELECT day_value::date AS date
    FROM generate_series(
        TIMESTAMP '2025-01-01',
        TIMESTAMP '2025-12-31',
        INTERVAL '1 day'
    ) AS dates(day_value)
),
holiday_periods (
    start_date,
    end_date,
    holiday_name
) AS (
    VALUES
        (
            DATE '2025-01-01',
            DATE '2025-01-01',
            'New Year'
        ),
        (
            DATE '2025-01-27',
            DATE '2025-01-31',
            'Lunar New Year'
        ),
        (
            DATE '2025-04-07',
            DATE '2025-04-07',
            'Hung Kings Commemoration'
        ),
        (
            DATE '2025-04-30',
            DATE '2025-04-30',
            'Reunification Day'
        ),
        (
            DATE '2025-05-01',
            DATE '2025-05-01',
            'International Labour Day'
        ),
        (
            DATE '2025-09-01',
            DATE '2025-09-02',
            'National Day Holiday'
        )
)
SELECT
    c.date,
    TO_CHAR(c.date, 'YYYYMMDD')::integer AS date_key,
    EXTRACT(YEAR FROM c.date)::integer AS year,

    EXTRACT(MONTH FROM c.date)::integer AS month_no,
    'Month ' || TO_CHAR(c.date, 'MM') AS month_name,
    'M' || TO_CHAR(c.date, 'MM') AS month_short,
    TO_CHAR(c.date, 'YYYY-MM') AS year_month,
    TO_CHAR(c.date, 'YYYYMM')::integer AS year_month_sort,

    EXTRACT(QUARTER FROM c.date)::integer AS quarter_no,
    'Q' || EXTRACT(QUARTER FROM c.date)::integer AS quarter_name,

    DATE_TRUNC('month', c.date)::date AS month_start,
    (
        DATE_TRUNC('month', c.date)
        + INTERVAL '1 month'
        - INTERVAL '1 day'
    )::date AS month_end,

    EXTRACT(DAY FROM c.date)::integer AS day_of_month,
    EXTRACT(ISODOW FROM c.date)::integer AS day_of_week,

    CASE EXTRACT(ISODOW FROM c.date)::integer
        WHEN 1 THEN 'Monday'
        WHEN 2 THEN 'Tuesday'
        WHEN 3 THEN 'Wednesday'
        WHEN 4 THEN 'Thursday'
        WHEN 5 THEN 'Friday'
        WHEN 6 THEN 'Saturday'
        WHEN 7 THEN 'Sunday'
    END AS day_name,

    EXTRACT(ISODOW FROM c.date) IN (6, 7) AS is_weekend,

    EXTRACT(ISOYEAR FROM c.date)::integer AS iso_year,
    EXTRACT(WEEK FROM c.date)::integer AS iso_week_no,
    TO_CHAR(c.date, 'IYYY-"W"IW') AS iso_year_week,
    DATE_TRUNC('week', c.date)::date AS week_start,

    h.holiday_name IS NOT NULL AS is_holiday,
    h.holiday_name

FROM calendar AS c
LEFT JOIN holiday_periods AS h
  ON c.date BETWEEN h.start_date AND h.end_date
ORDER BY c.date;
