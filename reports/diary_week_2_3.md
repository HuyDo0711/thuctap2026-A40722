# Nhật ký thực tập tuần 2–3

## Công việc đã hoàn thành

- Khảo sát cấu trúc dữ liệu PostgreSQL và xác định 7 bảng gốc
  trong schema `masked_data`: invoice, invoice_detail, branch,
  customer, customer_points, item và sku.
- Kiểm tra tên cột, kiểu dữ liệu và các khóa dùng để nối bảng.
- Xác định quan hệ giữa hóa đơn, chi tiết hóa đơn, điểm bán,
  khách hàng, SKU và danh mục sản phẩm.
- Thực hiện truy vấn thống kê số dòng, số khóa phân biệt,
  khóa thiếu và khóa trùng trong dữ liệu nguồn.
- Kiểm tra hóa đơn hợp lệ, dấu doanh thu và dấu số lượng
  để tìm hiểu cách ghi nhận giao dịch bán và trả hàng.
- Đối chiếu số liệu hóa đơn với chi tiết sản phẩm;
  ghi nhận các trường hợp không khớp danh mục.
- Kiểm tra định nghĩa các view doanh thu ngày, khách hàng
  và chi tiết bán hàng trên server.
- Rà soát các view `dim_`, `fact_` và `v_pbi_` để đánh giá
  khả năng sử dụng trong bước phân tích và xây dựng mô hình.
- Ghi nhận các vấn đề cần xử lý ở giai đoạn làm sạch:
  kiểu dữ liệu text, khóa trùng, giá trị thiếu và nhãn không thống nhất.

## Vướng mắc và cách xử lý

- Schema thực tế khác tài liệu: sử dụng `masked_data` cho bảng gốc
  và `public` cho các view đã kiểm tra.
- Nhiều trường ngày, số lượng và tiền lưu dạng text:
  kiểm tra dữ liệu trước khi ép kiểu và tính toán.
- Tên view tương tự nhưng cách xử lý khác nhau:
  đọc định nghĩa SQL, không chọn nguồn chỉ dựa trên tên view.
- View khách hàng còn nguy cơ nhân dòng khi nối danh mục trùng mã:
  kiểm tra tính duy nhất của khóa và đối soát số dòng sau JOIN.
- Nhãn tháng trong một view ngày hiển thị đồng loạt “Tháng 00”:
  ghi nhận lỗi và xây dựng lại nhãn tháng ở bước chuẩn bị mô hình.
- Chưa xác nhận đầy đủ ý nghĩa từng `invoice_type`:
  đối chiếu loại chứng từ với dấu doanh thu và số lượng,
  không tự phân loại toàn bộ doanh thu âm là trả hàng.
- Các bài SQL nâng cao và mini-quiz cần đối chiếu với file bài làm
  để xác nhận mức hoàn thành; chưa ghi nhận đã hoàn thành toàn bộ.
