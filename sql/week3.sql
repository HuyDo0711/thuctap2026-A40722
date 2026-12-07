--Q1: “Doanh thu tháng này tăng hay giảm bao nhiêu % so với tháng trước?” 
select  extract(month from invoice_date::timestamp) as month,
        extract(year from invoice_date::timestamp) as year,
        sum(actual_amount::numeric) as total_amount,
        lag(sum(actual_amount::numeric)) over(order by extract(year from invoice_date::timestamp), extract(month from invoice_date::timestamp)) as prev_month_total_amount,
        (sum(actual_amount::numeric) - lag(sum(actual_amount::numeric)) over(order by extract(year from invoice_date::timestamp), extract(month from invoice_date::timestamp))) / lag(sum(actual_amount::numeric)) over(order by extract(year from invoice_date::timestamp), extract(month from invoice_date::timestamp)) * 100 as percentage_change
from masked_data.invoice
group by extract(month from invoice_date::timestamp), extract(year from invoice_date::timestamp);

/*"month","year","total_amount","prev_month_total_amount","percentage_change"
"1","2025","19524706138.0","",""
"2","2025","4258863030.0","19524706138.0","-78.18731303867780650100"
"3","2025","7028012109.0","4258863030.0","65.02085320644838864400"
"4","2025","11179639979.0","7028012109.0","59.07257707600514892600"
"5","2025","11650139735.0","11179639979.0","4.20854121316780911300"
"6","2025","11427178560.0","11650139735.0","-1.91380687332159282500"
"7","2025","9354604399.0","11427178560.0","-18.13723440233001837300"
"8","2025","11673799521.0","9354604399.0","24.79201709746186777300"
"9","2025","9643988953.0","11673799521.0","-17.38774564655297886700"
"10","2025","10424594670.0","9643988953.0","8.09422035637207350100"
"11","2025","12877483967.0","10424594670.0","23.52982897319690224500"
"12","2025","13743729942.0","12877483967.0","6.72682627460342929300"
*/

--Q2:“Trong từng miền, cửa hàng nào đứng thứ mấy?”
select  b.area,
        b.location_name,
        b.channel,
        sum(actual_amount::numeric) as total_amount,
        rank() over(partition by b.area order by sum(actual_amount::numeric) desc) as rank
from masked_data.invoice as i
left join masked_data.branch as b on i.branch_code = b.location_code
where b.channel = 'Retail'
group by b.area, b.location_name, b.channel

/*"area","location_name","channel","total_amount","rank"
"Middle","PN - Vincom Đà Nẵng","Retail","6336760789.0","1"
"Middle","PN - Vincom Trần Phú Nha Trang","Retail","1216223794.0","2"
"North","PB - Aeon TH225 Long Biên","Retail","4723214770.0","1"
"North","PB - Siêu Thị Aeon Long Biên","Retail","4067803193.0","2"
"North","PB - Siêu Thị Aeon Hà Đông","Retail","3656674588.0","3"
"North","PB - Aeon TH323 Hà Đông","Retail","3459720053.0","4"
"North","PB - Vincom Bắc Ninh","Retail","3156245940.0","5"
"North","PB - Aeon TH351 Hải Phòng","Retail","3103635782.0","6"
"North","PB - Vincom Hạ Long","Retail","2428480520.0","7"
"North","PB - Siêu Thị Aeon Hải Phòng","Retail","1888525614.0","8"
"North","PB - BigC Thăng Long","Retail","1884405834.0","9"
"North","PB - Vincom Bắc Từ Liêm","Retail","1452774269.0","10"
"North","PB - Vincom Ocean Park","Retail","1160619001.0","11"
"North","PB - Vinatex Bà Triệu","Retail","794478000.0","12"
"North","PB - Vincom Trần Duy Hưng","Retail","722647968.0","13"
"North","PB - Vincom Việt Trì","Retail","556380800.0","14"
"South","PN - Sense City Phạm Văn Đồng","Retail","6218302369.0","1"
"South","PN - Aeon Tân Phú S57","Retail","5576849380.0","2"
"South","PN - Hai Bà Trưng","Retail","5267893308.0","3"
"South","PN - Vạn Hạnh","Retail","4829870580.0","4"
"South","PN - Aeon Bình Tân S17","Retail","3926763264.0","5"
"South","PN - Takashimaya","Retail","3830215700.0","6"
"South","PN - Vincom Grand Park","Retail","3275490087.0","7"
"South","PN - Lotte Gò Vấp","Retail","3201606420.0","8"
"South","PN - Nguyễn Thị Thập","Retail","3147950100.0","9"
"South","PN - Estella","Retail","3133377039.0","10"
"South","PN - Sc Vivo City Q7","Retail","2915525540.0","11"
"South","PN - Quang Trung","Retail","2529967254.0","12"
"South","PN - Aeon Bình Dương F24","Retail","2495599171.0","13"
"South","PN - Parc Mall","Retail","2439893720.0","14"
"South","PN - Vincom Biên Hòa","Retail","2439559252.0","15"
"South","PN - Aeon Siêu Thị Tân Phú","Retail","2415244828.0","16"
"South","PN - Lotte Vũng Tàu","Retail","2371742680.0","17"
"South","PN - Aeon Siêu Thị Bình Tân","Retail","2333384818.0","18"
"South","PN - Hùng Vương Plaza","Retail","2240009369.0","19"
"South","PN - Aeon Siêu Thị Bình Dương","Retail","2056742490.0","20"
"South","PN - 59 Lê Duẩn","Retail","1707131570.0","21"
"South","PN - Nguyễn Đình Chiểu","Retail","470558320.0","22"
"South","PN - Event Emart","Retail","128709950.0","23"
"South","PN - Go Ninh Thuận","Retail","106980350.0","24"
"South","PN - Vincom Ninh Thuận","Retail","66120950.0","25"
*/

--Q3: “Top 3 sản phẩm của từng ngành hàng?”
with cte as(
select  it.group_cat,
        it.product_name,
        sum(i.actual_amount::numeric) as total_amount,
        row_number() over(partition by it.group_cat order by sum(i.actual_amount::numeric) desc) as rank
from masked_data.invoice as i
left join masked_data.invoice_detail as id on i.invoice_id = id.invoice_id
left join masked_data.sku as s on id.item_code = s.sku 
left join masked_data.item as it on s.item_no= it.item
group by it.group_cat, it.product_name
)

select * from cte
where rank <= 3


/*"group_cat","product_name","total_amount","rank"
"01. Top (áo)","Áo sơ mi ngắn tay bé trai - 902.011","4450168422.0","1"
"01. Top (áo)","Áo thun ngắn tay bé gái - 900.014","3713090795.0","2"
"01. Top (áo)","Áo thun cổ bẻ ngắn tay bé trai - 901.004","3662750909.0","3"
"02. Bottom (quần & chân váy)","Quần sooc bò bé gái - 931.011","3517465043.0","1"
"02. Bottom (quần & chân váy)","Chân váy bé gái - 955.022","3472502481.0","2"
"02. Bottom (quần & chân váy)","Quần sooc thô bé trai - 932.023","3367250571.0","3"
"03. Dress (đầm & yếm)","Đầm voan sát nách bé gái - 952.008","3694424156.0","1"
"03. Dress (đầm & yếm)","Đầm thô SN BG 952.006","3678973375.0","2"
"03. Dress (đầm & yếm)","Đầm thun ngắn tay bé gái - 950.053","3588622377.0","3"
"04. Set (bộ)","Bộ thun ngắn tay bé trai - 560.052","3254023652.0","1"
"04. Set (bộ)","Bộ thun ngắn tay bé gái - 960.042","2808629838.0","2"
"04. Set (bộ)","Bộ thun ngắn tay bé gái - 960.039","2553362629.0","3"
"05. Footwear","Giày búp bê bé gái - 986.002","1313776250.0","1"
"05. Footwear","Giày búp bê bé gái - 986.001","1212794113.0","2"
"05. Footwear","Sandal bé trai - 681.002","1148753943.0","3"
"06. Others","Túi đựng hàng Rabity loại nhỏ","29541945043.0","1"
"06. Others","Túi đựng hàng Rabity loại vừa","25763681943.0","2"
"06. Others","Túi giấy Rabity trung - 992.002","14186992650.0","3"
"","","912680271.0","1"
*/

--Q4:“Đến ngày X chúng ta đã đạt bao nhiêu doanh thu?” 

select     
    invoice_date::DATE AS date,
    sum(actual_amount::NUMERIC) AS daily_revenue,
    sum(sum(actual_amount::NUMERIC)) 
        OVER (
        ORDER BY invoice_date::DATE
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue
from masked_data.invoice
group by invoice_date::DATE
order by invoice_date::date
limit 10;

/*"date","daily_revenue","cumulative_revenue"
"2025-01-01","1152438770.0","1152438770.0"
"2025-01-02","314364701.0","1466803471.0"
"2025-01-03","422668105.0","1889471576.0"
"2025-01-04","728710500.0","2618182076.0"
"2025-01-05","824269827.0","3442451903.0"
"2025-01-06","358801126.0","3801253029.0"
"2025-01-07","414309429.0","4215562458.0"
"2025-01-08","462735282.0","4678297740.0"
"2025-01-09","440440866.0","5118738606.0"
"2025-01-10","525729840.0","5644468446.0"
*/

--Q5: “Xu hướng doanh thu có đang đi lên?” 
select     
    invoice_date::DATE AS date,
    sum(actual_amount::NUMERIC) AS daily_revenue,
    avg(sum(actual_amount::NUMERIC)) 
        OVER (
        ORDER BY invoice_date::DATE
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS moving_average_7_days
from masked_data.invoice
group by invoice_date::DATE

--doanh thu trung bình 7 ngày của toàn chuỗi, có thể thấy xu hướng doanh thu đang đi lên, đặc biệt là vào các dịp lễ lớn như Tết, 1/6, Black Friday,... Những đợt tăng mạnh thường xảy ra vào các thời điểm này do nhu cầu mua sắm tăng cao.

--Q6: Với mỗi customer_id: số hóa đơn, tổng chi, ngày mua đầu tiên, ngày mua gần nhất. Lưu thành view v_customer_summary.
create view v_customer_summary as
select 
    customer_id,
    count(invoice_id) as total_invoices,
    sum(actual_amount::NUMERIC) as total_spent,
    min(invoice_date::DATE) as first_purchase_date,
    max(invoice_date::DATE) as last_purchase_date
from masked_data.invoice
group by customer_id
order by customer_id
limit 10;

/*"customer_id","total_invoices","total_spent","first_purchase_date","last_purchase_date"
"C_0000781213921587","1","538000.0","2025-01-26","2025-01-26"
"C_00009ad00041e98b","1","697400.0","2025-01-19","2025-01-19"
"C_00009edf6cea76e2","1","1298000.0","2025-10-14","2025-10-14"
"C_000118b3e7f802a5","1","1086000.0","2025-01-19","2025-01-19"
"C_00015b6c71e0bc51","1","169000.0","2025-01-24","2025-01-24"
"C_0002655b2932486b","1","299000.0","2025-05-10","2025-05-10"
"C_0003903c8fe5be87","1","1515000.0","2025-08-30","2025-08-30"
"C_00046cec171c0b4b","1","1286000.0","2025-07-31","2025-07-31"
"C_0006c6eebe43c42f","2","3150000.0","2025-08-11","2025-11-20"
"C_0006f4d74c0c0cbd","1","986000.0","2025-01-01","2025-01-01"
*/

--Q7: “Bao nhiêu % khách quay lại mua lần 2?” — phân bố số lần mua (1, 2, 3, 4, 5+ lần) và tỷ lệ khách mua ≥ 2 lần.
WITH customer_purchase_counts AS (
    SELECT
        customer_id,
        COUNT(DISTINCT invoice_id) AS purchase_count
    FROM masked_data.invoice
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
    HAVING COUNT(DISTINCT invoice_id) > 0
),
purchase_distribution AS (
    SELECT
        LEAST(purchase_count, 5) AS purchase_group,
        COUNT(*) AS customer_count
    FROM customer_purchase_counts
    GROUP BY LEAST(purchase_count, 5)
)
SELECT
    CASE
        WHEN purchase_group = 5 THEN '5+'
        ELSE purchase_group::TEXT 
    END AS purchase_frequency,
    customer_count,
    ROUND(
        customer_count * 100.0 / SUM(customer_count) OVER (),
        2
    ) AS percentage_of_customers,
    ROUND(
        SUM(
            CASE WHEN purchase_group >= 2 THEN customer_count ELSE 0 END
        ) OVER () * 100.0 / SUM(customer_count) OVER (),
        2
    ) AS repeat_customer_percentage
FROM purchase_distribution
ORDER BY purchase_group;

--Q8: “Khách quay lại sau bao lâu?” — khoảng cách trung bình (ngày) giữa hai lần mua liên tiếp, so sánh giữa các hạng thành viên.

with customer_purchase_intervals as (
    select 
        customer_id,
        member_level,
        EXTRACT(DAY FROM (invoice_date::timestamp - LAG(invoice_date::timestamp) OVER (PARTITION BY customer_id ORDER BY invoice_date::timestamp))) AS days_between_purchases
    from masked_data.invoice
)
select 
    member_level,
    AVG(days_between_purchases) as avg_days_between_purchases
from customer_purchase_intervals
where member_level is not null and days_between_purchases is not null
group by member_level

/*"member_level","avg_days_between_purchases"
"Thỏ Kim Cương","36.7990945104697227"
"Thỏ Bạch Kim","55.1381042059008161"
"Thỏ Vàng","69.9630662946725123"
"Thỏ Bạc","74.9455894476504534"
"Thỏ Nhí","57.9370114524631885"
*/

--Q9: Cohort: nhóm khách theo tháng mua đầu tiên; với mỗi cohort, tính % khách còn mua ở tháng +1, +2, +3.

select 
    cohort_month::date AS cohort_month,
    COUNT(DISTINCT customer_id) AS cohort_size,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN purchase_month = cohort_month + INTERVAL '1 month'
            THEN customer_id
        END) * 100.0 / COUNT(DISTINCT customer_id),
        2
    ) AS month_plus_1_retention_rate,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN purchase_month = cohort_month + INTERVAL '2 months'
            THEN customer_id
        END) * 100.0 / COUNT(DISTINCT customer_id),
        2
    ) AS month_plus_2_retention_rate,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN purchase_month = cohort_month + INTERVAL '3 months'
            THEN customer_id
        END) * 100.0 / COUNT(DISTINCT customer_id),
        2
    ) AS month_plus_3_retention_rate
FROM (
    SELECT
        customer_id,
        DATE_TRUNC(
            'month',
            MIN(invoice_date::timestamp) OVER (PARTITION BY customer_id)
        ) AS cohort_month,
        DATE_TRUNC('month', invoice_date::timestamp) AS purchase_month
    FROM masked_data.invoice
    WHERE customer_id IS NOT NULL
      AND invoice_date IS NOT NULL) as cohort_data
group by cohort_month
order by cohort_month;

--Q10: Chấm điểm RFM: dùng NTILE(5) cho Recency, Frequency, Monetary (tính đến 31/12/2025), rồi đếm số khách theo từng nhóm điểm.
WITH customer_rfm AS (
    SELECT
        customer_id,
        DATE '2025-12-31' - MAX(invoice_date::timestamp)::date AS recency_days,
        COUNT(DISTINCT invoice_id) AS frequency,
        SUM(actual_amount::numeric) AS monetary
    FROM masked_data.invoice
    WHERE customer_id IS NOT NULL
      AND invoice_date::timestamp < TIMESTAMP '2026-01-01 00:00:00'
    GROUP BY customer_id
),
rfm_scores AS (
    SELECT
        customer_id,
        NTILE(5) OVER (ORDER BY recency_days DESC, customer_id) AS recency_score,
        NTILE(5) OVER (ORDER BY frequency ASC, customer_id) AS frequency_score,
        NTILE(5) OVER (ORDER BY monetary ASC NULLS FIRST, customer_id) AS monetary_score
    FROM customer_rfm
)
SELECT
     s.score,
    COUNT(*) FILTER (WHERE r.recency_score = s.score) AS recency_customers,
    COUNT(*) FILTER (WHERE r.frequency_score = s.score) AS frequency_customers,
    COUNT(*) FILTER (WHERE r.monetary_score = s.score) AS monetary_customers
FROM generate_series(1, 5) AS s(score)
LEFT JOIN rfm_scores AS r
    ON s.score IN (r.recency_score, r.frequency_score, r.monetary_score)
GROUP BY s.score
ORDER BY s.score;

--Q11:	Tỷ lệ trả hàng theo group_cat và theo size. Nhóm nào bị trả nhiều nhất?

WITH totals AS (
    SELECT
        i.group_cat,
        s.size_code,
        s.size_name,
        SUM(CASE WHEN d.quantity::numeric > 0 THEN d.quantity::numeric ELSE 0 END) AS sold_amount,
        SUM(CASE WHEN d.quantity::numeric < 0 THEN -d.quantity::numeric ELSE 0 END) AS returned_amount
    FROM masked_data.invoice_detail AS d
    JOIN masked_data.sku AS s ON s.sku = d.item_code
    JOIN masked_data.item AS i ON i.item = s.item_no
    WHERE d.line_type = 'item'
    GROUP BY i.group_cat, s.size_code, s.size_name
),
rates AS (
    SELECT
        *,
        returned_amount::numeric / NULLIF(sold_amount, 0) AS return_rate
    FROM totals
)
SELECT
    group_cat,
    size_code,
    size_name,
    sold_amount,
    returned_amount,
    ROUND(return_rate * 100, 2) AS return_rate_percentage,
    COALESCE(return_rate = MAX(return_rate) OVER (), false) AS highest_return_rate
FROM rates
ORDER BY return_rate DESC NULLS LAST, returned_amount DESC,
         group_cat, size_code, size_name;

-- Q12:	Top 10 cửa hàng Retail theo doanh thu, kèm số hóa đơn và AOV.

SELECT
    b.location_code AS store_code,
    b.location_name AS store_name,
    SUM(i.actual_amount::numeric) AS revenue,
    COUNT(*) AS invoice_count,
    ROUND(SUM(i.actual_amount::numeric) / COUNT(*), 2) AS aov
FROM masked_data.invoice AS i
JOIN masked_data.branch AS b
    ON b.location_code = i.branch_code
WHERE b.channel = 'Retail'
  AND LOWER(TRIM(i.is_revenue_valid)) IN ('true')
GROUP BY b.location_code, b.location_name
ORDER BY revenue DESC NULLS LAST, store_code
LIMIT 10;


-- Q13:	Top 10 SKU bán chạy nhất theo tổng số lượng: mã SKU, tên, màu, size, số lượng.

SELECT
    s.sku AS sku_code,
    s.sku_name,
    s.color_name,
    s.size_name,
    SUM(d.quantity::numeric) AS sold_quantity
FROM masked_data.invoice_detail AS d
JOIN masked_data.sku AS s
    ON s.sku = d.item_code
WHERE d.line_type = 'item'
  AND d.quantity::numeric > 0
GROUP BY s.sku, s.sku_name, s.color_name, s.size_name
ORDER BY sold_quantity DESC, sku_code ASC
LIMIT 10;

-- Q14:	Doanh thu dòng hàng theo group_cat.	

SELECT
    i.group_cat,
    SUM(d.total_amount::numeric) AS line_revenue
FROM masked_data.invoice_detail AS d
JOIN masked_data.sku AS s
    ON s.sku = d.item_code
JOIN masked_data.item AS i
    ON i.item = s.item_no
WHERE d.line_type = 'item'
GROUP BY i.group_cat
ORDER BY line_revenue DESC NULLS LAST, i.group_cat;

-- Q15:	Doanh thu theo item.gender (Bé gái, Bé trai, Trẻ em, Unisex) và theo season.

SELECT
    i.gender,
    i.season,
    SUM(d.total_amount::numeric) AS line_revenue
FROM masked_data.invoice_detail AS d
JOIN masked_data.sku AS s
    ON s.sku = d.item_code
JOIN masked_data.item AS i
    ON i.item = s.item_no
WHERE d.line_type = 'item'
GROUP BY i.gender, i.season
ORDER BY line_revenue DESC, i.gender, i.season;

