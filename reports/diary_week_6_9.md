# Nhật ký thực tập tuần 6–9

## Công việc đã hoàn thành

- Kết nối Power BI với PostgreSQL và chọn các bảng, view
  phù hợp làm nguồn dữ liệu.
- Tạo các query nguồn, đổi tên, tắt load query trung gian
  và sử dụng Reference để xây dựng các bảng mô hình.
- Làm sạch và chuẩn hóa dữ liệu bằng Power Query;
  xử lý khóa khách hàng, thuộc tính thiếu và thông tin xung đột.
- Tạo hai bảng fact là `fact_invoice`, `fact_sales_line`
  và bốn bảng dimension là `dim_date`, `dim_store`,
  `dim_product`, `dim_customer`.
- Bổ sung chỉ số mua hàng và kết quả phân khúc RFM vào `dim_customer`.
- Nạp sáu bảng, lưu file PBIX và thiết lập bảy quan hệ;
  khai báo bảng ngày và sắp xếp các nhãn thời gian.
- Hoàn thành 37 kiểm tra mô hình phía SQL
  và 15 kiểm tra trong Power BI, các kết quả đều đạt.
- Xây dựng các measure doanh thu, hóa đơn bán, AOV, UPT,
  lượng bán, lượng trả, tỷ lệ trả và chỉ số khách hàng.
- Thống nhất chỉ số khách mua lại là 15.777/67.044 khách,
  tương ứng 23,53%, khớp với kết quả EDA đã cập nhật.
- Thiết kế và triển khai bốn trang: Tổng quan, Điểm bán,
  Sản phẩm và Khách hàng trên canvas 1920 × 1080.
- Bổ sung slicer, nút điều hướng, định dạng KPI,
  nhãn thời gian rút gọn và nhận xét động cho biểu đồ.
- Xây dựng field parameter để chuyển chiều phân tích sản phẩm;
  bổ sung tên nhóm thương hiệu và phân khúc RFM bằng tiếng Việt.
- Dựng biểu đồ hạng thành viên, phân bố tần suất mua
  và ma trận cohort để phân tích hành vi khách hàng.

## Vướng mắc và cách xử lý

- Máy 8 GB RAM bị quá tải khi chạy query kiểm tra:
  xóa query kiểm tra sau khi đối soát, máy hoạt động ổn định trở lại.
- Khóa SKU `VCMOMY` và `Vcmomy` gây trùng ở phía dimension:
  đối chiếu bản ghi và ánh xạ riêng mã này trong Power Query.
- Một số measure tham chiếu cột không tồn tại hoặc tên cột khác thực tế:
  rà soát trường trong mô hình và điều chỉnh công thức theo tên hiện có.
- Biểu đồ tần suất lặp lại cùng số khách ở mọi nhóm:
  điều chỉnh cách chia nhóm và measure để hiển thị đúng các mức 1, 2, 3, 4, 5+.
- Ma trận cohort gặp lỗi khi mới thêm hàng và cột:
  bổ sung measure vào Values, kiểm tra trường tháng cohort
  và cách sử dụng bảng khoảng cách tháng.
- Nhãn cohort bị xếp theo chữ và giá trị hiển thị dạng thập phân:
  sắp xếp nhãn theo số tháng và định dạng tỷ lệ phần trăm.
- Doanh thu khách có mã không bằng tổng doanh thu:
  phân biệt 71,62 tỷ đồng của khách có mã với 132,47 tỷ đồng toàn bộ hóa đơn.
- Thay đổi SKU trong Power Query chưa được xác nhận đồng bộ sang Parquet:
  ghi rõ luồng áp dụng, không coi file EDA tự động được cập nhật.
- Dashboard còn cần rà soát công thức, bộ lọc và tương tác;
  tiếp tục kiểm tra drill-through, tooltip, bookmark,
  hiệu năng, RLS và hoàn thiện hướng dẫn, video demo theo yêu cầu.
