# 01. Problem Statement - Phân tích Rủi ro Tính dụng (Home Credit Default Risk)

## 1. Bối cảnh (Context)

Trong hoạt động cho vay tiêu dùng và tín dụng bán lẻ, tổ chức tài chính thường tiếp xúc với nhóm khách hàng có lịch sử tín dụng mỏng hoặc chưa từng tiếp cận hệ thống ngân hàng truyền thống. Việc đánh giá năng lực trả nợ chỉ dựa trên hồ sơ khai báo ban đầu dễ dẫn đến bỏ sót khách hàng tiềm năng hoặc phê duyệt nhầm các hồ sơ có nguy cơ chậm trả/vỡ nợ cao.

Dự án sử dụng bộ dữ liệu **Home Credit Default Risk**, bao gồm thông tin hồ sơ vay hiện tại (`application_train.csv`), lịch sử tín dụng của khách hàng tại các tổ chức tài chính khác thông qua Cục Tín dụng (`bureau.csv`), lịch sử các khoản vay trước đây tại Home Credit (`previous_application.csv`), cùng tài liệu giải thích biến (`HomeCredit_columns_description.csv`).

## 2. Vấn đề kinh doanh (Business Problem)

Doanh nghiệp cần nhận diện sớm các hồ sơ vay có rủi ro gặp khó khăn trong thanh toán (`TARGET = 1`) nhằm tối ưu chính sách thẩm định, hạn mức và quy trình quản trị rủi ro tín dụng, đồng thời không siết chặt quá mức làm giảm tỷ lệ giải ngân cho nhóm khách hàng đủ khả năng chi trả (`TARGET = 0`).

Bài toán đặt ra là tổng hợp và phân tích dữ liệu đa bảng theo cấp khách hàng/hồ sơ vay để chỉ ra các yếu tố nhân khẩu học, tài chính, hành vi vay trước đó và lịch sử tín dụng bên ngoài có liên quan mạnh nhất đến rủi ro vỡ nợ.

## 3. Người dùng kết quả (Target Stakeholders)

- **Khối Quản trị Rủi ro Tín dụng (Risk Management):** Theo dõi tỷ lệ rủi ro, phân nhóm hồ sơ theo mức độ rủi ro và rà soát tiêu chí thẩm định.
- **Bộ phận Thẩm định & Phê duyệt Tín dụng (Underwriting / Credit Operations):** Có thêm cơ sở tham chiếu về các dấu hiệu cảnh báo sớm trên hồ sơ và lịch sử vay.
- **Ban Điều hành & Chiến lược Sản phẩm (Leadership / Product & Analytics):** Nắm bắt bức tranh tổng thể danh mục vay, cân bằng giữa tăng trưởng tín dụng và kiểm soát nợ xấu.

## 4. Câu hỏi cần trả lời (Key Analytical Questions)

1. **Tỷ lệ rủi ro tổng thể:** Tỷ lệ hồ sơ có `TARGET = 1` trong `application_train.csv` là bao nhiêu và mức độ mất cân bằng giữa hai nhóm `TARGET = 0` và `TARGET = 1` như thế nào?
2. **Đặc điểm hồ sơ & tài chính:** Rủi ro vỡ nợ biến động ra sao theo nhóm thu nhập (`AMT_INCOME_TOTAL`), giá trị khoản vay (`AMT_CREDIT`), niên độ vay (`AMT_ANNUITY`), độ tuổi/thời gian làm việc và loại hình hợp đồng/sở hữu tài sản?
3. **Tác động từ lịch sử vay trước tại Home Credit (`previous_application.csv`):** Khách hàng có nhiều hồ sơ vay trước đó, tỷ lệ hồ sơ bị từ chối cao hoặc từng chậm thanh toán ở các kỳ vay cũ có tỷ lệ `TARGET = 1` cao hơn không?
4. **Tác động từ lịch sử tín dụng bên ngoài (`bureau.csv`):** Số lượng khoản vay tại tổ chức khác, số khoản đang mở (`Active`) hoặc có dư nợ quá hạn có tương quan thế nào với khả năng vỡ nợ ở khoản vay hiện tại?
5. **Phân khúc ưu tiên giám sát:** Những nhóm khách hàng nào kết hợp nhiều yếu tố rủi ro nhất để đưa vào các view phân tích SQL và trang báo cáo Power BI?

## 5. KPI kèm cách tính (Key Performance Indicators)

5.1. Default Rate (Tỷ lệ rủi ro / vỡ nợ hồ sơ)
Công thức:

Default Rate = (Số hồ sơ có TARGET = 1 / Tổng số hồ sơ) \* 100%
5.2. Average Credit Amount (Giá trị khoản vay trung bình)
Công thức:

Average Credit Amount = (Tổng AMT_CREDIT / Tổng số hồ sơ)
5.3. Credit-to-Income Ratio (Tỷ lệ khoản vay / Thu nhập)
Công thức:

Credit-to-Income Ratio = (AMT_CREDIT / AMT_INCOME_TOTAL)

Dùng để đánh giá quy mô khoản vay so với thu nhập khai báo của người vay.
5.4. Annuity-to-Income Ratio (Tỷ lệ nghĩa vụ trả định kỳ / Thu nhập)
Công thức:

Annuity-to-Income Ratio = (AMT_ANNUITY / AMT_INCOME_TOTAL)

Đo lường áp lực trả góp định kỳ so với thu nhập.

Lưu ý: Nếu AMT_ANNUITY là khoản trả hằng tháng và AMT_INCOME_TOTAL là thu nhập năm, công thức tính tỷ lệ phần trăm là:

Annuity-to-Income Ratio = ((AMT_ANNUITY _ 12) / AMT_INCOME_TOTAL) _ 100%
5.5. Historical Rejection Rate (Tỷ lệ hồ sơ vay trước đây bị từ chối)
Nguồn dữ liệu: previous_application.csv

Công thức:

Historical Rejection Rate = (Số hồ sơ trước đây có trạng thái Refused / Tổng số hồ sơ vay trước đây) \* 100%

## 6. Phạm vi và giới hạn (Scope & Limitations)

- **Phạm vi:**
  - Thực hiện làm sạch dữ liệu, xử lý giá trị thiếu/ngoại lệ và tổng hợp đặc trưng từ 3 bảng dữ liệu chính (`application_train.csv`, `bureau.csv`, `previous_application.csv`) kết hợp đối chiếu nghĩa cột qua `HomeCredit_columns_description.csv`.
  - Lưu trữ/truy vấn dữ liệu phân tích bằng SQL, khám phá & mô hình hóa/đánh giá trong Notebooks, và xây dựng báo cáo trực quan trên Power BI.
- **Giới hạn:**
  - Không sử dụng `application_test.csv` cho phân tích nhãn `TARGET` vì bảng này không chứa biến mục tiêu `TARGET`, và chưa mở rộng toàn bộ các bảng phụ chi tiết theo tháng (`bureau_balance.csv`, `POS_CASH_balance.csv`, `credit_card_balance.csv`, `installments_payments.csv`) ở giai đoạn nền tảng này.
  - Dữ liệu mang tính lịch sử từ cuộc thi Home Credit nên kết quả phản ánh đặc điểm mẫu dữ liệu gốc, chưa tính đến biến động kinh tế vĩ mô hoặc quy định tín dụng mới ngoài bộ dữ liệu.
  - Một số trường thông tin có tỷ lệ thiếu dữ liệu cao hoặc giá trị bất thường/mã hóa đặc thù cần được kiểm soát chặt khi tổng hợp để tránh sai lệch kết luận.
