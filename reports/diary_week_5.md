# Nhật ký thực tập tuần 5

## Công việc đã hoàn thành

- Thực hiện phân tích khám phá dữ liệu trong notebook `02_eda.ipynb`
  bằng Python, sử dụng kết quả làm sạch của tuần 4.
- Nạp `invoices_clean.parquet` gồm 251.707 hóa đơn hợp lệ
  và `sales_clean.parquet` gồm 729.639 dòng sản phẩm.
- Phân tích dữ liệu trong phạm vi từ 01/01 đến 30/12/2025.
- Phân tích doanh thu theo tháng, thứ và giờ;
  so sánh đóng góp theo miền và mức tập trung doanh thu theo điểm bán.
- Phân tích giá trị chi tiết sản phẩm theo ngành hàng,
  lượng bán theo ngành hàng và giới tính sản phẩm.
- Phân tích đóng góp doanh thu của nhóm khách có mã,
  tần suất mua và tỷ lệ khách mua từ hai lần.
- Phân tích tỷ lệ lượng trả/bán theo ngành hàng và kích cỡ.
- Đối soát doanh thu thuần hóa đơn 132.470.568.621 đồng
  và tổng giá trị chi tiết sản phẩm 133.926.309.211 đồng.
- Ghi nhận 765.481 đơn vị bán, 18.100 đơn vị trả;
  tỷ lệ lượng trả/bán khoảng 2,36%.
- Thống nhất định nghĩa lượt mua là hóa đơn hợp lệ
  thuộc các loại 550, 551 và 552.
- Cập nhật kết quả: 67.044 khách có mua hàng,
  15.777 khách mua từ hai lần, tương ứng 23,53%;
  số lần mua bình quân là 1,44 lần/khách.
- Xuất đủ 11 hình gồm 10 biểu đồ phân tích và một sơ đồ quan hệ dữ liệu.
- Chạy lại notebook thành công; cập nhật định nghĩa KPI,
  nhận xét, số liệu cũ và báo cáo theo kết quả đã thống nhất.
- Ghi rõ luồng dữ liệu: Parquet phục vụ EDA;
  Power BI sử dụng nguồn PostgreSQL và xử lý bằng Power Query.

## Vướng mắc và cách xử lý

- Tổng giá trị chi tiết sản phẩm khác doanh thu thuần hóa đơn:
  trình bày thành hai chỉ tiêu riêng, không diễn giải chênh lệch là giá vốn.
- Phần phân tích khách hàng chỉ bao gồm khách có mã:
  ghi rõ phạm vi, không suy rộng kết quả cho khách vãng lai.
- Dữ liệu tháng 12 kết thúc ngày 30/12:
  ghi nhận thiếu ngày 31 khi nhận xét và so sánh theo tháng.
- Dữ liệu giá vốn chưa sử dụng được:
  không tính lợi nhuận hoặc tỷ suất lợi nhuận.
- Chưa ghép giao dịch trả với lần mua gốc:
  diễn giải tỷ lệ trả là lượng trả chia lượng bán ghi nhận trong cùng kỳ.
- Thay đổi trong Power Query không tự cập nhật file Parquet:
  ghi nhận phạm vi áp dụng và đồng bộ quy ước khi đối chiếu hai luồng.
