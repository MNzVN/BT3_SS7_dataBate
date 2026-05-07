/*
1. Bảo vệ quan điểm: Tại sao NOT EXISTS lại thắng trong bài toán 5 triệu users?

Cơ chế 'Short-circuit' (Dừng sớm) của EXISTS:
- Khác với IN (phải quét toàn bộ danh sách kết quả của Subquery rồi mới so sánh), 
  EXISTS hoạt động theo cơ chế boolean. 
- Ngay khi Database engine tìm thấy "ít nhất một dòng" thỏa mãn điều kiện trong 
  Subquery, nó sẽ dừng việc quét bảng tại đó ngay lập tức và trả về TRUE.
- Trong trường hợp NOT EXISTS, nó sẽ quét bảng Payments cho mỗi User. Nếu thấy User đó 
  đã thanh toán 1 lần, nó dừng quét và loại luôn User đó ra khỏi danh sách. 

Tại sao bạn B chiến thắng về hiệu năng (Performance)?
- Với 5 triệu users, nếu dùng NOT IN, SQL có thể phải xây dựng một danh sách cực lớn 
  các ID trong bộ nhớ (memory) trước khi so sánh, rất dễ gây tràn bộ nhớ hoặc chậm.
- NOT EXISTS xử lý linh hoạt hơn vì nó không cần giữ toàn bộ tập dữ liệu của bảng 
  Payments trong bộ nhớ.
- Đặc biệt, nếu cột id trong subquery có chứa giá trị NULL, NOT IN sẽ trả về tập rỗng 
  (không có dữ liệu), trong khi NOT EXISTS vẫn hoạt động chuẩn xác theo logic.
*/

-- 2. Thực thi: Viết câu lệnh SQL sử dụng Correlated Subquery

SELECT s.email
FROM Students s
WHERE NOT EXISTS (
    SELECT 1 
    FROM Payments p 
    WHERE p.student_id = s.id 
      AND p.payment_date >= '2024-01-01' 
      AND p.payment_date <= '2024-12-31'
);

/*
Giải thích kỹ thuật:
- SELECT 1: Chúng ta không cần lấy dữ liệu cụ thể từ bảng Payments, chỉ cần biết 
  "có tồn tại dòng nào không". Số 1 giúp tối ưu hơn vì nhẹ.
- p.student_id = s.id: Đây là phần tạo nên "Truy vấn lồng tương quan". 
  Nó liên kết từng dòng của bảng Students bên ngoài với dữ liệu thanh toán bên trong.
- Logic: "Lấy Email của học viên nếu KHÔNG TÌM THẤY bất kỳ bản ghi thanh toán nào 
  của họ trong suốt năm 2024".
*/