# 01. Problem Statement - Phân tích Rủi ro Tín dụng (Home Credit Default Risk)

## 1. Bối cảnh (Context)

Trong hoạt động cho vay tiêu dùng và tín dụng bán lẻ, các tổ chức tài chính thường tiếp xúc với nhóm khách hàng có lịch sử tín dụng mỏng hoặc chưa từng tiếp cận hệ thống ngân hàng truyền thống.

Việc đánh giá năng lực trả nợ chỉ dựa trên thông tin khai báo ban đầu có thể dẫn đến bỏ sót khách hàng tiềm năng hoặc phê duyệt những hồ sơ có nguy cơ gặp khó khăn trong thanh toán.

Dự án sử dụng bộ dữ liệu **Home Credit Default Risk**, bao gồm:

| Nguồn dữ liệu                        | Nội dung                                                          |   Số dòng |
| :----------------------------------- | :---------------------------------------------------------------- | --------: |
| `application_train.csv`              | Thông tin khách hàng, hồ sơ vay hiện tại và biến mục tiêu TARGET. |   307,511 |
| `bureau.csv`                         | Lịch sử tín dụng của khách hàng tại các tổ chức tài chính khác.   | 1,716,428 |
| `previous_application.csv`           | Lịch sử các hồ sơ vay trước đây tại Home Credit.                  | 1,670,214 |
| `HomeCredit_columns_description.csv` | Tài liệu mô tả ý nghĩa các trường dữ liệu.                        |         - |

Dự án sử dụng SQL Server để lưu trữ, làm sạch, tổng hợp và phân tích dữ liệu; Python Notebooks để khám phá và kiểm chứng dữ liệu; Power BI để xây dựng báo cáo trực quan phục vụ phân tích rủi ro tín dụng.

### 1.1. Định nghĩa biến mục tiêu (TARGET)

Theo tài liệu `HomeCredit_columns_description.csv`:

- `TARGET = 1`: Khách hàng gặp khó khăn trong thanh toán, được xác định khi khách hàng thanh toán chậm quá X ngày tại ít nhất một trong Y kỳ thanh toán đầu tiên của khoản vay.
- `TARGET = 0`: Các trường hợp còn lại không thuộc định nghĩa trên.
- Giá trị cụ thể của X và Y không được công bố trong tài liệu mô tả biến.

Trong phạm vi dự án, thuật ngữ Default và Default Rate được sử dụng theo định nghĩa của bộ dữ liệu Home Credit.

`TARGET = 1` không đồng nghĩa với vỡ nợ theo nghĩa pháp lý hoặc khoản vay được phân loại là nợ xấu theo quy định của cơ quan quản lý.

`TARGET = 0` cũng không đồng nghĩa với việc khách hàng đã thanh toán đầy đủ toàn bộ khoản vay hoặc chắc chắn không có rủi ro tín dụng.

---

## 2. Vấn đề kinh doanh (Business Problem)

Doanh nghiệp cần nhận diện các đặc điểm của hồ sơ vay có liên quan đến nguy cơ gặp khó khăn trong thanh toán nhằm hỗ trợ:

- Rà soát chính sách thẩm định tín dụng.
- Xác định các nhóm khách hàng cần được giám sát chặt chẽ hơn.
- Đánh giá mối liên hệ giữa đặc điểm tài chính và rủi ro thanh toán.
- Khai thác thông tin lịch sử hồ sơ vay tại Home Credit.
- Khai thác thông tin lịch sử tín dụng tại các tổ chức tài chính khác.
- Cân bằng giữa mục tiêu mở rộng hoạt động tín dụng và kiểm soát rủi ro.

Bài toán đặt ra là tổng hợp và phân tích dữ liệu đa bảng theo cấp độ khách hàng/hồ sơ vay để xác định các đặc điểm nhân khẩu học, tài chính, lịch sử hồ sơ vay và lịch sử tín dụng bên ngoài có liên quan đến tỷ lệ TARGET = 1.

Dự án tập trung vào phân tích mô tả và phân tích mối liên hệ giữa các nhóm dữ liệu, không xây dựng mô hình dự đoán xác suất vỡ nợ hoặc hệ thống tự động phê duyệt tín dụng.

### 2.1. Mục tiêu phân tích

1. Xác định tỷ lệ TARGET = 1 của toàn bộ tập dữ liệu.
2. Phân tích sự khác biệt về tỷ lệ rủi ro giữa các nhóm khách hàng.
3. Đánh giá mối liên hệ giữa thu nhập, số tiền tín dụng, khoản trả nợ định kỳ và rủi ro thanh toán.
4. Phân tích mối liên hệ giữa lịch sử hồ sơ vay tại Home Credit và rủi ro thanh toán của hồ sơ hiện tại.
5. Phân tích mối liên hệ giữa lịch sử tín dụng bên ngoài và rủi ro thanh toán.
6. Xác định các phân khúc khách hàng có tỷ lệ TARGET = 1 cao hơn mức chung.
7. Xây dựng Data Mart và Dashboard Power BI phục vụ theo dõi các chỉ tiêu rủi ro tín dụng.
8. Đề xuất các hướng phân tích và giám sát dựa trên kết quả thực tế.

---

## 3. Người dùng kết quả (Target Stakeholders)

### 3.1. Khối Quản trị Rủi ro Tín dụng (Risk Management)

- Theo dõi tỷ lệ rủi ro của danh mục hồ sơ vay.
- So sánh tỷ lệ TARGET = 1 giữa các phân khúc khách hàng.
- Xác định các nhóm có mức độ rủi ro cao hơn mức trung bình.
- Rà soát các yếu tố liên quan đến khó khăn trong thanh toán.
- Hỗ trợ xây dựng các tiêu chí giám sát rủi ro.

### 3.2. Bộ phận Thẩm định và Phê duyệt Tín dụng (Underwriting / Credit Operations)

- Có thêm cơ sở tham chiếu về các dấu hiệu cảnh báo trên hồ sơ vay.
- Đánh giá đặc điểm tài chính và lịch sử hồ sơ vay trước đây.
- Tham khảo thông tin lịch sử tín dụng tại các tổ chức khác.
- Xác định các trường hợp cần được thẩm định hoặc kiểm tra bổ sung.

### 3.3. Ban Điều hành và Chiến lược Sản phẩm (Leadership / Product & Analytics)

- Nắm bắt bức tranh tổng thể về danh mục hồ sơ vay.
- Theo dõi sự khác biệt về rủi ro giữa các nhóm khách hàng và loại hợp đồng.
- Hỗ trợ cân bằng giữa mục tiêu tăng trưởng tín dụng và kiểm soát rủi ro.
- Tham khảo kết quả phân tích để rà soát chính sách và định hướng sản phẩm.

Các kết quả phân tích chỉ đóng vai trò hỗ trợ ra quyết định, không được sử dụng như tiêu chí tự động phê duyệt hoặc từ chối hồ sơ vay.

---

## 4. Câu hỏi cần trả lời (Key Analytical Questions)

### 4.1. Tỷ lệ rủi ro tổng thể (Overall Credit Risk)

- Tỷ lệ hồ sơ có TARGET = 1 trong application_train là bao nhiêu?
- Số lượng hồ sơ thuộc TARGET = 0 và TARGET = 1 là bao nhiêu?
- Mức độ mất cân bằng giữa hai nhóm TARGET như thế nào?
- Tỷ lệ TARGET = 1 của toàn bộ danh mục là bao nhiêu để sử dụng làm mức tham chiếu khi so sánh các phân khúc khách hàng?

**Nguồn dữ liệu:**

- `dbo.application_train`

**KPI chính:**

- Total Applications.
- Default Applications.
- Non-default Applications.
- Default Rate.

### 4.2. Đặc điểm hồ sơ và tài chính (Customer & Financial Characteristics)

- Tỷ lệ TARGET = 1 thay đổi như thế nào theo các nhóm thu nhập?
- Khách hàng có số tiền tín dụng cao có tỷ lệ gặp khó khăn trong thanh toán cao hơn không?
- Khoản trả nợ định kỳ AMT_ANNUITY có mối liên hệ như thế nào với tỷ lệ TARGET = 1?
- Tỷ lệ khoản vay trên thu nhập và tỷ lệ khoản trả nợ định kỳ trên thu nhập có liên quan như thế nào đến rủi ro thanh toán?
- Tỷ lệ TARGET = 1 thay đổi ra sao theo nhóm tuổi và thời gian làm việc?
- Loại thu nhập, loại hợp đồng và tình trạng sở hữu tài sản có liên quan như thế nào đến tỷ lệ TARGET = 1?

**Nguồn dữ liệu:**

- `dbo.application_train`

**Các trường dữ liệu chính:**

- AMT_INCOME_TOTAL.
- AMT_CREDIT.
- AMT_ANNUITY.
- NAME_INCOME_TYPE.
- NAME_CONTRACT_TYPE.
- FLAG_OWN_CAR.
- FLAG_OWN_REALTY.
- age_years.
- years_employed.
- credit_income_ratio.
- annuity_income_ratio.

**KPI chính:**

- Default Rate.
- Relative Risk (Lift).
- Average Credit Amount.
- Median Credit Amount.
- Credit-to-Income Ratio.
- Annuity-to-Income Ratio.

### 4.3. Lịch sử hồ sơ vay tại Home Credit (Previous Application History)

- Khách hàng có nhiều hồ sơ vay trước đây có tỷ lệ TARGET = 1 cao hơn không?
- Khách hàng có nhiều hồ sơ bị từ chối hoặc bị hủy có tỷ lệ TARGET = 1 cao hơn không?
- Tỷ lệ phê duyệt, từ chối và hủy hồ sơ trước đây có liên quan như thế nào đến rủi ro thanh toán của hồ sơ hiện tại?
- Sự khác biệt giữa số tiền tín dụng và số tiền khách hàng đề nghị trong các hồ sơ trước đây có liên quan đến TARGET hay không?
- Khách hàng có và không có bản ghi lịch sử hồ sơ vay trong previous_application có tỷ lệ TARGET = 1 khác nhau như thế nào?

**Nguồn dữ liệu:**

- `dbo.application_train`
- `dbo.previous_application`
- `dbo.prev_agg` — bảng tổng hợp dự kiến.

**KPI chính:**

- Previous Application Count.
- Historical Approval Rate.
- Historical Rejection Rate.
- Historical Cancellation Rate.
- Default Rate.
- Relative Risk (Lift).

**Lưu ý:**

Previous_application chứa thông tin về các hồ sơ vay trước đây và trạng thái xét duyệt, không cung cấp đầy đủ lịch sử thanh toán thực tế của từng kỳ trả nợ.

Vì vậy, dự án không sử dụng bảng này để kết luận khách hàng từng thanh toán chậm ở các kỳ vay trước.

Hồ sơ Approved không đồng nghĩa với khoản vay đã được giải ngân.

### 4.4. Lịch sử tín dụng bên ngoài (External Credit History)

- Khách hàng có nhiều bản ghi tín dụng tại các tổ chức khác có tỷ lệ TARGET = 1 cao hơn không?
- Số lượng khoản tín dụng đang hoạt động (Active) có liên quan như thế nào đến rủi ro thanh toán?
- Khách hàng có ít nhất một bản ghi tín dụng có số tiền quá hạn dương có tỷ lệ TARGET = 1 cao hơn không?
- Dư nợ tín dụng và số lượng bản ghi có trạng thái Bad debt có liên quan như thế nào đến tỷ lệ TARGET = 1?
- Khách hàng có và không có bản ghi lịch sử tín dụng trong bureau có tỷ lệ TARGET = 1 khác nhau như thế nào?

**Nguồn dữ liệu:**

- `dbo.application_train`
- `dbo.bureau`
- `dbo.bureau_agg` — bảng tổng hợp dự kiến.

**KPI chính:**

- Bureau Credit Count.
- Active Credit Count.
- Overdue Credit Count.
- Bureau Overdue Rate.
- External Debt Amount.
- Default Rate.
- Relative Risk (Lift).

**Lưu ý:**

Không có bản ghi trong bureau không đồng nghĩa với khách hàng chưa từng vay tại các tổ chức tín dụng khác.

Khi tổng hợp các chỉ tiêu số tiền, cần kiểm soát sự khác biệt giữa các mã tiền tệ và tình trạng thiếu dữ liệu.

### 4.5. Phân khúc ưu tiên giám sát (Risk Segmentation)

- Những nhóm khách hàng nào có tỷ lệ TARGET = 1 cao hơn mức trung bình của toàn bộ danh mục?
- Các nhóm khách hàng kết hợp nhiều đặc điểm rủi ro có mức độ rủi ro khác biệt như thế nào?
- Nhóm khách hàng nào có Relative Risk cao và đồng thời có quy mô đủ lớn để ưu tiên phân tích?
- Những phân khúc nào đóng góp nhiều nhất vào tổng số hồ sơ có TARGET = 1?
- Những nhóm nào cần được đưa vào các SQL View và Dashboard Power BI để theo dõi?

**Các đặc điểm phân nhóm dự kiến:**

- Nhóm thu nhập.
- Nhóm tuổi.
- Nhóm thời gian làm việc.
- Nhóm tỷ lệ khoản vay trên thu nhập.
- Nhóm tỷ lệ khoản trả nợ định kỳ trên thu nhập.
- Nhóm lịch sử hồ sơ vay trước đây.
- Nhóm tỷ lệ hồ sơ bị từ chối.
- Nhóm số lượng khoản tín dụng đang hoạt động.
- Nhóm có hoặc không có bản ghi tín dụng quá hạn.

**KPI chính:**

- Total Applications.
- Default Applications.
- Default Rate.
- Relative Risk (Lift).
- Segment Share.
- Default Contribution.

Khi đánh giá các phân khúc, cần xem xét đồng thời tỷ lệ rủi ro và số lượng khách hàng để tránh kết luận thiếu tin cậy đối với những nhóm có quy mô quá nhỏ.

---

## 5. KPI và cách tính (Key Performance Indicators)

> **Định nghĩa:** Trong dự án này, Default được hiểu là TARGET = 1 theo định nghĩa khách hàng gặp khó khăn trong thanh toán của Home Credit, không phải vỡ nợ pháp lý.

### 5.1. KPI tổng quan danh mục

| KPI                      | Công thức                                                          | Mức tính                | Ghi chú                                                                   |
| :----------------------- | :----------------------------------------------------------------- | :---------------------- | :------------------------------------------------------------------------ |
| Total Applications       | `COUNT(*)`                                                         | Toàn danh mục hoặc nhóm | Tính trên bảng có một dòng trên mỗi hồ sơ hiện tại.                       |
| Default Applications     | `SUM(TARGET)`                                                      | Toàn danh mục hoặc nhóm | Số hồ sơ có TARGET = 1.                                                   |
| Non-default Applications | `COUNT(*) - SUM(TARGET)`                                           | Toàn danh mục hoặc nhóm | Số hồ sơ có TARGET = 0, giả định TARGET hợp lệ và không NULL.             |
| Default Rate             | `(SUM(TARGET) / COUNT(*)) * 100%`                                  | Toàn danh mục hoặc nhóm | KPI rủi ro chính.                                                         |
| Relative Risk (Lift)     | `Default Rate của nhóm / Default Rate toàn danh mục`               | Nhóm                    | So sánh mức độ rủi ro của nhóm với mức chung.                             |
| Segment Share            | `(Số hồ sơ thuộc nhóm / Tổng số hồ sơ) * 100%`                     | Nhóm                    | Tỷ trọng quy mô của nhóm khách hàng.                                      |
| Default Contribution     | `(Số hồ sơ TARGET = 1 của nhóm / Tổng số hồ sơ TARGET = 1) * 100%` | Nhóm                    | Mức độ đóng góp của nhóm vào tổng số hồ sơ gặp khó khăn trong thanh toán. |

**Kết quả tham chiếu ban đầu:**

| Chỉ tiêu                 | Giá trị |
| :----------------------- | ------: |
| Total Applications       | 307,511 |
| Default Applications     |  24,825 |
| Non-default Applications | 282,686 |
| Default Rate             |   8.07% |
| Non-default Rate         |  91.93% |

Các tỷ lệ phần trăm trên được làm tròn đến hai chữ số thập phân. Khi tính Relative Risk cần sử dụng tỷ lệ gốc chưa làm tròn.

### 5.2. KPI đặc điểm tài chính

| KPI                     | Công thức                                   | Mức tính                | Ghi chú                                                |
| :---------------------- | :------------------------------------------ | :---------------------- | :----------------------------------------------------- |
| Average Credit Amount   | `AVG(AMT_CREDIT)`                           | Toàn danh mục hoặc nhóm | Số tiền tín dụng trung bình trên các hồ sơ có dữ liệu. |
| Median Credit Amount    | `MEDIAN(AMT_CREDIT)`                        | Toàn danh mục hoặc nhóm | Hạn chế ảnh hưởng của giá trị ngoại lệ.                |
| Average Income          | `AVG(AMT_INCOME_TOTAL)`                     | Toàn danh mục hoặc nhóm | Có thể chịu ảnh hưởng bởi thu nhập ngoại lệ.           |
| Median Income           | `MEDIAN(AMT_INCOME_TOTAL)`                  | Toàn danh mục hoặc nhóm | Phù hợp khi phân phối thu nhập lệch phải.              |
| Credit-to-Income Ratio  | `AMT_CREDIT / NULLIF(AMT_INCOME_TOTAL, 0)`  | Hồ sơ                   | Quy mô khoản tín dụng so với thu nhập khai báo.        |
| Annuity-to-Income Ratio | `AMT_ANNUITY / NULLIF(AMT_INCOME_TOTAL, 0)` | Hồ sơ                   | Giữ nguyên tỷ lệ gốc trong bảng sạch, không nhân 12.   |

**Lưu ý:**

- AMT_ANNUITY là khoản trả nợ định kỳ của khoản vay, không phải thời hạn hoặc niên độ vay.
- Credit-to-Income Ratio không đồng nghĩa với tỷ lệ tổng dư nợ trên thu nhập.
- Chưa xác nhận kỳ thời gian của AMT_ANNUITY và AMT_INCOME_TOTAL từ tài liệu nguồn.
- Annuity-to-Income Ratio được giữ nguyên theo công thức trong script làm sạch.
- Không tự động nhân AMT_ANNUITY với 12.
- Không diễn giải Annuity-to-Income Ratio là tỷ lệ nghĩa vụ trả nợ hằng năm đã được chuẩn hóa.
- Khi tính tỷ lệ, cần xử lý mẫu số bằng 0 và dữ liệu thiếu.
- Khi tổng hợp, AVG bỏ qua các giá trị NULL.
- MEDIAN trong bảng KPI là ký hiệu thống kê. Trên SQL Server có thể sử dụng PERCENTILE_CONT(0.5) để tính trung vị.

### 5.3. KPI lịch sử hồ sơ vay tại Home Credit

| KPI                          | Công thức                                                                                   | Mức tính                | Ghi chú                                    |
| :--------------------------- | :------------------------------------------------------------------------------------------ | :---------------------- | :----------------------------------------- |
| Previous Application Count   | `n_prev`                                                                                    | Khách hàng              | Tổng số hồ sơ vay trước đây được ghi nhận. |
| Approved Application Count   | `n_approved`                                                                                | Khách hàng              | Số hồ sơ được phê duyệt.                   |
| Refused Application Count    | `n_refused`                                                                                 | Khách hàng              | Số hồ sơ bị từ chối.                       |
| Canceled Application Count   | `n_canceled`                                                                                | Khách hàng              | Số hồ sơ bị hủy.                           |
| Historical Approval Rate     | `n_approved / NULLIF(n_prev, 0)`                                                            | Khách hàng              | Tỷ lệ hồ sơ được phê duyệt.                |
| Historical Rejection Rate    | `n_refused / NULLIF(n_prev, 0)`                                                             | Khách hàng              | Tỷ lệ hồ sơ bị từ chối.                    |
| Historical Cancellation Rate | `n_canceled / NULLIF(n_prev, 0)`                                                            | Khách hàng              | Tỷ lệ hồ sơ bị hủy.                        |
| Previous History Coverage    | `(Số khách có bản ghi previous_application / Tổng số khách trong application_train) * 100%` | Toàn danh mục hoặc nhóm | Đo mức độ bao phủ của dữ liệu lịch sử.     |

Các chỉ tiêu n_prev, n_approved, n_refused và n_canceled sẽ được tạo trong giai đoạn Data Aggregation.

Các tỷ lệ lịch sử được lưu dưới dạng số thập phân từ 0 đến 1 và có thể định dạng phần trăm khi trình bày trên Power BI.

**Nguyên tắc xử lý khách hàng không có bản ghi lịch sử:**

- Có thể quy số lượng bản ghi lịch sử được ghi nhận về 0 sau LEFT JOIN.
- Giữ NULL cho các tỷ lệ lịch sử khi mẫu số bằng 0.
- Không thay thế tỷ lệ từ chối hoặc tỷ lệ phê duyệt thiếu bằng 0.
- Không kết luận khách hàng chưa từng vay chỉ vì không có bản ghi lịch sử trong bộ dữ liệu.

### 5.4. KPI lịch sử tín dụng bên ngoài (Bureau)

| KPI                     | Công thức                                                                     | Mức tính                | Ghi chú                                                                    |
| :---------------------- | :---------------------------------------------------------------------------- | :---------------------- | :------------------------------------------------------------------------- |
| Bureau Credit Count     | `n_bureau`                                                                    | Khách hàng              | Tổng số bản ghi tín dụng được ghi nhận tại bureau.                         |
| Active Credit Count     | `n_active`                                                                    | Khách hàng              | Số bản ghi có trạng thái Active.                                           |
| Closed Credit Count     | `n_closed`                                                                    | Khách hàng              | Số bản ghi có trạng thái Closed.                                           |
| Bad Debt Count          | `n_bad_debt`                                                                  | Khách hàng              | Số bản ghi có trạng thái Bad debt theo dữ liệu nguồn.                      |
| Overdue Credit Count    | `n_overdue`                                                                   | Khách hàng              | Số bản ghi có số tiền quá hạn lớn hơn 0.                                   |
| Active Credit Rate      | `n_active / NULLIF(n_bureau, 0)`                                              | Khách hàng              | Tỷ lệ bản ghi tín dụng đang hoạt động.                                     |
| Bureau Overdue Rate     | `(Số khách có n_overdue > 0 / Số khách có hồ sơ bureau) * 100%`               | Toàn danh mục hoặc nhóm | Tỷ lệ khách hàng có ít nhất một bản ghi tín dụng có số tiền quá hạn dương. |
| External Debt Amount    | `SUM(amt_debt_nonneg)` đối với currency 1                                     | Khách hàng              | Tổng dư nợ không âm được ghi nhận trong phạm vi mã tiền tệ chính.          |
| Bureau History Coverage | `(Số khách có bản ghi bureau / Tổng số khách trong application_train) * 100%` | Toàn danh mục hoặc nhóm | Mức độ bao phủ lịch sử tín dụng bên ngoài.                                 |

**Lưu ý:**

- Bureau Overdue Rate được tính trên các khách hàng thuộc phạm vi phân tích có bản ghi bureau.
- Không sử dụng tổng số bản ghi tín dụng làm mẫu số khi tính tỷ lệ khách hàng có quá hạn.
- Cần theo dõi mức độ đầy đủ của thông tin quá hạn khi tổng hợp.
- Chỉ tiêu External Debt Amount được tính trong phạm vi currency 1 để tránh cộng trực tiếp các mã tiền tệ khác nhau.
- Chỉ tiêu dư nợ không âm là quy ước phân tích, không phải số dư nợ đã được xác minh lại.
- Không thay thế số tiền NULL bằng 0 khi chưa có căn cứ nghiệp vụ.
- Bad debt theo dữ liệu nguồn không được diễn giải là nợ xấu theo quy định pháp luật hiện hành.

### 5.5. Relative Risk (Lift)

Relative Risk được sử dụng để so sánh tỷ lệ TARGET = 1 của từng nhóm khách hàng với tỷ lệ TARGET = 1 của toàn bộ danh mục.

**Công thức:**

`Relative Risk = Default Rate của nhóm / Default Rate toàn danh mục`

| Giá trị Relative Risk | Ý nghĩa                                      |
| :-------------------- | :------------------------------------------- |
| Nhỏ hơn 1             | Tỷ lệ rủi ro của nhóm thấp hơn mức chung.    |
| Bằng 1                | Tỷ lệ rủi ro của nhóm bằng mức chung.        |
| Lớn hơn 1             | Tỷ lệ rủi ro của nhóm cao hơn mức chung.     |
| Bằng 2                | Tỷ lệ rủi ro của nhóm gấp hai lần mức chung. |

**Ví dụ minh họa:**

Giả sử một nhóm khách hàng có Default Rate bằng 16%.

Default Rate tham chiếu của toàn bộ danh mục là khoảng 8.07%.

`Relative Risk = 16% / 8.07%`

`Relative Risk ≈ 1.98`

Như vậy, tỷ lệ TARGET = 1 của nhóm này cao gần 1.98 lần so với mức chung.

Đây là ví dụ minh họa phương pháp tính, không phải kết quả phân tích thực tế của một phân khúc khách hàng.

**Nguyên tắc sử dụng:**

- Luôn trình bày Default Rate cùng số lượng khách hàng.
- Sử dụng tỷ lệ chưa làm tròn khi tính Relative Risk.
- Không ưu tiên một nhóm chỉ vì Relative Risk cao nếu số lượng hồ sơ quá nhỏ.
- Khi xây dựng Dashboard, phải xác định rõ phạm vi danh mục tham chiếu và cách xử lý các bộ lọc.
- Sử dụng Relative Risk kết hợp Segment Share và Default Contribution để xác định nhóm cần ưu tiên phân tích.
- Relative Risk phản ánh sự khác biệt về tỷ lệ quan sát được, không chứng minh quan hệ nhân quả.
- Relative Risk không phải xác suất vỡ nợ dự đoán của từng khách hàng.

### 5.6. Nguyên tắc tính toán KPI

- Sử dụng application_train làm tập dữ liệu phân tích chính.
- Tổng hợp bureau và previous_application về một dòng trên mỗi khách hàng trước khi JOIN.
- Sử dụng LEFT JOIN để bảo toàn toàn bộ khách hàng trong application_train.
- Không tính Default Rate trực tiếp trên bảng bị nhân bản do JOIN nhiều-nhiều.
- Sử dụng NULLIF để tránh lỗi chia cho 0.
- Sử dụng kiểu dữ liệu số thập phân hoặc số thực để tránh phép chia số nguyên trong SQL.
- Không thay thế toàn bộ giá trị NULL bằng 0.
- Phân biệt số lượng bản ghi lịch sử và số lượng khách hàng duy nhất.
- Phân biệt hồ sơ được phê duyệt với khoản vay đã được giải ngân.
- Sử dụng Median hoặc Percentile khi phân tích các chỉ tiêu có phân phối lệch hoặc giá trị ngoại lệ.
- Giữ nguyên giá trị tính toán gốc và chỉ làm tròn tại bước trình bày báo cáo.
- Các tỷ lệ được định dạng phần trăm trên Power BI mà không nhân 100 thêm lần nữa nếu giá trị đã được chuyển sang thang phần trăm.

---

## 6. Phạm vi và giới hạn (Scope & Limitations)

### 6.1. Phạm vi dữ liệu

Dự án sử dụng ba bảng dữ liệu chính:

| Bảng                 | Phạm vi sử dụng                                               |
| :------------------- | :------------------------------------------------------------ |
| application_train    | Phân tích thông tin khách hàng, hồ sơ vay hiện tại và TARGET. |
| bureau               | Phân tích lịch sử tín dụng bên ngoài.                         |
| previous_application | Phân tích lịch sử các hồ sơ vay trước đây tại Home Credit.    |

Kết hợp sử dụng tài liệu HomeCredit_columns_description.csv để đối chiếu ý nghĩa nghiệp vụ của các trường dữ liệu.

### 6.2. Phạm vi công việc

| Giai đoạn                  | Nội dung                                                                |
| :------------------------- | :---------------------------------------------------------------------- |
| Data Import                | Nhập dữ liệu gốc vào SQL Server.                                        |
| Data Exploration           | Khám phá cấu trúc, phân phối và đặc điểm dữ liệu.                       |
| Data Quality Assessment    | Kiểm tra dữ liệu thiếu, trùng lặp, giá trị bất thường và mã quy ước.    |
| Data Cleaning              | Chuẩn hóa kiểu dữ liệu, xử lý giá trị đặc biệt và bảo toàn dữ liệu gốc. |
| Feature Engineering        | Tạo các biến dẫn xuất phục vụ phân tích.                                |
| Data Validation            | Kiểm chứng dữ liệu trước và sau làm sạch.                               |
| Data Aggregation           | Tổng hợp dữ liệu lịch sử về cấp độ khách hàng.                          |
| Data Modeling              | Thiết kế Data Mart theo mô hình Star Schema.                            |
| SQL Business Analysis      | Phân tích các câu hỏi nghiệp vụ và KPI bằng SQL.                        |
| Data Visualization         | Xây dựng Dashboard Power BI.                                            |
| Insights & Recommendations | Tổng hợp phát hiện và đề xuất hướng giám sát.                           |
| Documentation              | Hoàn thiện tài liệu và quản lý phiên bản trên GitHub.                   |

Data Modeling trong phạm vi dự án là thiết kế cấu trúc dữ liệu phục vụ phân tích, không phải xây dựng mô hình dự đoán Machine Learning.

### 6.3. Giới hạn nguồn dữ liệu

Dự án không sử dụng các bảng sau trong phạm vi hiện tại:

| Bảng                      | Lý do                                                                  |
| :------------------------ | :--------------------------------------------------------------------- |
| application_test.csv      | Không có biến TARGET để phục vụ phân tích tỷ lệ rủi ro quan sát được.  |
| bureau_balance.csv        | Chưa mở rộng phân tích lịch sử trạng thái tín dụng theo tháng.         |
| POS_CASH_balance.csv      | Chưa mở rộng phân tích lịch sử khoản vay POS và Cash theo tháng.       |
| credit_card_balance.csv   | Chưa mở rộng phân tích giao dịch và dư nợ thẻ tín dụng theo tháng.     |
| installments_payments.csv | Chưa mở rộng phân tích lịch sử thanh toán thực tế theo từng kỳ trả nợ. |

Do không sử dụng installments_payments.csv, dự án không đánh giá trực tiếp hành vi thanh toán đúng hạn hoặc chậm hạn tại từng kỳ trả nợ trước đây của khách hàng tại Home Credit.

### 6.4. Giới hạn chất lượng dữ liệu

- Một số trường dữ liệu có tỷ lệ thiếu cao.
- Một số giá trị đặc biệt được biểu diễn bằng các mã quy ước như XNA, XAP và 365243.
- Ý nghĩa chính thức của toàn bộ mã quy ước chưa được xác nhận đầy đủ.
- Một số chỉ tiêu số tiền có giá trị ngoại lệ.
- Một số giá trị số tiền có thể bị làm tròn khi chuẩn hóa kiểu dữ liệu.
- Không phải mọi khách hàng trong application_train đều có bản ghi trong hai bảng lịch sử.
- Hai bảng lịch sử chứa các mã khách hàng không thuộc application_train.
- Không thể xác định khách hàng chưa từng vay chỉ dựa trên việc không có bản ghi lịch sử.
- Chưa xác định được tên và tỷ giá của các mã tiền tệ trong bureau.
- Chưa xác nhận kỳ thời gian của AMT_ANNUITY và AMT_INCOME_TOTAL.
- Chưa đối chiếu độ chính xác số học trên toàn bộ từng bản ghi.
- Các kiểm chứng bổ sung về lỗi ép kiểu INT và số tiền đề nghị không dương cần được ghi nhận trong Cleaning Log sau khi thực hiện.

Chi tiết các vấn đề và phương pháp xử lý dữ liệu được trình bày tại [Cleaning Log](./03_cleaning_log.md).

### 6.5. Giới hạn phương pháp phân tích

- Dự án tập trung vào phân tích mô tả và so sánh các nhóm khách hàng.
- Không xây dựng mô hình dự đoán xác suất vỡ nợ.
- Không thực hiện Credit Scoring tự động.
- Không đánh giá mô hình bằng các chỉ tiêu AUC, ROC, Precision, Recall hoặc F1-score.
- Không xây dựng hệ thống tự động phê duyệt hoặc từ chối tín dụng.
- Không khẳng định quan hệ nhân quả từ các mối liên hệ quan sát được.
- Các nhóm khách hàng có quy mô nhỏ có thể cho kết quả tỷ lệ thiếu ổn định.
- Dữ liệu mang tính lịch sử từ cuộc thi Home Credit và không phản ánh đầy đủ điều kiện kinh tế hoặc quy định tín dụng hiện tại.
- Các kết quả không được sử dụng trực tiếp để thay thế đánh giá tín dụng chuyên nghiệp.
- Các đặc điểm nhân khẩu học cần được phân tích thận trọng, không sử dụng để tự động phân biệt đối xử trong hoạt động tín dụng.

---

## 7. Kết quả đầu ra dự kiến (Expected Deliverables)

| Sản phẩm                   | Nội dung                                                                                        |
| :------------------------- | :---------------------------------------------------------------------------------------------- |
| SQL Database               | Dữ liệu gốc, dữ liệu sạch, bảng tổng hợp và Data Mart.                                          |
| SQL Scripts                | Script nhập dữ liệu, làm sạch, kiểm chứng, tổng hợp, xây dựng Data Mart và phân tích nghiệp vụ. |
| Python Notebooks           | Khám phá, kiểm tra và trực quan hóa dữ liệu trong phạm vi phân tích mô tả.                      |
| Cleaning Log               | Nhật ký các vấn đề dữ liệu, phương pháp xử lý và kết quả kiểm chứng.                            |
| Data Model                 | Mô hình Star Schema và mô tả quan hệ giữa các bảng.                                             |
| Power BI Dashboard         | Báo cáo tổng quan rủi ro, đặc điểm khách hàng, tài chính và lịch sử tín dụng.                   |
| Insights & Recommendations | Tổng hợp các phát hiện và đề xuất hướng phân tích, giám sát.                                    |
| README                     | Giới thiệu dự án, phương pháp, kết quả chính và liên kết tới tài liệu chi tiết.                 |

---

## 8. Tiêu chí hoàn thành dự án (Success Criteria)

- Bảo toàn toàn bộ 307,511 hồ sơ thuộc application_train trong bảng phân tích chính.
- Không phát sinh trùng lặp khóa khách hàng trong bảng phân tích cấp khách hàng.
- Tổng hợp chính xác dữ liệu lịch sử từ bureau và previous_application.
- Kiểm chứng số dòng và các chỉ tiêu trước và sau tổng hợp.
- Xây dựng Data Mart có cấu trúc phù hợp với mục tiêu phân tích.
- Đảm bảo các KPI được tính nhất quán giữa SQL và Power BI.
- Trả lời được năm nhóm câu hỏi nghiệp vụ đã xác định.
- Trình bày rõ số lượng khách hàng, Default Rate và Relative Risk khi so sánh các phân khúc.
- Ghi nhận rõ phương pháp, giả định và giới hạn phân tích.
- Đề xuất các hướng giám sát dựa trên bằng chứng dữ liệu.
- Hoàn thiện tài liệu dự án để người đọc có thể hiểu và tái hiện quy trình phân tích.

---

## 9. Kết luận

Dự án Home Credit Default Risk hướng đến việc xây dựng một quy trình phân tích dữ liệu rủi ro tín dụng hoàn chỉnh, từ dữ liệu thô đến báo cáo phục vụ các câu hỏi nghiệp vụ.

Trọng tâm của dự án là chất lượng dữ liệu, khả năng kết hợp dữ liệu đa bảng, tính nhất quán của KPI và khả năng giải thích các kết quả phân tích.

Thông qua việc phân tích thông tin hồ sơ hiện tại, đặc điểm tài chính, lịch sử hồ sơ vay và lịch sử tín dụng bên ngoài, dự án hướng tới xác định các nhóm khách hàng có tỷ lệ gặp khó khăn trong thanh toán cao hơn mức chung.

Các kết quả được sử dụng để hỗ trợ phân tích và đề xuất hướng giám sát rủi ro, không phải để dự đoán xác suất vỡ nợ hoặc đưa ra quyết định tín dụng tự động.
