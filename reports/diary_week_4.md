# Nhật ký thực tập tuần 4

## Công việc đã hoàn thành

- Kết nối PostgreSQL bằng Python qua src/db.py và biến môi trường.
- Xác định 7 bảng gốc nằm trong schema masked_data,
  các view nằm trong public.
- Kiểm tra đủ 9 mục checklist chất lượng dữ liệu.
- Tổng hợp profiling cho 24 cột chính thuộc 7 bảng.
- Ghi nhận và xử lý trùng khách hàng, thiếu danh mục,
  ký tự đặc biệt trong mã và các giá trị bất thường.
- Tạo invoices_clean.parquet gồm 251.707 hóa đơn hợp lệ.
- Tạo sales_clean.parquet gồm 729.639 dòng sản phẩm.
- Kiểm tra số dòng và doanh thu được bảo toàn khi nối và lưu file.
- Lưu 23 quyết định, biến đổi vào reports/cleaning_decisions.csv.
- Chạy lại notebook từ đầu đến cuối thành công trước khi bổ sung
  ô hoàn thiện bảng quyết định; ô bổ sung cũng đã chạy thành công.
- Lập 5 câu hỏi phân tích thuộc các chủ đề thời gian, điểm bán,
  sản phẩm, khuyến mãi và trả hàng.

## Vướng mắc và cách xử lý

- Schema thực tế khác tài liệu: sử dụng masked_data cho bảng gốc.
- Một số truy vấn kiểm tra quan hệ chạy lâu: tách kiểm tra từng
  quan hệ, dùng NOT EXISTS và giới hạn thời gian chạy.
- Mã SKU chứa U+00A0: giữ mã gốc vì chuẩn hóa tạo các nhóm
  trùng mã nhưng khác thuộc tính.
- Danh mục khách có mã trùng: tạo một dòng mỗi mã, để thiếu
  thuộc tính xung đột và thêm cờ theo dõi.
- Thiếu ngày đóng cửa: chưa xác định được giao dịch sau đóng cửa.
- Chưa xác nhận đầy đủ ý nghĩa nghiệp vụ của từng invoice_type.
- Công thức actual_amount = total_amount - discount_amount
  không phù hợp để áp dụng chung; dùng actual_amount theo tài liệu.


