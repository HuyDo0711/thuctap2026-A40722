# Phân tích dữ liệu bán lẻ với PostgreSQL, Python và Power BI

Dự án thực tập phân tích dữ liệu bán lẻ thời trang trẻ em trong năm 2025. Quy trình gồm khảo sát nguồn, kiểm tra chất lượng, làm sạch dữ liệu, phân tích khám phá và xây dựng báo cáo tương tác trên Power BI.

Báo cáo hỗ trợ theo dõi doanh thu theo thời gian, so sánh điểm bán, phân tích cơ cấu sản phẩm và tìm hiểu hành vi mua hàng. Các kết quả được diễn giải trong phạm vi dữ liệu quan sát; dự án chưa triển khai dự báo doanh thu hay đánh giá lợi nhuận.

## 1. Nội dung phân tích

- **Tổng quan:** doanh thu biến động như thế nào, các vùng đóng góp ra sao?
- **Điểm bán:** điểm bán nào đóng góp nhiều, mức độ tập trung doanh thu như thế nào?
- **Sản phẩm:** nhóm hàng nào chiếm tỷ trọng lớn, lượng trả phân bố theo ngành hàng và kích cỡ ra sao?
- **Khách hàng:** khách mua một lần hay nhiều lần, các nhóm RFM có đặc điểm gì, khách quay lại sau tháng mua đầu quan sát được như thế nào?

## 2. Công nghệ

| Công cụ | Vai trò |
| --- | --- |
| PostgreSQL | Lưu dữ liệu nguồn và cung cấp các view phục vụ truy vấn |
| Python, pandas, SQLAlchemy | Kết nối, kiểm tra, làm sạch và tổng hợp dữ liệu |
| PyArrow | Lưu và đọc dữ liệu Parquet |
| Matplotlib, Seaborn, SciPy | Trực quan hóa và hỗ trợ phân tích khám phá |
| Jupyter Notebook | Tổ chức mã phân tích cùng kết quả đầu ra |
| Visual Studio Code | Quản lý và chỉnh sửa mã nguồn, notebook, tài liệu |
| Power Query | Chuẩn bị dữ liệu cho mô hình Power BI |
| DAX | Tính chỉ tiêu theo ngữ cảnh lọc |
| Power BI Desktop | Xây dựng mô hình và báo cáo tương tác |

## 3. Nguồn dữ liệu

Các bảng gốc được khảo sát trong schema `masked_data`; các view phục vụ truy vấn nằm trong schema `public`. Cần kiểm tra lại schema và quyền truy cập khi chuyển sang môi trường khác.

| Bảng | Nội dung | Cấp độ ghi nhận |
| --- | --- | --- |
| `invoice` | Chứng từ, số tiền, thời gian, điểm bán và khách hàng | Một hóa đơn |
| `invoice_detail` | Sản phẩm, số lượng và số tiền chi tiết | Một dòng sản phẩm trên hóa đơn |
| `sku` | Mã biến thể sản phẩm và các thuộc tính liên quan | Một SKU |
| `item` | Mẫu sản phẩm và thuộc tính danh mục | Một mã mẫu sản phẩm |
| `branch` | Điểm bán, kênh, khu vực và loại mặt bằng | Một bản ghi danh mục điểm bán |
| `customer` | Hồ sơ và hạng thành viên | Một bản ghi khách hàng nguồn; cần xử lý mã trùng |
| `customer_points` | Thông tin tích điểm | Một bản ghi tài khoản tích điểm; cần kiểm tra khóa trước khi nối |

Các view `v_sales_line`, `v_customer_summary` và `v_daily_sales` được khảo sát về cấu trúc và định nghĩa. Luồng Power BI sử dụng các view mang tiền tố `v_pbi_` cùng các nguồn liên quan. Hai nhóm view không mặc nhiên tương đương về điều kiện lọc và cách tổng hợp.

## 4. Luồng xử lý

```mermaid
flowchart TD
    DB["PostgreSQL: bảng gốc và view"] --> PY["Python: khảo sát và làm sạch"]
    PY --> PQT["Parquet: hóa đơn và dòng sản phẩm"]
    PQT --> EDA["EDA: tổng hợp và biểu đồ"]
    DB --> M["Power Query: chuẩn bị bảng"]
    M --> MODEL["Mô hình dữ liệu và DAX"]
    MODEL --> REPORT["Báo cáo Power BI"]
    EDA --> CHECK["Đối soát trong cùng phạm vi lọc"]
    REPORT --> CHECK
```

Luồng Python và luồng Power BI có bước biến đổi riêng. Việc cập nhật Power Query không tự sửa các tệp Parquet; chạy lại notebook cũng không tự cập nhật quy tắc trong Power Query. Khi đổi khóa, điều kiện chọn chứng từ hoặc cách phân nhóm, cần rà soát cả hai luồng và làm mới đầu ra tương ứng.

## 5. Tệp và thư mục

Các đường dẫn dưới đây mô tả cách tổ chức dùng trong quy trình. Khi đặt notebook trong thư mục con, dùng một cấp ngay dưới thư mục gốc để phù hợp với cách dò `src/db.py` trong notebook hiện có.

| Đường dẫn hoặc tệp | Chức năng |
| --- | --- |
| `src/db.py` | Mô-đun kết nối dùng chung, cung cấp hàm `get_engine()` |
| `01_profiling_cleaning.ipynb` | Khảo sát, kiểm tra và làm sạch dữ liệu |
| `02_eda.ipynb` | Phân tích khám phá từ dữ liệu sạch |
| `data/invoices_clean.parquet` | Đầu ra ở cấp hóa đơn |
| `data/sales_clean.parquet` | Đầu ra ở cấp dòng sản phẩm |
| `reports/cleaning_decisions.csv` | Ghi nhận quyết định và quy tắc xử lý |
| `reports/figures/` | Hình minh họa được tạo từ notebook phân tích |
| `sales_dashboard.pbix` | Tệp báo cáo Power BI; vị trí tùy cách tổ chức bản bàn giao |

Dữ liệu kết nối, tệp PBIX và mô-đun kết nối cần được cung cấp cùng bản bàn giao để chạy đầy đủ. README không thay thế các tệp này hoặc quyền truy cập PostgreSQL.

## 6. Thiết lập và chạy dự án

### Chuẩn bị môi trường Python

Cần Python, quyền truy cập PostgreSQL và các thư viện sử dụng trong notebook. Tạo môi trường ảo từ thư mục gốc dự án:

```bash
python -m venv .venv
```

Kích hoạt trên Windows PowerShell:

```powershell
.\.venv\Scripts\Activate.ps1
```

Hoặc trên macOS/Linux:

```bash
source .venv/bin/activate
```

Nếu bản mã nguồn có `requirements.txt`, ưu tiên cài theo tệp đó. Khi chưa có, các thư viện trực tiếp xuất hiện trong notebook có thể được cài bằng:

```bash
python -m pip install pandas sqlalchemy pyarrow matplotlib seaborn scipy jupyterlab ipykernel
```

Cài thêm driver PostgreSQL và thư viện cấu hình mà `src/db.py` thực sự sử dụng. Danh sách trên chưa phải môi trường đã khóa phiên bản; cần lưu phiên bản thư viện sau khi chạy và kiểm tra thành công.

### Cấu hình kết nối

1. Đặt `src/db.py` tại thư mục gốc dự án và kiểm tra hàm `get_engine()`.
2. Cấu hình biến môi trường theo đúng tên được đọc trong mô-đun này. Nếu mô-đun hỗ trợ `.env`, tạo tệp cục bộ theo cấu hình đó.
3. Dùng tài khoản có quyền đọc các bảng và view cần thiết.
4. Chạy ô kết nối đầu tiên của notebook làm sạch để kiểm tra truy cập.

Không ghi mật khẩu, địa chỉ kết nối thực tế hoặc thông tin xác thực vào README, notebook hay tệp đưa lên kho mã nguồn công khai.

### Chạy luồng Python

Khởi động Jupyter từ thư mục gốc:

```bash
python -m jupyterlab
```

1. Mở `01_profiling_cleaning.ipynb`, chọn kernel của môi trường đã cài thư viện và chạy lần lượt từ đầu đến cuối.
2. Kiểm tra các bước xác thực khóa, phép nối, số dòng và tổng tiền trước khi sử dụng đầu ra.
3. Xác nhận có `data/invoices_clean.parquet` và `data/sales_clean.parquet`.
4. Mở `02_eda.ipynb` và chạy từ đầu để đọc dữ liệu sạch, tổng hợp và tạo biểu đồ.

Không chạy riêng ô phân tích khi các biến đầu vào chưa được tạo. Sau khi thay đổi quy tắc làm sạch, cần tạo lại Parquet rồi chạy lại các phần phân tích phụ thuộc.

### Mở và làm mới Power BI

1. Mở `sales_dashboard.pbix` bằng Power BI Desktop.
2. Trong **Data source settings**, cập nhật kết nối và thông tin xác thực cho môi trường đang sử dụng.
3. Kiểm tra các query nguồn và bảng trung gian trong Power Query; chỉ bật tải cho những bảng cần đưa vào mô hình.
4. Thực hiện **Close & Apply**, kiểm tra khóa và quan hệ, sau đó làm mới báo cáo.
5. Đối soát các measure với Python hoặc SQL trong cùng khoảng thời gian và phạm vi lọc.

README này không xác nhận việc chạy lại thành công trên một môi trường mới. Trạng thái kiểm tra phải gắn với phiên bản mã, nguồn dữ liệu và tệp PBIX thực tế.

## 7. Quy tắc xử lý dữ liệu

- Chọn hóa đơn hợp lệ theo `is_revenue_valid = true` và kiểm tra cùng trạng thái chứng từ.
- Giữ dấu của `actual_amount`; không tự ghi đè bằng `total_amount - discount_amount` khi chưa xác nhận được ý nghĩa trên toàn bộ chứng từ.
- Chỉ giữ dòng sản phẩm thuộc tập hóa đơn hợp lệ để tạo dữ liệu chi tiết.
- Nối trái khi bổ sung danh mục để bảo toàn giao dịch chưa khớp; gắn cờ chất lượng cho các trường hợp cần theo dõi.
- Kiểm tra và xử lý mã khách hàng trùng trước khi nối. Giữ thuộc tính thống nhất, để thiếu thuộc tính xung đột và lưu cờ nhận diện.
- Phân biệt khách không có mã với khách có mã nhưng thiếu hồ sơ danh mục.
- Không tự chuẩn hóa toàn bộ SKU bằng cách đổi hoa/thường hoặc xóa ký tự. Chỉ ánh xạ trường hợp đã kiểm tra, giữ mã nguồn để truy vết và đồng bộ khóa giữa fact và dimension.
- Giữ `quantity` gốc, đồng thời tách lượng bán và lượng trả theo dấu số lượng.
- Sử dụng cột ngày thực cho xử lý thời gian; khóa số dạng `YYYYMMDD` chỉ là mã ngày, không thay trực tiếp cho kiểu Date.

## 8. Quy ước chỉ tiêu

| Chỉ tiêu | Quy ước sử dụng |
| --- | --- |
| Doanh thu thuần | Tổng `actual_amount` có dấu của hóa đơn hợp lệ, tính ở cấp hóa đơn |
| Hóa đơn bán | Hóa đơn hợp lệ thuộc loại `550`, `551`, `552`, đếm theo mã hóa đơn phân biệt |
| Chứng từ loại `553` | Theo dõi riêng; không tính vào số lượt mua theo quy ước trên |
| Giá trị chi tiết sản phẩm | Tổng trường thành tiền dòng theo quy tắc của nguồn; theo dõi riêng với doanh thu cấp hóa đơn |
| Lượng bán | Tổng phần dương của `quantity` trên tập dòng sản phẩm hợp lệ |
| Lượng trả | Tổng trị tuyệt đối của phần âm của `quantity` trên cùng tập dòng |
| Lượng ròng | Lượng bán trừ lượng trả |
| Tỷ lệ trả theo số lượng | Lượng trả chia lượng bán trong cùng ngữ cảnh lọc |
| Khách mua hàng | Khách có mã và có ít nhất một hóa đơn bán đủ điều kiện trong phạm vi xét |
| Khách mua lại | Khách có từ hai hóa đơn bán phân biệt trong phạm vi xét |
| Tỷ lệ khách mua lại | Số khách mua lại chia số khách mua hàng có mã trong cùng phạm vi |
| Số lần mua bình quân | Số hóa đơn bán của nhóm khách có mã chia số khách mua hàng có mã |
| Cohort Month | Tháng mua sớm nhất quan sát được của khách trong dữ liệu đủ điều kiện |
| Cohort Retention Rate | Số khách thuộc cohort có mua ở tháng đang xét chia quy mô cohort; tháng chưa đủ thời gian quan sát cần xử lý theo quy ước báo cáo |
| RFM | Phân nhóm theo thời gian từ lần mua gần nhất, tần suất mua và giá trị chi tiêu; cần ghi rõ ngày tham chiếu, phạm vi chứng từ và quy tắc chấm điểm |

**AOV và UPT:** khi sử dụng các tên này, phải ghi rõ tử số, mẫu số và cách xử lý trả hàng. Nếu AOV được tính bằng doanh thu thuần chia số hóa đơn bán, đây là quy ước của báo cáo và có thể khác chỉ tiêu chỉ xét giá trị các đơn bán. UPT cần xác định lượng bán nào được đưa vào tử số và phạm vi hóa đơn ở mẫu số. Không dùng tên chỉ tiêu để thay thế việc kiểm tra công thức thực tế.

Các mã chứng từ là quy ước riêng của bộ dữ liệu, không phải mã nghiệp vụ chung cho mọi hệ thống bán lẻ. Không xác định lượt mua chỉ bằng dấu tiền hoặc dấu số lượng.

Tỷ lệ trả phản ánh lượng trả và lượng bán ghi nhận cùng kỳ. Dữ liệu chưa ghép giao dịch trả với lần mua gốc, nên chỉ tiêu này không được diễn giải thành xác suất sản phẩm bán trong kỳ sẽ bị trả.

## 9. Mô hình và báo cáo Power BI

| Bảng mô hình | Vai trò |
| --- | --- |
| `fact_invoice` | Phân tích ở cấp hóa đơn |
| `fact_sales_line` | Phân tích ở cấp dòng sản phẩm |
| `dim_date` | Bộ lọc và thuộc tính thời gian |
| `dim_store` | Thuộc tính điểm bán, vùng và kênh |
| `dim_product` | Thuộc tính SKU, ngành hàng, kích cỡ và thương hiệu |
| `dim_customer` | Hồ sơ khách hàng, thuộc tính mua hàng và phân khúc |

Khóa phía danh mục phải duy nhất. Quan hệ và chiều lọc cần được kiểm tra để tránh đường truyền bộ lọc không rõ ràng. Không cộng lại tiền hóa đơn sau khi mở rộng thành nhiều dòng sản phẩm.

Báo cáo gồm các trang **Tổng quan**, **Điểm bán**, **Sản phẩm** và **Khách hàng**, kết hợp slicer, điều hướng, tham số trường và bookmark theo nhu cầu hiển thị. Khi thay đổi bookmark hoặc công thức, cần kiểm tra ảnh hưởng đến các visual và bộ lọc liên quan.



