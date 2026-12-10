# Cleaning Log — Home Credit Default Risk

Nhật ký các vấn đề dữ liệu phát hiện được, kết quả kiểm chứng và phương pháp xử lý trong dự án phân tích rủi ro tín dụng.

Dữ liệu gốc tại schema `stg` được giữ nguyên. Trong dự án, Default và Default Rate dùng theo nhãn `TARGET = 1` (khó khăn thanh toán), không phải vỡ nợ pháp lý. Dữ liệu đã làm sạch được lưu tại schema `dbo` thông qua script `sql/03_clean.sql`.

**Nguồn khám phá:** `notebooks/01_data_overview.ipynb` và các truy vấn kiểm chứng trên SQL Server.

## Nguyên tắc làm sạch dữ liệu

1. **Raw Data Preservation:** Không sửa hoặc xóa dữ liệu gốc trong schema `stg`.
2. **Data Preservation:** Không loại bỏ bản ghi khi chưa có lý do nghiệp vụ rõ ràng.
3. **Business-driven Cleaning:** Phân biệt dữ liệu thiếu, giá trị không hợp lệ, mã quy ước và giá trị ngoại lệ trước khi xử lý.
4. **Data Traceability:** Ghi nhận vấn đề, phương pháp xử lý và số lượng bản ghi bị ảnh hưởng. Ưu tiên giữ giá trị gốc hoặc tạo cờ đánh dấu khi phù hợp.
5. **Data Validation:** Kiểm tra số dòng, số cột, kiểu dữ liệu, khóa chính và chất lượng dữ liệu trước và sau khi làm sạch. Chỉ lựa chọn các cột phù hợp với mục tiêu phân tích.

---

## Tóm tắt các vấn đề và phương pháp xử lý

| Vấn đề                           | Bảng                 | Số dòng / cột ảnh hưởng             | Phương pháp xử lý                                            | Trạng thái                          |
| :------------------------------- | :------------------- | :---------------------------------- | :----------------------------------------------------------- | :---------------------------------- |
| Mất cân bằng TARGET              | application_train    | 24,825 dòng TARGET = 1              | Giữ nguyên, sử dụng Default Rate kết hợp số lượng khách hàng | Đã thực hiện                        |
| Mã 365243 trong DAYS_EMPLOYED    | application_train    | 55,374 dòng                         | NULL + cờ `is_employed_anomaly`                              | Đã thực hiện                        |
| XNA trong ORGANIZATION_TYPE      | application_train    | 55,374 dòng                         | Chuyển NULL                                                  | Đã thực hiện                        |
| XNA trong CODE_GENDER            | application_train    | 4 dòng                              | Chuyển NULL                                                  | Đã thực hiện                        |
| Ngoại lệ thu nhập                | application_train    | 3,014 dòng                          | Giữ giá trị gốc + cờ `is_income_outlier`                     | Đã thực hiện                        |
| Thiếu thông tin tuổi xe          | application_train    | 202,929 dòng                        | Giữ NULL và `flag_own_car`                                   | Đã thực hiện                        |
| Dư nợ âm                         | bureau               | 8,418 dòng                          | Giữ giá trị gốc + cờ `is_negative_debt`                      | Đã thực hiện                        |
| Số tiền quá hạn dương            | bureau               | 4,158 dòng                          | Tạo cờ `has_overdue`                                         | Đã thực hiện                        |
| Nhiều mã tiền tệ                 | bureau               | 1,408 dòng khác currency 1          | Giữ mã tiền tệ + cờ `is_non_main_currency`                   | Đã thực hiện                        |
| Mã 365243 trong 5 cột DAYS\_\*   | previous_application | Tối đa 934,444 dòng/cột             | Chuyển NULL đối với các cột được giữ lại                     | Đã thực hiện                        |
| XNA/XAP trong mục đích vay       | previous_application | 1,600,579 dòng                      | Phân biệt XNA và XAP theo ngữ cảnh nghiệp vụ                 | Đã thực hiện                        |
| XNA trong phương thức thanh toán | previous_application | 627,384 dòng                        | Chuyển NULL + cờ `is_payment_type_unknown`                   | Đã thực hiện                        |
| Cột thiếu trên 50%               | Cả 3 bảng            | Lần lượt 41, 2 và 4 cột trước xử lý | Lựa chọn cột theo giá trị nghiệp vụ                          | Đã thực hiện trong phạm vi hiện tại |

---

## 1. Tổng quan dữ liệu thô (`stg`)

| Bảng                       |   Số dòng | Số cột | Khóa / Quan hệ                                                                                                      |
| :------------------------- | --------: | -----: | :------------------------------------------------------------------------------------------------------------------ |
| `stg.application_train`    |   307,511 |    122 | `SK_ID_CURR` duy nhất, mỗi khách hàng tương ứng với một bản ghi.                                                    |
| `stg.bureau`               | 1,716,428 |     17 | `SK_ID_BUREAU` duy nhất. Có 305,811 mã khách hàng `SK_ID_CURR`, trung bình 5.61 bản ghi/khách hàng, min 1, max 116. |
| `stg.previous_application` | 1,670,214 |     37 | `SK_ID_PREV` duy nhất. Có 338,857 mã khách hàng `SK_ID_CURR`, trung bình 4.93 bản ghi/khách hàng, min 1, max 77.    |

**Ghi chú:**

- `application_train`: Thông tin khách hàng và hồ sơ vay hiện tại.
- `bureau`: Lịch sử tín dụng của khách hàng tại các tổ chức tín dụng khác.
- `previous_application`: Lịch sử các hồ sơ vay trước đây tại Home Credit.
- Hai bảng lịch sử có quan hệ logic 1-nhiều với bảng chính thông qua `SK_ID_CURR` đối với các mã khách hàng khớp nhau.
- Phạm vi khách hàng giữa các bảng đã được kiểm chứng.
- Không phải mọi khách hàng trong bảng chính đều xuất hiện trong hai bảng lịch sử.

### 1.1. Kiểm chứng phạm vi khách hàng giữa các bảng

```sql
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN b.SK_ID_CURR IS NULL
             THEN 1 ELSE 0 END) AS no_bureau,
    SUM(CASE WHEN p.SK_ID_CURR IS NULL
             THEN 1 ELSE 0 END) AS no_prev
FROM stg.application_train a
LEFT JOIN (
    SELECT DISTINCT SK_ID_CURR
    FROM stg.bureau
) b ON a.SK_ID_CURR = b.SK_ID_CURR
LEFT JOIN (
    SELECT DISTINCT SK_ID_CURR
    FROM stg.previous_application
) p ON a.SK_ID_CURR = p.SK_ID_CURR;
```

**Kiểm tra khách hàng trong bureau không thuộc application_train:**

```sql
SELECT COUNT(DISTINCT b.SK_ID_CURR) AS bureau_not_in_train
FROM stg.bureau b
WHERE NOT EXISTS (
    SELECT 1
    FROM stg.application_train a
    WHERE a.SK_ID_CURR = b.SK_ID_CURR
);
```

**Kiểm tra khách hàng trong previous_application không thuộc application_train:**

```sql
SELECT COUNT(DISTINCT p.SK_ID_CURR) AS prev_not_in_train
FROM stg.previous_application p
WHERE NOT EXISTS (
    SELECT 1
    FROM stg.application_train a
    WHERE a.SK_ID_CURR = p.SK_ID_CURR
);
```

**Kết quả kiểm chứng:**

| Chỉ tiêu                                                              |  bureau | previous_application |
| :-------------------------------------------------------------------- | ------: | -------------------: |
| Tổng số khách hàng duy nhất                                           | 305,811 |              338,857 |
| Khách hàng có trong application_train                                 | 263,491 |              291,057 |
| Khách hàng không thuộc application_train                              |  42,320 |               47,800 |
| Khách hàng trong application_train không có bản ghi lịch sử tương ứng |  44,020 |               16,454 |
| Tỷ lệ bao phủ khách hàng trong application_train                      |  85.69% |               94.65% |
| Tỷ lệ khách hàng không có bản ghi lịch sử tương ứng                   |  14.31% |                5.35% |

**Nhận xét:**

- Không phải mọi khách hàng trong application_train đều có bản ghi tương ứng trong hai bảng lịch sử.
- Hai bảng lịch sử chứa các mã khách hàng không thuộc tập application_train.
- Các khách hàng ngoài tập train có thể thuộc tập test, nhưng chưa được kiểm chứng.
- Không có bản ghi lịch sử không đồng nghĩa với khách hàng chưa từng vay.

**Phương pháp xử lý:**

- Giữ nguyên toàn bộ bản ghi trong các bảng sạch.
- Không thiết lập FOREIGN KEY trực tiếp từ toàn bộ hai bảng lịch sử đến application_train.
- Tổng hợp dữ liệu lịch sử về một dòng trên mỗi khách hàng trước khi JOIN vào bảng phân tích chính.
- Sử dụng LEFT JOIN khi xây dựng Data Mart để bảo toàn toàn bộ 307,511 khách hàng trong application_train.
- Sử dụng DISTINCT khi kiểm tra sự tồn tại của khách hàng để tránh nhân bản dòng.

---

## 2. `application_train` — Vấn đề và phương pháp xử lý

| Cột                        | Vấn đề                                                                                                                                                                                                                                                                                                                                                                             | Mức độ (số dòng / %)                                        | Phương án xử lý tại giai đoạn khám phá                                                                                        |
| :------------------------- | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :---------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------- |
| `TARGET`                   | Mất cân bằng lớp (Class Imbalance). Nhóm TARGET = 1 chiếm tỷ lệ thấp so với nhóm TARGET = 0 (282,686 dòng / 91.93%).                                                                                                                                                                                                                                                               | 24,825 dòng / 8.07%.                                        | Giữ nguyên. Sử dụng Default Rate (%) làm KPI chính khi so sánh rủi ro giữa các nhóm, đồng thời trình bày số lượng khách hàng. |
| Nhóm 41 cột thiếu trên 50% | Tỷ lệ NULL cao, tập trung ở các đặc trưng nhà ở/tòa nhà như `COMMONAREA_*`, `NONLIVINGAPARTMENTS_*`, `FONDKAPREMONT_MODE`, `LIVINGAPARTMENTS_*`, `FLOORSMIN_*`, `YEARS_BUILD_*`, `LANDAREA_*`, `BASEMENTAREA_*`, `NONLIVINGAREA_*`, `ELEVATORS_*`, `WALLSMATERIAL_MODE`, `APARTMENTS_*`, `ENTRANCES_*`, `LIVINGAREA_*`, `HOUSETYPE_MODE`. Ngoài ra có OWN_CAR_AGE và EXT_SOURCE_1. | 41 cột thiếu từ 50.18% đến 69.87% (154,297 – 214,865 dòng). | Không đưa nhóm đặc trưng nhà ở/tòa nhà có tỷ lệ thiếu cao vào bảng phân tích hiện tại. Giữ dữ liệu gốc tại staging.           |
| `OWN_CAR_AGE`              | Thiếu nhiều thông tin tuổi xe, chủ yếu ở nhóm khách hàng không sở hữu ô tô.                                                                                                                                                                                                                                                                                                        | 202,929 dòng / 65.99%.                                      | Giữ nguyên NULL và giữ `flag_own_car` để phân tích kết hợp. Đã kiểm chứng theo tình trạng sở hữu xe.                          |
| `EXT_SOURCE_1`             | Thiếu nhiều điểm đánh giá từ nguồn dữ liệu bên ngoài.                                                                                                                                                                                                                                                                                                                              | 56.38%.                                                     | Giữ lại vì có giá trị phân tích rủi ro tín dụng. Không điền NULL tùy ý.                                                       |
| `DAYS_EMPLOYED`            | Xuất hiện mã quy ước 365243, tương đương khoảng 1,000 năm. Các giá trị thời gian làm việc thông thường được biểu diễn bằng số ngày không dương, min = -17,912 ngày.                                                                                                                                                                                                                | 55,374 dòng / 18.01%.                                       | Chuyển mã 365243 thành NULL, tạo cờ `is_employed_anomaly` và quy đổi thời gian làm việc sang năm.                             |
| `ORGANIZATION_TYPE`        | Xuất hiện XNA. Số lượng khớp với số dòng có DAYS_EMPLOYED = 365243.                                                                                                                                                                                                                                                                                                                | 55,374 dòng / 18.01%.                                       | Chuyển XNA thành NULL. Không tạo thêm cờ riêng vì `is_employed_anomaly` phản ánh cùng nhóm bản ghi.                           |
| `AMT_INCOME_TOTAL`         | Phân phối lệch phải mạnh. Giá trị lớn nhất là 117,000,000, gấp khoảng 247.6 lần P99 = 472,500.                                                                                                                                                                                                                                                                                     | MAX = 117,000,000; P99 = 472,500.                           | Giữ nguyên giá trị gốc. Tạo cờ `is_income_outlier`. Sử dụng median hoặc phân tích độ nhạy có và không có ngoại lệ khi cần.    |
| `CODE_GENDER`              | Xuất hiện XNA bên cạnh F (202,448) và M (105,059).                                                                                                                                                                                                                                                                                                                                 | 4 dòng / 0.001%.                                            | Chuyển XNA thành NULL, giữ nguyên bản ghi.                                                                                    |

### 2.1. Quy ước cần chuyển đổi (không phải lỗi dữ liệu)

| Cột                                   | Mô tả                                                                                                    | Cách chuyển đổi                                                                         |
| :------------------------------------ | :------------------------------------------------------------------------------------------------------- | :-------------------------------------------------------------------------------------- |
| `DAYS_BIRTH`                          | Giá trị âm thể hiện số ngày tính ngược từ thời điểm nộp hồ sơ về ngày sinh. Min = -25,229, max = -7,489. | `age_years = -DAYS_BIRTH / 365.25`                                                      |
| `DAYS_EMPLOYED`                       | Giá trị không dương thể hiện thời gian làm việc tính theo ngày.                                          | `years_employed = -DAYS_EMPLOYED / 365.25`, ngoại trừ mã 365243 được chuyển thành NULL. |
| Các cột số đang lưu dưới dạng văn bản | Cần chuẩn hóa kiểu dữ liệu để phục vụ tính toán.                                                         | Sử dụng TRY_CAST sang INT, TINYINT, FLOAT hoặc DECIMAL tùy theo ý nghĩa của cột.        |
| Các cột phân loại                     | Có thể chứa chuỗi rỗng.                                                                                  | Sử dụng NULLIF để chuyển chuỗi rỗng thành NULL.                                         |

### 2.2. Nhóm thu nhập có quy mô nhỏ

| NAME_INCOME_TYPE | Số dòng |
| :--------------- | ------: |
| Unemployed       |      22 |
| Student          |      18 |
| Businessman      |      10 |
| Maternity leave  |       5 |
| **Tổng cộng**    |  **55** |

Bảng application_train có 8 nhóm thu nhập. Bốn nhóm trên chỉ chiếm khoảng 0.018% tổng số bản ghi.

**Phương pháp xử lý:**

- Giữ nguyên các nhóm thu nhập trong bảng sạch.
- Có thể gộp các nhóm có quy mô nhỏ khi trực quan hóa dữ liệu nếu phù hợp.
- Khi phân tích Default Rate, cần xem xét số lượng khách hàng trong từng nhóm để tránh kết luận thiếu tin cậy.

### 2.3. Tạo biến dẫn xuất (Feature Engineering)

| Biến mới               | Công thức / Quy tắc                                | Ý nghĩa                                                                                                    |
| :--------------------- | :------------------------------------------------- | :--------------------------------------------------------------------------------------------------------- |
| `age_years`            | `-DAYS_BIRTH / 365.25`                             | Tuổi khách hàng.                                                                                           |
| `years_employed`       | `-DAYS_EMPLOYED / 365.25`, loại trừ mã 365243.     | Số năm làm việc.                                                                                           |
| `is_employed_anomaly`  | 1 nếu DAYS_EMPLOYED = 365243, ngược lại bằng 0.    | Đánh dấu mã thời gian làm việc bất thường.                                                                 |
| `is_income_outlier`    | 1 nếu AMT_INCOME_TOTAL > 472500, ngược lại bằng 0. | Đánh dấu thu nhập vượt ngưỡng P99.                                                                         |
| `credit_income_ratio`  | `amt_credit / NULLIF(amt_income, 0)`               | Tỷ lệ khoản vay trên thu nhập.                                                                             |
| `annuity_income_ratio` | `amt_annuity / NULLIF(amt_income, 0)`              | Tỷ lệ khoản trả nợ trên thu nhập. Cần xác nhận kỳ thời gian trước khi diễn giải như tỷ lệ nghĩa vụ trả nợ. |

---

## 3. Kiểm chứng giả thuyết trong `application_train`

### 3.1. Kiểm chứng mã DAYS_EMPLOYED = 365243

**Giả thuyết ban đầu:** Các bản ghi có DAYS_EMPLOYED = 365243 chủ yếu thuộc nhóm người nghỉ hưu (Pensioner).

```sql
SELECT
    NAME_INCOME_TYPE,
    ORGANIZATION_TYPE,
    COUNT(*) AS n,
    SUM(
        CASE WHEN TRY_CAST(DAYS_EMPLOYED AS FLOAT) = 365243
             THEN 1 ELSE 0
        END
    ) AS emp_365243_cnt
FROM stg.application_train
WHERE TRY_CAST(DAYS_EMPLOYED AS FLOAT) = 365243
   OR ORGANIZATION_TYPE = 'XNA'
GROUP BY
    NAME_INCOME_TYPE,
    ORGANIZATION_TYPE
ORDER BY n DESC;
```

**Kết quả kiểm chứng:**

| NAME_INCOME_TYPE | ORGANIZATION_TYPE |          n | emp_365243_cnt |
| :--------------- | :---------------- | ---------: | -------------: |
| Pensioner        | XNA               |     55,352 |         55,352 |
| Unemployed       | XNA               |         22 |             22 |
| **Tổng cộng**    |                   | **55,374** |     **55,374** |

**Nhận xét:**

- Toàn bộ 55,374 dòng có DAYS_EMPLOYED = 365243 đều có ORGANIZATION_TYPE = XNA.
- Trong đó có 55,352 dòng thuộc nhóm Pensioner và 22 dòng thuộc nhóm Unemployed.
- Không có bản ghi nào thuộc các nhóm thu nhập khác trong kết quả kiểm chứng.
- Kết quả củng cố giả thuyết mã 365243 liên quan đến khách hàng nghỉ hưu hoặc không có việc làm.
- Không thể diễn giải mã 365243 là số ngày làm việc thực tế.

**Phương pháp xử lý:**

- Chuyển mã 365243 thành NULL tại cột `years_employed`.
- Chuyển ORGANIZATION_TYPE = XNA thành NULL.
- Tạo cờ `is_employed_anomaly`.
- Giữ nguyên toàn bộ bản ghi khách hàng.

### 3.2. Kiểm chứng OWN_CAR_AGE theo FLAG_OWN_CAR

**Giả thuyết:** Phần lớn dữ liệu thiếu trong OWN_CAR_AGE xuất phát từ việc khách hàng không sở hữu ô tô.

```sql
SELECT
    FLAG_OWN_CAR,
    COUNT(*) AS total_rows,
    SUM(
        CASE WHEN OWN_CAR_AGE IS NULL
               OR OWN_CAR_AGE = ''
             THEN 1 ELSE 0
        END
    ) AS null_count
FROM stg.application_train
GROUP BY FLAG_OWN_CAR;
```

**Kết quả kiểm chứng:**

| FLAG_OWN_CAR  | Tổng số dòng | Số dòng thiếu tuổi xe | Tỷ lệ thiếu |
| :------------ | -----------: | --------------------: | ----------: |
| N             |      202,924 |               202,924 |        100% |
| Y             |      104,587 |                     5 |     0.0048% |
| **Tổng cộng** |  **307,511** |           **202,929** |  **65.99%** |

**Nhận xét:**

- Toàn bộ 202,924 khách hàng không sở hữu ô tô đều thiếu thông tin tuổi xe.
- Chỉ có 5 khách hàng sở hữu ô tô nhưng thiếu thông tin tuổi xe.
- Phần lớn dữ liệu thiếu thuộc dạng Structural Missing Data (dữ liệu thiếu do bản chất nghiệp vụ).
- Không thể khẳng định mọi giá trị NULL đều đồng nghĩa với không sở hữu ô tô.
- Tỷ lệ thiếu cao không phải là lý do duy nhất để loại bỏ một cột dữ liệu.

**Phương pháp xử lý:**

- Giữ nguyên `own_car_age` và `flag_own_car`.
- Giữ nguyên giá trị NULL.
- Không điền dữ liệu thiếu bằng Mean, Median hoặc 0.
- Khi phân tích tuổi xe, chỉ xét nhóm khách hàng sở hữu ô tô và có thông tin tuổi xe.

### 3.3. Kiểm tra chuỗi rỗng trong các cột số

**Mục đích:** Kiểm tra nguy cơ chuyển chuỗi rỗng thành giá trị số 0 khi sử dụng TRY_CAST.

```sql
SELECT
    SUM(CASE WHEN AMT_INCOME_TOTAL = ''
        THEN 1 ELSE 0 END) AS empty_income,
    SUM(CASE WHEN AMT_CREDIT = ''
        THEN 1 ELSE 0 END) AS empty_credit,
    SUM(CASE WHEN AMT_ANNUITY = ''
        THEN 1 ELSE 0 END) AS empty_annuity,
    SUM(CASE WHEN OWN_CAR_AGE = ''
        THEN 1 ELSE 0 END) AS empty_car_age
FROM stg.application_train;
```

**Kết quả kiểm chứng:**

| Cột                | Số dòng chứa chuỗi rỗng |
| :----------------- | ----------------------: |
| `AMT_INCOME_TOTAL` |                       0 |
| `AMT_CREDIT`       |                       0 |
| `AMT_ANNUITY`      |                       0 |
| `OWN_CAR_AGE`      |                       0 |

**Nhận xét:**

- Không phát hiện chuỗi rỗng tại 4 cột số được kiểm tra.
- Chưa phát hiện rủi ro chuyển chuỗi rỗng thành số 0 tại 4 cột này.
- Kết quả chỉ áp dụng cho các cột đã kiểm tra, không đại diện cho toàn bộ bảng.

**Phương pháp xử lý:**

- Giữ nguyên logic làm sạch hiện tại đối với 4 cột đã kiểm chứng.
- Ưu tiên kết hợp NULLIF và TRY_CAST khi chuẩn hóa các cột số dạng văn bản trong những bảng tiếp theo.
- Kiểm tra lỗi ép kiểu sau khi làm sạch.

**Cú pháp chuẩn hóa an toàn:**

```sql
TRY_CAST(NULLIF(column_name, '') AS FLOAT)
```

---

## 4. Khám phá và định hướng làm sạch `bureau` và `previous_application`

### 4.1. Bảng `bureau`

- Tổng số dòng: **1,716,428**.
- Tổng số cột: **17**.
- Khóa chính của bảng sạch: `sk_id_bureau`.

#### 4.1.1. Kiểm tra dữ liệu thiếu

| Cột                      | Số dòng thiếu | Tỷ lệ thiếu (%) | Phương án xử lý tại giai đoạn khám phá                     |
| :----------------------- | ------------: | --------------: | :--------------------------------------------------------- |
| `AMT_ANNUITY`            |     1,226,791 |           71.47 | Không đưa vào bảng phân tích chính trong phạm vi hiện tại. |
| `AMT_CREDIT_MAX_OVERDUE` |     1,124,488 |           65.51 | Giữ NULL, giữ cột trong bảng sạch.                         |
| `DAYS_ENDDATE_FACT`      |       633,653 |           36.92 | Giữ NULL. Đã kiểm chứng theo trạng thái khoản vay.         |
| `AMT_CREDIT_SUM_LIMIT`   |       591,780 |           34.48 | Giữ NULL, phục vụ phân tích hạn mức tín dụng.              |
| `AMT_CREDIT_SUM_DEBT`    |       257,669 |           15.01 | Giữ NULL vì đây là chỉ tiêu dư nợ quan trọng.              |
| `DAYS_CREDIT_ENDDATE`    |       105,553 |            6.15 | Giữ NULL.                                                  |
| `AMT_CREDIT_SUM`         |            13 |            0.00 | Giữ NULL đối với 13 bản ghi thiếu.                         |

**Nhận xét:**

- Có 2 cột thiếu trên 50% dữ liệu.
- AMT_ANNUITY có tỷ lệ thiếu cao nhất, đạt 71.47%.
- Có 7 cột chứa NULL hoặc chuỗi rỗng theo kết quả kiểm tra.
- 10 cột còn lại không có dữ liệu thiếu theo tiêu chí kiểm tra.
- AMT_CREDIT_SUM có 13 dòng thiếu mặc dù tỷ lệ hiển thị là 0.00% do làm tròn.
- Không sử dụng tỷ lệ NULL làm tiêu chí duy nhất để quyết định loại bỏ cột.

#### 4.1.2. Phân bổ trạng thái khoản vay

| CREDIT_ACTIVE |       Số dòng |
| :------------ | ------------: |
| Closed        |     1,079,273 |
| Active        |       630,607 |
| Sold          |         6,527 |
| Bad debt      |            21 |
| **Tổng cộng** | **1,716,428** |

**Phương án xử lý tại giai đoạn khám phá:**

Giữ nguyên toàn bộ các trạng thái khoản vay. Không loại nhóm Bad debt mặc dù chỉ có 21 bản ghi vì đây là nhóm có ý nghĩa đối với phân tích rủi ro tín dụng.

#### 4.1.3. Phân bổ loại tiền tệ

| CREDIT_CURRENCY |       Số dòng |
| :-------------- | ------------: |
| currency 1      |     1,715,020 |
| currency 2      |         1,224 |
| currency 3      |           174 |
| currency 4      |            10 |
| **Tổng cộng**   | **1,716,428** |

**Nhận xét:**

- Currency 1 là nhóm tiền tệ chiếm ưu thế.
- Có 1,408 bản ghi thuộc các mã tiền tệ còn lại.
- Chưa xác định được tên và tỷ giá của từng loại tiền tệ.

**Phương án xử lý tại giai đoạn khám phá:**

- Giữ nguyên CREDIT_CURRENCY.
- Tạo cờ `is_non_main_currency` cho các mã khác currency 1.
- Không cộng trực tiếp số tiền khác loại tiền tệ khi chưa có cơ sở xác nhận chúng đã được quy đổi về cùng đơn vị.

#### 4.1.4. Phân bổ loại khoản vay

| CREDIT_TYPE          |   Số dòng |
| :------------------- | --------: |
| Consumer credit      | 1,251,615 |
| Credit card          |   402,195 |
| Unknown type of loan |       555 |
| Real estate loan     |        27 |
| Mobile operator loan |         1 |
| Interbank credit     |         1 |

Bảng trên trình bày một số nhóm khoản vay tiêu biểu, không phải toàn bộ các nhóm CREDIT_TYPE.

**Phương án xử lý tại giai đoạn khám phá:**

- Giữ nguyên các nhóm khoản vay.
- Có thể gộp các nhóm có quy mô nhỏ khi trực quan hóa.
- Không xóa các bản ghi chỉ vì loại khoản vay ít xuất hiện.

#### 4.1.5. Kiểm tra dư nợ và số tiền quá hạn

| Cột                      |           Min |         Max | Phát hiện                                 |
| :----------------------- | ------------: | ----------: | :---------------------------------------- |
| `AMT_CREDIT_SUM_DEBT`    | -4,705,600.32 | 170,100,000 | Có 8,418 dòng dư nợ âm.                   |
| `AMT_CREDIT_SUM_OVERDUE` |             0 |   3,756,681 | Không có giá trị âm, có 4,158 dòng dương. |

**Phương án xử lý tại giai đoạn khám phá:**

- Giữ nguyên số dư nợ gốc.
- Tạo cờ `is_negative_debt` để đánh dấu dư nợ âm.
- Tạo thêm chỉ tiêu `amt_debt_nonneg` phục vụ phân tích nghĩa vụ nợ không âm.
- Giá trị dư nợ âm được quy về 0 trong chỉ tiêu dẫn xuất, không sửa giá trị gốc.
- Giá trị NULL của dư nợ vẫn được giữ nguyên.
- Giữ nguyên số tiền quá hạn.
- Tạo cờ `has_overdue` để đánh dấu khoản vay có số tiền quá hạn lớn hơn 0.
- Không tự động xóa giá trị ngoại lệ.
- Chỉ tiêu dư nợ không âm là quy ước phân tích, không phải số liệu dư nợ thực tế đã được xác nhận lại.

#### 4.1.6. Kiểm chứng dư nợ âm

```sql
SELECT
    CREDIT_ACTIVE,
    COUNT(*) AS negative_debt_count,
    MIN(TRY_CAST(AMT_CREDIT_SUM_DEBT AS FLOAT)) AS min_debt,
    MAX(TRY_CAST(AMT_CREDIT_SUM_DEBT AS FLOAT)) AS max_debt
FROM stg.bureau
WHERE TRY_CAST(AMT_CREDIT_SUM_DEBT AS FLOAT) < 0
GROUP BY CREDIT_ACTIVE
ORDER BY negative_debt_count DESC;
```

**Kết quả theo trạng thái khoản vay:**

| CREDIT_ACTIVE | Số dòng dư nợ âm |      Min debt | Max debt |
| :------------ | ---------------: | ------------: | -------: |
| Active        |            6,222 | -4,705,600.32 |   -0.045 |
| Closed        |            2,196 |  -455,190.525 |   -0.045 |
| **Tổng cộng** |        **8,418** |               |          |

**Kiểm tra theo loại khoản vay:**

```sql
SELECT
    CREDIT_TYPE,
    COUNT(*) AS negative_debt_count
FROM stg.bureau
WHERE TRY_CAST(AMT_CREDIT_SUM_DEBT AS FLOAT) < 0
GROUP BY CREDIT_TYPE
ORDER BY negative_debt_count DESC;
```

| CREDIT_TYPE   | Số dòng dư nợ âm |
| :------------ | ---------------: |
| Credit card   |            8,418 |
| **Tổng cộng** |        **8,418** |

**Nhận xét:**

- Toàn bộ 8,418 dòng dư nợ âm đều thuộc nhóm Credit card.
- Trong đó có 6,222 bản ghi Active và 2,196 bản ghi Closed.
- Dư nợ âm có thể liên quan đến số dư có hoặc khoản thanh toán thừa trên thẻ tín dụng.
- Chưa đủ căn cứ để khẳng định nguyên nhân chính xác của tất cả các giá trị âm.
- Giữ dữ liệu gốc và tạo cờ đánh dấu thay vì sửa hoặc xóa trực tiếp.

#### 4.1.7. Kiểm chứng DAYS_ENDDATE_FACT theo trạng thái khoản vay

```sql
SELECT
    CREDIT_ACTIVE,
    COUNT(*) AS total_rows,
    SUM(
        CASE WHEN DAYS_ENDDATE_FACT IS NULL
               OR DAYS_ENDDATE_FACT = ''
             THEN 1 ELSE 0
        END
    ) AS null_count
FROM stg.bureau
GROUP BY CREDIT_ACTIVE;
```

**Kết quả kiểm chứng:**

| CREDIT_ACTIVE |  Tổng số dòng | Số dòng thiếu | Tỷ lệ thiếu (%) |
| :------------ | ------------: | ------------: | --------------: |
| Active        |       630,607 |       628,638 |           99.69 |
| Bad debt      |            21 |            11 |           52.38 |
| Closed        |     1,079,273 |           125 |            0.01 |
| Sold          |         6,527 |         4,879 |           74.75 |
| **Tổng cộng** | **1,716,428** |   **633,653** |       **36.92** |

**Nhận xét:**

- 99.69% khoản vay Active không có ngày kết thúc thực tế.
- Khoản vay Closed gần như đều có ngày kết thúc thực tế.
- Dữ liệu thiếu có mối liên hệ rõ ràng với trạng thái khoản vay.
- Có 125 bản ghi Closed thiếu ngày kết thúc thực tế.
- Có 1,969 bản ghi Active có thông tin ngày kết thúc thực tế.
- Những trường hợp này có thể được kiểm tra thêm.

**Phương án xử lý tại giai đoạn khám phá:**

- Giữ nguyên NULL.
- Chuẩn hóa kiểu dữ liệu.
- Không điền bằng trung bình, trung vị hoặc số 0 vì có thể làm sai ý nghĩa nghiệp vụ.

#### 4.1.8. Kiểm tra khóa và tính toàn vẹn dữ liệu

| Cột            | Kết quả kiểm tra                                   | Phương án xử lý tại giai đoạn khám phá                         |
| :------------- | :------------------------------------------------- | :------------------------------------------------------------- |
| `SK_ID_BUREAU` | Không có NULL, không trùng lặp (`bureau_dup = 0`). | Chuyển kiểu INT và thiết lập PRIMARY KEY.                      |
| `SK_ID_CURR`   | Không có NULL. Có thể xuất hiện nhiều lần.         | Chuyển kiểu INT, dùng làm khóa liên kết với application_train. |

**Kiểm chứng phạm vi khách hàng:**

- Có 305,811 khách hàng duy nhất trong bureau.
- Có 263,491 khách hàng xuất hiện trong application_train.
- Có 42,320 khách hàng không thuộc application_train.
- Có 44,020 khách hàng trong application_train không có bản ghi tương ứng trong bureau.

Không thiết lập FOREIGN KEY trực tiếp từ toàn bộ bảng bureau đến application_train.

#### 4.1.9. Tổng hợp phương pháp làm sạch

| Phương pháp            | Áp dụng                                                                |
| :--------------------- | :--------------------------------------------------------------------- |
| Data Type Conversion   | Chuẩn hóa các cột mã, số tiền và thời gian.                            |
| Empty String Handling  | Kết hợp NULLIF và TRY_CAST đối với các cột số dạng văn bản.            |
| Missing Value Handling | Giữ NULL ở các cột có ý nghĩa nghiệp vụ.                               |
| Feature Selection      | Không đưa AMT_ANNUITY vào bảng phân tích chính trong phạm vi hiện tại. |
| Outlier Flagging       | Tạo cờ `is_negative_debt`.                                             |
| Feature Engineering    | Tạo `has_overdue`, `amt_debt_nonneg` và `is_non_main_currency`.        |
| Data Integrity         | Thiết lập PRIMARY KEY cho SK_ID_BUREAU sau khi kiểm tra dữ liệu.       |
| Currency Handling      | Giữ mã tiền tệ và kiểm soát việc tổng hợp số tiền.                     |
| Data Preservation      | Giữ nguyên toàn bộ số dòng và dữ liệu gốc tại staging.                 |

**Trạng thái:** Đã hoàn thành làm sạch bảng `dbo.bureau` với 1,716,428 dòng và 20 cột. Đã thiết lập Primary Key, Nonclustered Index và kiểm chứng dữ liệu sau làm sạch.

---

### 4.2. Bảng `previous_application`

- Tổng số dòng: **1,670,214**.
- Tổng số cột: **37**.
- Khóa chính của bảng sạch: `sk_id_prev`.

#### 4.2.1. Kiểm tra dữ liệu thiếu

| Cột                         | Số dòng thiếu | Tỷ lệ thiếu (%) | Phương án xử lý tại giai đoạn khám phá                                                        |
| :-------------------------- | ------------: | --------------: | :-------------------------------------------------------------------------------------------- |
| `RATE_INTEREST_PRIMARY`     |     1,664,263 |           99.64 | Không đưa vào bảng phân tích chính.                                                           |
| `RATE_INTEREST_PRIVILEGED`  |     1,664,263 |           99.64 | Không đưa vào bảng phân tích chính.                                                           |
| `RATE_DOWN_PAYMENT`         |       895,844 |           53.64 | Giữ NULL, giữ cột trong bảng sạch.                                                            |
| `AMT_DOWN_PAYMENT`          |       895,844 |           53.64 | Giữ NULL, không mặc định là 0.                                                                |
| `NAME_TYPE_SUITE`           |       820,405 |           49.12 | Không đưa vào bảng sạch trong phạm vi hiện tại.                                               |
| `DAYS_FIRST_DRAWING`        |       673,065 |           40.30 | Không đưa vào bảng phân tích chính do tỷ lệ thiếu dự kiến sau xử lý mã 365243 lên tới 96.25%. |
| `DAYS_FIRST_DUE`            |       673,065 |           40.30 | Giữ NULL và xử lý mã 365243.                                                                  |
| `DAYS_LAST_DUE_1ST_VERSION` |       673,065 |           40.30 | Giữ NULL và xử lý mã 365243.                                                                  |
| `DAYS_LAST_DUE`             |       673,065 |           40.30 | Giữ NULL và xử lý mã 365243.                                                                  |
| `DAYS_TERMINATION`          |       673,065 |           40.30 | Giữ NULL và xử lý mã 365243.                                                                  |
| `NFLAG_INSURED_ON_APPROVAL` |       673,065 |           40.30 | Giữ NULL, giữ cột trong bảng sạch.                                                            |
| `AMT_GOODS_PRICE`           |       385,515 |           23.08 | Giữ NULL.                                                                                     |
| `AMT_ANNUITY`               |       372,235 |           22.29 | Giữ NULL.                                                                                     |
| `CNT_PAYMENT`               |       372,230 |           22.29 | Giữ NULL.                                                                                     |
| `PRODUCT_COMBINATION`       |           346 |            0.02 | Không đưa vào bảng sạch trong phạm vi hiện tại.                                               |
| `AMT_CREDIT`                |             1 |            0.00 | Giữ NULL đối với 1 bản ghi thiếu.                                                             |

**Nhận xét:**

- Có 4 cột thiếu trên 50% dữ liệu trước khi xử lý mã quy ước.
- Trong đó có 2 cột lãi suất thiếu tới 99.64%.
- Có 16 cột chứa NULL hoặc chuỗi rỗng theo kết quả kiểm tra.
- 21 cột còn lại không có dữ liệu thiếu theo tiêu chí kiểm tra.
- Năm cột DAYS\_\* đều có 673,065 dòng thiếu trước khi xử lý mã quy ước.
- Không xóa dữ liệu gốc trong schema stg.

#### 4.2.2. Phân bổ trạng thái hồ sơ vay

| NAME_CONTRACT_STATUS |       Số dòng |
| :------------------- | ------------: |
| Approved             |     1,036,781 |
| Canceled             |       316,319 |
| Refused              |       290,678 |
| Unused offer         |        26,436 |
| **Tổng cộng**        | **1,670,214** |

**Phương án xử lý tại giai đoạn khám phá:**

- Giữ nguyên các trạng thái hồ sơ.
- Sử dụng để phân tích lịch sử phê duyệt, từ chối, hủy và không sử dụng đề nghị vay.
- Không loại bỏ các hồ sơ chưa được phê duyệt vì chúng có giá trị phân tích lịch sử tín dụng.
- Phân biệt hồ sơ vay được phê duyệt với khoản vay thực tế đã được giải ngân.

#### 4.2.3. Kiểm tra XNA và XAP trong NAME_CASH_LOAN_PURPOSE

| Giá trị                  |       Số dòng |
| :----------------------- | ------------: |
| XAP                      |       922,661 |
| XNA                      |       677,918 |
| Các mục đích vay còn lại |        69,635 |
| **Tổng cộng**            | **1,670,214** |

**Phân bổ các mục đích vay ngoài XNA và XAP:**

| Giá trị                          | Số dòng |
| :------------------------------- | ------: |
| Repairs                          |  23,765 |
| Other                            |  15,608 |
| Urgent needs                     |   8,412 |
| Buying a used car                |   2,888 |
| Building a house or an annex     |   2,693 |
| Everyday expenses                |   2,416 |
| Medicine                         |   2,174 |
| Payments on other loans          |   1,931 |
| Education                        |   1,573 |
| Journey                          |   1,239 |
| Purchase of electronic equipment |   1,061 |
| Buying a new car                 |   1,012 |
| Wedding / gift / holiday         |     962 |
| Buying a home                    |     865 |
| Car repairs                      |     797 |
| Furniture                        |     749 |
| Buying a holiday home / land     |     533 |
| Business development             |     426 |
| Gasification / water supply      |     300 |
| Buying a garage                  |     136 |
| Hobby                            |      55 |
| Money for a third person         |      25 |
| Refusal to name the goal         |      15 |

Tổng cộng 23 nhóm mục đích vay được liệt kê là 69,635, khớp với số bản ghi không thuộc XNA và XAP. Đây là kiểm chứng tổng số, không phải đối chiếu từng nhóm với SQL.

**Nhận xét:**

- Cột NAME_CASH_LOAN_PURPOSE không có NULL theo kiểm tra ban đầu.
- Tuy nhiên, có 1,600,579 dòng mang mã XNA hoặc XAP, chiếm khoảng 95.83% tổng số bản ghi.
- Có 69,635 bản ghi không thuộc hai mã XNA và XAP, tính theo tổng số dòng của bảng.
- XNA và XAP có thể mang ý nghĩa nghiệp vụ khác nhau.
- Không có NULL không đồng nghĩa với dữ liệu đầy đủ thông tin.

#### 4.2.4. Kiểm chứng XNA và XAP theo loại hợp đồng

```sql
SELECT
    NAME_CONTRACT_TYPE,
    NAME_CASH_LOAN_PURPOSE,
    COUNT(*) AS n
FROM stg.previous_application
WHERE NAME_CASH_LOAN_PURPOSE IN ('XNA', 'XAP')
GROUP BY
    NAME_CONTRACT_TYPE,
    NAME_CASH_LOAN_PURPOSE
ORDER BY n DESC;
```

**Kết quả kiểm chứng:**

| NAME_CONTRACT_TYPE | NAME_CASH_LOAN_PURPOSE |       Số dòng |
| :----------------- | :--------------------- | ------------: |
| Consumer loans     | XAP                    |       729,151 |
| Cash loans         | XNA                    |       677,918 |
| Revolving loans    | XAP                    |       193,164 |
| XNA                | XAP                    |           346 |
| **Tổng cộng**      |                        | **1,600,579** |

**Nhận xét:**

- Toàn bộ 677,918 dòng XNA thuộc nhóm Cash loans.
- Có 922,661 dòng XAP thuộc các nhóm Consumer loans, Revolving loans và loại hợp đồng XNA.
- Không phát hiện XAP trong nhóm Cash loans ở kết quả kiểm chứng.
- Kết quả phù hợp với cách hiểu XAP là Not Applicable (không áp dụng) và XNA là Not Available (không có thông tin).
- Ý nghĩa chính thức của các mã chưa được xác nhận từ tài liệu nguồn.

**Phương án xử lý tại giai đoạn khám phá:**

| Giá trị gốc                   | Giá trị dự kiến sau xử lý |
| :---------------------------- | :------------------------ |
| XNA                           | NULL                      |
| XAP                           | Not Applicable            |
| Các giá trị mục đích vay khác | Giữ nguyên                |

Việc phân biệt XNA và XAP là quy ước làm sạch dựa trên kết quả kiểm chứng, giúp bảo toàn ý nghĩa nghiệp vụ thay vì chuyển toàn bộ thành NULL.

#### 4.2.5. Kiểm tra NAME_PAYMENT_TYPE

| NAME_PAYMENT_TYPE                         |       Số dòng |
| :---------------------------------------- | ------------: |
| Cash through the bank                     |     1,033,552 |
| XNA                                       |       627,384 |
| Non-cash from your account                |         8,193 |
| Cashless from the account of the employer |         1,085 |
| **Tổng cộng**                             | **1,670,214** |

**Nhận xét:**

- Có 627,384 bản ghi XNA, chiếm khoảng 37.56%.
- Mặc dù tỷ lệ NULL ban đầu bằng 0%, vẫn có nhiều bản ghi mang mã không xác định.

#### 4.2.6. Kiểm chứng NAME_PAYMENT_TYPE theo NAME_CONTRACT_STATUS

**Giả thuyết:** Các bản ghi XNA trong phương thức thanh toán có thể tập trung ở những hồ sơ bị hủy, từ chối hoặc chưa hoàn tất.

```sql
SELECT
    NAME_CONTRACT_STATUS,
    COUNT(*) AS total_rows,
    SUM(
        CASE WHEN NAME_PAYMENT_TYPE = 'XNA'
             THEN 1 ELSE 0
        END
    ) AS xna_count,
    CAST(
        100.0 * SUM(
            CASE WHEN NAME_PAYMENT_TYPE = 'XNA'
                 THEN 1 ELSE 0
            END
        ) / COUNT(*)
        AS DECIMAL(5,1)
    ) AS pct_xna
FROM stg.previous_application
GROUP BY NAME_CONTRACT_STATUS
ORDER BY pct_xna DESC;
```

**Kết quả kiểm chứng:**

| NAME_CONTRACT_STATUS |  Tổng số dòng | Số dòng XNA |  Tỷ lệ XNA |
| :------------------- | ------------: | ----------: | ---------: |
| Canceled             |       316,319 |     313,074 |      99.0% |
| Refused              |       290,678 |     101,989 |      35.1% |
| Approved             |     1,036,781 |     211,807 |      20.4% |
| Unused offer         |        26,436 |         514 |       1.9% |
| **Tổng cộng**        | **1,670,214** | **627,384** | **37.56%** |

**Nhận xét:**

- Nhóm Canceled có tỷ lệ XNA cao nhất, gần 99%.
- Nhóm Refused có tỷ lệ XNA khoảng 35.1%.
- Nhóm Approved vẫn có 211,807 bản ghi XNA mặc dù đã được phê duyệt.
- Nhóm Unused offer có tỷ lệ XNA thấp nhất.
- XNA có mối liên hệ với trạng thái hồ sơ vay.
- Không thể kết luận toàn bộ XNA là dữ liệu không áp dụng do hồ sơ chưa được phê duyệt.

**Phương án xử lý tại giai đoạn khám phá:**

- Giữ lại cột NAME_PAYMENT_TYPE.
- Chuyển XNA thành NULL theo quy ước xử lý mã chưa xác định.
- Tạo cờ `is_payment_type_unknown` để bảo toàn thông tin về các bản ghi mang mã XNA.
- Không loại bỏ bản ghi.
- Không thay thế bằng phương thức thanh toán phổ biến nhất.

#### 4.2.7. Kiểm tra NAME_CLIENT_TYPE

| NAME_CLIENT_TYPE |       Số dòng |
| :--------------- | ------------: |
| Repeater         |     1,231,261 |
| New              |       301,363 |
| Refreshed        |       135,649 |
| XNA              |         1,941 |
| **Tổng cộng**    | **1,670,214** |

**Nhận xét:**

- Nhóm Repeater chiếm tỷ trọng lớn nhất.
- Có 1,941 bản ghi XNA, chiếm khoảng 0.12%.
- Đây là cột có giá trị khi phân tích sự khác biệt giữa khách hàng mới và khách hàng quay lại.

**Phương án xử lý tại giai đoạn khám phá:**

- Giữ lại cột NAME_CLIENT_TYPE.
- Đã chuyển XNA thành NULL theo quy ước làm sạch; ý nghĩa chính thức chưa được xác nhận.
- Không loại bỏ bản ghi.

#### 4.2.8. Kiểm tra mã quy ước 365243 trong các cột DAYS\_\*

| Cột                         | Số dòng chứa 365243 |
| :-------------------------- | ------------------: |
| `DAYS_FIRST_DRAWING`        |             934,444 |
| `DAYS_TERMINATION`          |             225,913 |
| `DAYS_LAST_DUE`             |             211,221 |
| `DAYS_LAST_DUE_1ST_VERSION` |              93,864 |
| `DAYS_FIRST_DUE`            |              40,645 |

**Nhận xét:**

- Mã 365243 xuất hiện trong nhiều cột thời gian.
- Giá trị này tương đương khoảng 1,000 năm, không phù hợp để sử dụng như số ngày thực tế.
- Một bản ghi có thể chứa mã 365243 ở nhiều cột, vì vậy không cộng số lượng trên để suy ra số hồ sơ bị ảnh hưởng.

**Phương án xử lý tại giai đoạn khám phá:**

- Chuẩn hóa kiểu dữ liệu trước khi so sánh.
- Chuyển mã 365243 thành NULL đối với các cột được giữ lại.
- Cân nhắc tạo cờ đánh dấu nếu cần sử dụng trong phân tích.
- Không điền các giá trị thiếu bằng số 0 hoặc trung bình.

#### 4.2.9. Kiểm chứng DAYS_FIRST_DRAWING theo trạng thái hồ sơ

**Kiểm tra giá trị gốc:**

```sql
SELECT TOP 20
    DAYS_FIRST_DRAWING,
    COUNT(*) AS n
FROM stg.previous_application
GROUP BY DAYS_FIRST_DRAWING
ORDER BY n DESC;
```

**Phát hiện:**

| DAYS_FIRST_DRAWING | Số dòng |
| :----------------- | ------: |
| 365243.0           | 934,444 |
| NULL               | 673,065 |

Giá trị thực tế được lưu dưới dạng 365243.0.

Khi so sánh trực tiếp với chuỗi '365243', kết quả kiểm tra trước đó trả về 0 dòng.

Nguyên nhân là sự khác biệt giữa biểu diễn dữ liệu dạng chuỗi và giá trị số.

**Kiểm chứng sau khi ép kiểu dữ liệu:**

```sql
SELECT
    NAME_CONTRACT_STATUS,
    COUNT(*) AS total_rows,
    SUM(
        CASE WHEN DAYS_FIRST_DRAWING IS NULL
               OR DAYS_FIRST_DRAWING = ''
             THEN 1 ELSE 0
        END
    ) AS null_count,
    SUM(
        CASE WHEN TRY_CAST(DAYS_FIRST_DRAWING AS FLOAT) = 365243
             THEN 1 ELSE 0
        END
    ) AS anomaly_count
FROM stg.previous_application
GROUP BY NAME_CONTRACT_STATUS;
```

**Kết quả kiểm chứng:**

| NAME_CONTRACT_STATUS |  Tổng số dòng | Số dòng thiếu | Số dòng chứa 365243 |
| :------------------- | ------------: | ------------: | ------------------: |
| Approved             |     1,036,781 |        39,632 |             934,444 |
| Canceled             |       316,319 |       316,319 |                   0 |
| Refused              |       290,678 |       290,678 |                   0 |
| Unused offer         |        26,436 |        26,436 |                   0 |
| **Tổng cộng**        | **1,670,214** |   **673,065** |         **934,444** |

**Nhận xét:**

- Toàn bộ 934,444 dòng chứa mã 365243 thuộc nhóm Approved.
- 100% hồ sơ Canceled, Refused và Unused offer không có thông tin ngày giải ngân đầu tiên.
- Nhóm Approved có 39,632 dòng thiếu và 934,444 dòng chứa mã quy ước.
- Dữ liệu thiếu có liên quan rõ ràng đến trạng thái hồ sơ.
- Chưa xác nhận được ý nghĩa nghiệp vụ cụ thể của mã 365243 trong các hồ sơ Approved.
- Cần chuẩn hóa kiểu dữ liệu trước khi so sánh và xử lý các giá trị đặc biệt.

#### 4.2.10. Tỷ lệ dữ liệu thiếu dự kiến sau xử lý mã 365243

| Cột                         | Thiếu ban đầu | Số dòng chứa 365243 | NULL dự kiến sau xử lý | Tỷ lệ thiếu dự kiến (%) |
| :-------------------------- | ------------: | ------------------: | ---------------------: | ----------------------: |
| `DAYS_FIRST_DRAWING`        |       673,065 |             934,444 |              1,607,509 |                   96.25 |
| `DAYS_TERMINATION`          |       673,065 |             225,913 |                898,978 |                   53.82 |
| `DAYS_LAST_DUE`             |       673,065 |             211,221 |                884,286 |                   52.94 |
| `DAYS_LAST_DUE_1ST_VERSION` |       673,065 |              93,864 |                766,929 |                   45.92 |
| `DAYS_FIRST_DUE`            |       673,065 |              40,645 |                713,710 |                   42.73 |

**Lưu ý:** Bảng trên là dự kiến tại thời điểm khám phá. Kết quả thực tế của bốn cột được giữ lại đã khớp dự kiến (xem mục 5.5.4). DAYS_FIRST_DRAWING không được đưa vào bảng sạch.

**Phương án xử lý tại giai đoạn khám phá:**

| Cột                         | Phương pháp xử lý                                                                                |
| :-------------------------- | :----------------------------------------------------------------------------------------------- |
| `DAYS_FIRST_DRAWING`        | Không đưa vào bảng phân tích chính trong phạm vi hiện tại do tỷ lệ thiếu dự kiến lên tới 96.25%. |
| `DAYS_TERMINATION`          | Giữ lại để phân tích thời điểm kết thúc khoản vay. Chuyển mã 365243 thành NULL.                  |
| `DAYS_LAST_DUE`             | Giữ lại, chuyển mã 365243 thành NULL.                                                            |
| `DAYS_LAST_DUE_1ST_VERSION` | Giữ lại và chuyển mã 365243 thành NULL.                                                          |
| `DAYS_FIRST_DUE`            | Giữ lại, chuyển mã 365243 thành NULL.                                                            |

**Cú pháp xử lý dự kiến:**

```sql
NULLIF(
    TRY_CAST(NULLIF(DAYS_FIRST_DUE, '') AS FLOAT),
    365243
) AS days_first_due
```

Cách xử lý này bao gồm:

- Chuyển chuỗi rỗng thành NULL.
- Chuẩn hóa dữ liệu sang kiểu số.
- Chuyển mã quy ước 365243 thành NULL.
- Giữ nguyên các giá trị số còn lại.

#### 4.2.11. Kiểm tra khóa và tính toàn vẹn dữ liệu

| Cột          | Kết quả kiểm tra                                 | Phương án xử lý tại giai đoạn khám phá     |
| :----------- | :----------------------------------------------- | :----------------------------------------- |
| `SK_ID_PREV` | Không có NULL, không trùng lặp (`prev_dup = 0`). | Chuyển kiểu INT, thiết lập PRIMARY KEY.    |
| `SK_ID_CURR` | Không có NULL. Có thể xuất hiện nhiều lần.       | Chuyển kiểu INT và dùng làm khóa liên kết. |

**Kiểm chứng phạm vi khách hàng:**

- Có 338,857 khách hàng duy nhất trong previous_application.
- Có 291,057 khách hàng xuất hiện trong application_train.
- Có 47,800 khách hàng không thuộc application_train.
- Có 16,454 khách hàng trong application_train không có bản ghi tương ứng trong previous_application.

Không thiết lập FOREIGN KEY trực tiếp từ toàn bộ bảng previous_application đến application_train.

#### 4.2.12. Tổng hợp phương pháp làm sạch

| Phương pháp                | Áp dụng                                                                                       |
| :------------------------- | :-------------------------------------------------------------------------------------------- |
| Data Type Conversion       | Chuẩn hóa kiểu dữ liệu các cột số, mã và thời gian.                                           |
| Empty String Handling      | Kết hợp NULLIF và TRY_CAST đối với các cột số dạng văn bản.                                   |
| Missing Value Handling     | Giữ NULL đối với dữ liệu thiếu có ý nghĩa nghiệp vụ.                                          |
| Feature Selection          | Loại khỏi bảng phân tích chính hai cột lãi suất thiếu 99.64% và DAYS_FIRST_DRAWING.           |
| Sentinel Value Handling    | Chuyển mã 365243 thành NULL sau khi ép kiểu số.                                               |
| Categorical Value Handling | Phân biệt XNA và XAP theo ngữ cảnh nghiệp vụ.                                                 |
| Feature Engineering        | Tạo 7 biến dẫn xuất, gồm `is_payment_type_unknown` và 6 biến tại SELECT cuối (xem mục 5.5.5). |
| Data Integrity             | Thiết lập PRIMARY KEY cho SK_ID_PREV sau khi kiểm tra dữ liệu.                                |
| Data Preservation          | Giữ nguyên toàn bộ số dòng và dữ liệu gốc tại staging.                                        |

**Trạng thái:** Đã hoàn thành làm sạch bảng `dbo.previous_application` với 1,670,214 dòng và 30 cột; đã thiết lập Primary Key, Nonclustered Index và kiểm chứng trong phạm vi hiện tại. Chưa kiểm tra XNA/XAP ở toàn bộ các cột phân loại. Các kiểm tra bổ sung tại mục 5.10 đang chờ thực hiện.

---

## 5. Kết quả sau làm sạch dữ liệu

Sau quá trình khám phá, kiểm chứng và làm sạch dữ liệu, ba bảng dữ liệu sạch đã được tạo trong schema `dbo` thông qua script `sql/03_clean.sql`.

Toàn bộ dữ liệu gốc trong schema `stg` được giữ nguyên.

### 5.1. Kết quả sau làm sạch `application_train`

| Chỉ tiêu                               | Trước (stg) |   Sau (dbo) | Ghi chú                                                                                        |
| :------------------------------------- | ----------: | ----------: | :--------------------------------------------------------------------------------------------- |
| Số dòng                                |     307,511 |     307,511 | Khớp hoàn toàn. Không loại bỏ bản ghi khách hàng.                                              |
| Số cột                                 |         122 |          27 | Lựa chọn 23 cột gốc, giữ lại trực tiếp 21 cột và tạo 6 biến dẫn xuất.                          |
| `DAYS_EMPLOYED = 365243`               |      55,374 |           0 | Toàn bộ 55,374 dòng được chuyển years_employed thành NULL và đánh dấu is_employed_anomaly = 1. |
| `ORGANIZATION_TYPE = 'XNA'`            |      55,374 |           0 | Chuyển sang NULL tại cột organization_type.                                                    |
| `CODE_GENDER = 'XNA'`                  |           4 |           0 | Chuyển sang NULL tại cột gender.                                                               |
| Khoảng giá trị `age_years`             |           - | 20.5 – 69.1 | Hợp lệ trong khoảng kỳ vọng.                                                                   |
| Khoảng giá trị `years_employed`        |           - |  0.0 – 49.0 | Không còn mã thời gian làm việc tương đương khoảng 1,000 năm.                                  |
| Số lỗi ép kiểu tại 3 cột được kiểm tra |           - |           0 | income_fail = 0, credit_fail = 0, birth_fail = 0.                                              |
| Số dòng gắn cờ `is_income_outlier = 1` |           - |       3,014 | Hồ sơ có amt_income > 472500.                                                                  |

**Trạng thái:** Đã tạo bảng sạch `dbo.application_train` và hoàn thành các kiểm tra chất lượng dữ liệu trong phạm vi hiện tại.

### 5.2. Kiểm tra cấu trúc bảng sạch `application_train`

- Lựa chọn 23 cột từ bảng dữ liệu gốc.
- Giữ lại trực tiếp 21 cột sau khi chuẩn hóa.
- Hai cột DAYS_BIRTH và DAYS_EMPLOYED được sử dụng để tạo biến dẫn xuất.
- Tạo thêm 6 biến dẫn xuất phục vụ phân tích.
- Tổng số cột đầu ra là 27.
- Cột sk_id_curr được thiết lập INT NOT NULL và PRIMARY KEY trong script làm sạch.

**Các biến dẫn xuất đã tạo:**

| Biến mới               | Công thức / Quy tắc                                | Ý nghĩa                                    |
| :--------------------- | :------------------------------------------------- | :----------------------------------------- |
| `age_years`            | -DAYS_BIRTH / 365.25                               | Tuổi khách hàng.                           |
| `years_employed`       | -DAYS_EMPLOYED / 365.25, loại trừ mã 365243.       | Số năm làm việc.                           |
| `is_employed_anomaly`  | 1 nếu DAYS_EMPLOYED = 365243, ngược lại bằng 0.    | Đánh dấu mã thời gian làm việc bất thường. |
| `is_income_outlier`    | 1 nếu AMT_INCOME_TOTAL > 472500, ngược lại bằng 0. | Đánh dấu thu nhập vượt ngưỡng P99.         |
| `credit_income_ratio`  | amt_credit / NULLIF(amt_income, 0)                 | Tỷ lệ khoản vay trên thu nhập.             |
| `annuity_income_ratio` | amt_annuity / NULLIF(amt_income, 0)                | Tỷ lệ khoản trả nợ trên thu nhập.          |

### 5.3. Đánh giá kết quả làm sạch `application_train`

- Không mất bản ghi khách hàng sau khi làm sạch.
- Các mã bất thường được xử lý hoặc đánh dấu.
- Thu nhập ngoại lệ được giữ nguyên để bảo toàn dữ liệu.
- Các biến tuổi, số năm làm việc và tỷ lệ tài chính được tạo theo thiết kế.
- Số lượng cột thực tế khớp với script làm sạch.
- Ba cột được kiểm tra không phát sinh lỗi ép kiểu.
- Đã kiểm chứng mối liên hệ giữa OWN_CAR_AGE và FLAG_OWN_CAR.
- Không phát hiện chuỗi rỗng tại bốn cột số được kiểm tra.
- Đã kiểm chứng phạm vi mã khách hàng giữa ba bảng.
- Giữ nguyên các giá trị NULL có ý nghĩa nghiệp vụ.
- Không loại bỏ khách hàng chỉ vì thiếu dữ liệu lịch sử tín dụng.
- Không sửa hoặc xóa dữ liệu gốc trong schema stg.
- Cần tiếp tục kiểm tra tính hợp lệ của TARGET, các cột số tiền và các cột chưa được kiểm tra đầy đủ.

**Kết luận:** Bảng `dbo.application_train` hiện có 307,511 dòng và 27 cột, đạt các tiêu chí kiểm chứng trong phạm vi hiện tại và có thể sử dụng làm bảng phân tích chính trong giai đoạn tiếp theo.

---

### 5.4. Kết quả sau làm sạch `bureau`

**Trạng thái:** Đã tạo bảng sạch `dbo.bureau` và hoàn thành các kiểm tra cấu trúc, khóa, dữ liệu thiếu và biến dẫn xuất.

#### 5.4.1. Kiểm tra cấu trúc và tính toàn vẹn dữ liệu

| Chỉ tiêu                        | Trước (stg) | Sau (dbo) | Ghi chú                                   |
| :------------------------------ | ----------: | --------: | :---------------------------------------- |
| Số dòng                         |   1,716,428 | 1,716,428 | Không loại bỏ bản ghi.                    |
| Số cột                          |          17 |        20 | Giữ 16 cột gốc, tạo thêm 4 biến dẫn xuất. |
| Số mã bản ghi tín dụng duy nhất |   1,716,428 | 1,716,428 | Không thay đổi.                           |
| Số khách hàng duy nhất          |     305,811 |   305,811 | Không thay đổi.                           |
| Số khóa chính trùng lặp         |           0 |         0 | Đảm bảo tính duy nhất.                    |
| Số dòng thiếu SK_ID_BUREAU      |           0 |         0 | Đã thiết lập NOT NULL.                    |
| Số dòng thiếu SK_ID_CURR        |           0 |         0 | Đã thiết lập NOT NULL.                    |

**Phương pháp xử lý:**

- Giữ lại 16 trên tổng số 17 cột dữ liệu gốc.
- Không đưa AMT_ANNUITY vào bảng sạch trong phạm vi phân tích hiện tại do tỷ lệ thiếu cao.
- Giữ lại DAYS_CREDIT_UPDATE để phục vụ phân tích mức độ cập nhật của thông tin tín dụng.
- Chuẩn hóa tên cột theo snake_case.
- Sử dụng CTE để chuẩn hóa dữ liệu trước khi tạo biến dẫn xuất.
- Sử dụng NULLIF kết hợp TRY_CAST đối với các cột số dạng văn bản.
- Sử dụng SELECT INTO để tạo bảng vật lý dbo.bureau.
- Giữ nguyên toàn bộ dữ liệu gốc trong stg.bureau.

#### 5.4.2. Chuẩn hóa kiểu dữ liệu

| Nhóm cột                                 | Kiểu dữ liệu sau làm sạch |
| :--------------------------------------- | :------------------------ |
| Mã khách hàng và mã bản ghi tín dụng     | INT                       |
| Trạng thái, loại khoản vay và mã tiền tệ | Văn bản                   |
| DAYS_CREDIT                              | INT                       |
| CREDIT_DAY_OVERDUE                       | INT                       |
| DAYS_CREDIT_ENDDATE                      | FLOAT                     |
| DAYS_ENDDATE_FACT                        | FLOAT                     |
| CNT_CREDIT_PROLONG                       | INT                       |
| DAYS_CREDIT_UPDATE                       | INT                       |
| Các cột số tiền                          | DECIMAL(18,3)             |
| Các biến đánh dấu                        | INT                       |

Các cột số tiền được chuyển sang DECIMAL(18,3) để giữ được ba chữ số thập phân, bao gồm các giá trị như -0.045 và -455190.525 đã phát hiện trong quá trình khám phá dữ liệu.

Cần lưu ý rằng việc ép kiểu DECIMAL(18,3) có thể làm tròn các giá trị có nhiều hơn ba chữ số thập phân.

#### 5.4.3. Tạo biến dẫn xuất

| Biến mới               | Quy tắc xử lý                                                                        | Ý nghĩa                                                   |
| :--------------------- | :----------------------------------------------------------------------------------- | :-------------------------------------------------------- |
| `is_negative_debt`     | 1 nếu dư nợ âm, 0 nếu dư nợ không âm, NULL nếu thiếu dư nợ.                          | Đánh dấu các bản ghi có dư nợ âm.                         |
| `has_overdue`          | 1 nếu số tiền quá hạn lớn hơn 0, 0 nếu không dương, NULL nếu thiếu thông tin.        | Đánh dấu bản ghi có số tiền quá hạn.                      |
| `is_non_main_currency` | 1 nếu mã tiền tệ khác currency 1, 0 nếu là currency 1, NULL nếu thiếu thông tin.     | Hỗ trợ kiểm soát việc tổng hợp số tiền theo loại tiền tệ. |
| `amt_debt_nonneg`      | Chuyển dư nợ âm thành 0 trong cột dẫn xuất, giữ nguyên các giá trị không âm và NULL. | Phục vụ phân tích nghĩa vụ nợ không âm.                   |

**Kết quả kiểm chứng:**

| Chỉ tiêu                 | Kỳ vọng | Thực tế |
| :----------------------- | ------: | ------: |
| is_negative_debt = 1     |   8,418 |   8,418 |
| has_overdue = 1          |   4,158 |   4,158 |
| is_non_main_currency = 1 |   1,408 |   1,408 |
| amt_debt_nonneg < 0      |       0 |       0 |
| amt_debt_nonneg IS NULL  | 257,669 | 257,669 |

**Nhận xét:**

- Số lượng bản ghi được đánh dấu khớp với kết quả khám phá dữ liệu ban đầu.
- Toàn bộ 8,418 bản ghi dư nợ âm được nhận diện bằng is_negative_debt.
- Có 4,158 bản ghi có số tiền quá hạn dương.
- Có 1,408 bản ghi thuộc các mã tiền tệ khác currency 1.
- Không còn giá trị âm trong cột dẫn xuất amt_debt_nonneg.
- Toàn bộ 257,669 giá trị NULL của dư nợ được bảo toàn về số lượng trong cột dẫn xuất.
- Dư nợ âm vẫn được giữ trong cột amt_credit_sum_debt sau khi chuẩn hóa kiểu dữ liệu.
- Không diễn giải amt_debt_nonneg là số dư nợ thực tế đã được xác nhận lại.

#### 5.4.4. Kiểm tra dữ liệu thiếu sau làm sạch

| Cột                    | Số dòng thiếu trước | Số dòng thiếu sau | Chênh lệch |
| :--------------------- | ------------------: | ----------------: | ---------: |
| amt_credit_sum         |                  13 |                13 |          0 |
| amt_credit_sum_debt    |             257,669 |           257,669 |          0 |
| amt_credit_max_overdue |           1,124,488 |         1,124,488 |          0 |
| amt_credit_sum_limit   |             591,780 |           591,780 |          0 |
| days_credit_enddate    |             105,553 |           105,553 |          0 |
| days_enddate_fact      |             633,653 |           633,653 |          0 |

**Nhận xét:**

- Không tăng số lượng NULL tại sáu cột được kiểm tra sau khi chuẩn hóa kiểu dữ liệu.
- Không thay thế dữ liệu thiếu bằng số 0, Mean hoặc Median trong các cột được kiểm tra.
- Dữ liệu thiếu được giữ nguyên nhằm bảo toàn ý nghĩa nghiệp vụ.
- Kết quả kiểm tra số lượng NULL chưa thay thế cho việc đối chiếu giá trị chi tiết và độ chính xác số học.

#### 5.4.5. Thiết lập Primary Key và Index

| Tên                  | Loại                  | Cột          |
| :------------------- | :-------------------- | :----------- |
| PK_bureau            | Clustered Primary Key | sk_id_bureau |
| IX_bureau_sk_id_curr | Nonclustered Index    | sk_id_curr   |

**Phương pháp thực hiện:**

- Thiết lập sk_id_bureau là INT NOT NULL.
- Thiết lập sk_id_curr là INT NOT NULL.
- Tạo PRIMARY KEY CLUSTERED trên sk_id_bureau.
- Tạo NONCLUSTERED INDEX trên sk_id_curr.
- Kiểm tra sự tồn tại của Primary Key và Index bằng EXEC sp_helpindex.
- Không thiết lập FOREIGN KEY trực tiếp đến application_train do có 42,320 khách hàng ngoài tập train.

```sql
EXEC sp_helpindex 'dbo.bureau';
```

Index trên sk_id_curr được tạo nhằm hỗ trợ các truy vấn tìm kiếm, tổng hợp và liên kết dữ liệu theo khách hàng.

#### 5.4.6. Đánh giá kết quả làm sạch bureau

- Bảo toàn 100% số dòng dữ liệu gốc.
- Bảo toàn số lượng khách hàng và bản ghi tín dụng duy nhất.
- Không phát sinh khóa chính trùng lặp.
- Hoàn thành chuẩn hóa cấu trúc dữ liệu.
- Tạo thành công 4 biến dẫn xuất.
- Không tăng số lượng NULL tại các cột được kiểm tra.
- Thiết lập thành công Primary Key và Nonclustered Index.
- Không sửa hoặc xóa dữ liệu gốc trong schema stg.
- Đã đạt các tiêu chí kiểm chứng trong phạm vi hiện tại.

**Kết luận:** Bảng `dbo.bureau` hiện có 1,716,428 dòng và 20 cột, sẵn sàng cho bước tổng hợp dữ liệu theo khách hàng.

---

### 5.5. Kết quả sau làm sạch `previous_application`

**Trạng thái:** Đã hoàn thành làm sạch, tạo bảng vật lý và kiểm chứng dữ liệu trong phạm vi hiện tại.

#### 5.5.1. Kiểm tra cấu trúc và tính toàn vẹn dữ liệu

| Chỉ tiêu                 | Trước (stg) | Sau (dbo) | Ghi chú                                   |
| :----------------------- | ----------: | --------: | :---------------------------------------- |
| Số dòng                  |   1,670,214 | 1,670,214 | Không loại bỏ bản ghi.                    |
| Số cột                   |          37 |        30 | Giữ 23 cột gốc, tạo thêm 7 biến dẫn xuất. |
| Số mã hồ sơ vay duy nhất |   1,670,214 | 1,670,214 | Không thay đổi.                           |
| Số khách hàng duy nhất   |     338,857 |   338,857 | Không thay đổi.                           |
| Số khóa chính trùng lặp  |           0 |         0 | Đảm bảo tính duy nhất.                    |
| Số dòng thiếu SK_ID_PREV |           0 |         0 | Đã thiết lập NOT NULL.                    |
| Số dòng thiếu SK_ID_CURR |           0 |         0 | Đã thiết lập NOT NULL.                    |

**Phương pháp thực hiện:**

- Giữ lại 23 trên tổng số 37 cột dữ liệu gốc.
- Không đưa 14 cột còn lại vào bảng sạch trong phạm vi phân tích hiện tại.
- Tạo thêm 7 biến dẫn xuất.
- Chuẩn hóa tên cột theo snake_case.
- Sử dụng hai CTE cleaned và processed để phân tách các công đoạn xử lý.
- CTE cleaned thực hiện lựa chọn cột, chuẩn hóa kiểu dữ liệu và xử lý chuỗi rỗng.
- CTE processed thực hiện xử lý XNA, XAP, mã 365243 và tạo cờ đánh dấu phương thức thanh toán XNA.
- Tạo thêm sáu biến dẫn xuất tại câu lệnh SELECT cuối cùng.
- Sử dụng SELECT INTO để tạo bảng dbo.previous_application.
- Bảo toàn toàn bộ số dòng dữ liệu.
- Không sửa hoặc xóa dữ liệu gốc trong schema stg.

#### 5.5.2. Chuẩn hóa kiểu dữ liệu

| Nhóm cột                                         | Kiểu dữ liệu  |
| :----------------------------------------------- | :------------ |
| Mã hồ sơ và mã khách hàng                        | INT           |
| Các cột số tiền                                  | DECIMAL(18,3) |
| RATE_DOWN_PAYMENT                                | FLOAT         |
| DAYS_DECISION                                    | INT           |
| CNT_PAYMENT                                      | FLOAT         |
| Bốn cột DAYS\_\* được giữ lại và xử lý mã 365243 | FLOAT         |
| NFLAG_INSURED_ON_APPROVAL                        | FLOAT         |
| Các cột phân loại                                | Văn bản       |
| Các biến đánh dấu                                | INT           |
| credit_application_ratio                         | DECIMAL(18,6) |

**Phương pháp xử lý:**

- Sử dụng NULLIF để chuyển chuỗi rỗng thành NULL.
- Sử dụng TRY_CAST để chuẩn hóa kiểu dữ liệu.
- Sử dụng DECIMAL(18,3) cho các cột số tiền để giữ ba chữ số thập phân.
- Sử dụng FLOAT cho các cột số có dữ liệu nguồn dạng chuỗi thập phân.
- Sử dụng DECIMAL(18,6) cho tỷ lệ số tiền tín dụng trên số tiền đề nghị.
- Không thay thế dữ liệu thiếu bằng số 0.

**Lưu ý:** DECIMAL(18,3) có thể làm tròn các giá trị có nhiều hơn ba chữ số thập phân. Các kiểm tra hiện tại chưa đối chiếu độ chính xác số học trên từng bản ghi.

#### 5.5.3. Kết quả xử lý XNA và XAP

| Chỉ tiêu                               | Trước xử lý | Sau xử lý |
| :------------------------------------- | ----------: | --------: |
| XNA trong cash_loan_purpose            |     677,918 |         0 |
| XAP trong cash_loan_purpose            |     922,661 |         0 |
| Not Applicable trong cash_loan_purpose |           0 |   922,661 |
| XNA trong payment_type                 |     627,384 |         0 |
| XNA trong client_type                  |       1,941 |         0 |

**Phương pháp xử lý:**

- Chuyển XNA trong cash_loan_purpose thành NULL.
- Chuyển XAP trong cash_loan_purpose thành Not Applicable.
- Chuyển XNA trong payment_type thành NULL.
- Chuyển XNA trong client_type thành NULL.
- Tạo cờ is_payment_type_unknown để bảo toàn thông tin về các bản ghi có payment_type gốc bằng XNA.
- Giữ nguyên các mã đặc biệt trong những cột chưa được kiểm chứng đầy đủ, bao gồm reject_reason, contract_type và yield_group.
- Không loại bỏ bản ghi chứa XNA hoặc XAP.
- Không thay thế bằng nhóm giá trị phổ biến nhất.

Việc chuyển đổi XNA và XAP được thực hiện theo quy ước làm sạch dựa trên kết quả kiểm chứng nghiệp vụ. Ý nghĩa chính thức của các mã chưa được xác nhận từ tài liệu nguồn.

#### 5.5.4. Kết quả xử lý mã quy ước 365243

| Cột                       | NULL trước | Số mã 365243 | NULL sau | Mã 365243 còn lại |
| :------------------------ | ---------: | -----------: | -------: | ----------------: |
| days_first_due            |    673,065 |       40,645 |  713,710 |                 0 |
| days_last_due_1st_version |    673,065 |       93,864 |  766,929 |                 0 |
| days_last_due             |    673,065 |      211,221 |  884,286 |                 0 |
| days_termination          |    673,065 |      225,913 |  898,978 |                 0 |

**Nhận xét:**

- Toàn bộ mã 365243 trong bốn cột ngày được giữ lại đã được chuyển thành NULL.
- Số lượng NULL tăng thêm khớp với số mã quy ước đã phát hiện.
- Không phát hiện mã 365243 còn tồn tại trong bốn cột sau làm sạch.
- Không điền NULL bằng số 0, Mean hoặc Median.
- Không đưa DAYS_FIRST_DRAWING vào bảng sạch vì tỷ lệ thiếu dự kiến sau xử lý lên tới 96.25%.

#### 5.5.5. Tạo biến dẫn xuất

| Biến mới                   | Quy tắc xử lý                                                            | Ý nghĩa                                         |
| :------------------------- | :----------------------------------------------------------------------- | :---------------------------------------------- |
| `is_payment_type_unknown`  | 1 nếu payment_type gốc là XNA, ngược lại bằng 0.                         | Đánh dấu mã phương thức thanh toán XNA.         |
| `is_approved`              | 1 nếu contract_status = Approved, ngược lại bằng 0.                      | Đánh dấu hồ sơ được phê duyệt.                  |
| `is_refused`               | 1 nếu contract_status = Refused, ngược lại bằng 0.                       | Đánh dấu hồ sơ bị từ chối.                      |
| `is_canceled`              | 1 nếu contract_status = Canceled, ngược lại bằng 0.                      | Đánh dấu hồ sơ bị hủy.                          |
| `is_unused_offer`          | 1 nếu contract_status = Unused offer, ngược lại bằng 0.                  | Đánh dấu đề nghị vay không được sử dụng.        |
| `credit_application_ratio` | amt_credit / amt_application khi amt_application > 0, ngược lại là NULL. | Tỷ lệ số tiền tín dụng trên số tiền đề nghị.    |
| `credit_application_diff`  | amt_credit - amt_application.                                            | Chênh lệch số tiền tín dụng và số tiền đề nghị. |

**Kết quả kiểm chứng các biến đánh dấu:**

| Chỉ tiêu                         |   Kỳ vọng |   Thực tế |
| :------------------------------- | --------: | --------: |
| is_approved = 1                  | 1,036,781 | 1,036,781 |
| is_refused = 1                   |   290,678 |   290,678 |
| is_canceled = 1                  |   316,319 |   316,319 |
| is_unused_offer = 1              |    26,436 |    26,436 |
| is_payment_type_unknown = 1      |   627,384 |   627,384 |
| Tổng số lượt đánh dấu trạng thái | 1,670,214 | 1,670,214 |

**Nhận xét:**

- Số lượng bản ghi của từng trạng thái khớp với dữ liệu gốc.
- Tổng số lượt đánh dấu bốn trạng thái hồ sơ bằng tổng số dòng dữ liệu.
- Có 627,384 bản ghi được đánh dấu phương thức thanh toán XNA.
- Các biến đánh dấu giúp đơn giản hóa quá trình tổng hợp dữ liệu theo khách hàng.
- Có thể sử dụng SUM trên các biến trạng thái để đếm số hồ sơ tương ứng.
- Hồ sơ được phê duyệt không đồng nghĩa với khoản vay đã được giải ngân.

#### 5.5.6. Kiểm chứng các biến tài chính

| Chỉ tiêu                 | Kết quả thực tế |
| :----------------------- | --------------: |
| min_ratio                |        0.000000 |
| max_ratio                |       20.000000 |
| avg_ratio                |        1.030233 |
| null_ratio               |         392,402 |
| non_positive_application |         392,402 |
| invalid_ratio            |               0 |
| min_diff                 |  -3,020,449.500 |
| max_diff                 |   1,350,000.000 |
| avg_diff                 |   20,880.055940 |
| null_diff                |               1 |

**Nhận xét:**

- Không có trường hợp tính tỷ lệ khi số tiền đề nghị nhỏ hơn hoặc bằng 0.
- Có 392,402 hồ sơ không tính được tỷ lệ, chiếm khoảng 23.49% tổng số bản ghi.
- Số hồ sơ không tính được tỷ lệ bằng số hồ sơ có amt_application nhỏ hơn hoặc bằng 0.
- Có 1,277,812 hồ sơ tính được tỷ lệ.
- Trung bình các tỷ lệ tính được là 1.030233, tương đương 103.0233%.
- Đây là trung bình cộng của các tỷ lệ trên từng hồ sơ, không phải tỷ lệ giữa tổng số tiền tín dụng và tổng số tiền đề nghị.
- Tỷ lệ lớn nhất là 20 lần.
- Chỉ có một hồ sơ không tính được chênh lệch số tiền.
- Giá trị chênh lệch âm hoặc dương phản ánh sự khác biệt giữa hai chỉ tiêu số tiền, chưa đủ căn cứ để xác định là lỗi dữ liệu.
- Không diễn giải amt_credit là số tiền thực tế đã giải ngân.

#### 5.5.7. Kiểm chứng giá trị ngoại lệ của credit_application_ratio

**Mục đích:**

Kiểm tra các hồ sơ có tỷ lệ số tiền tín dụng trên số tiền đề nghị cao nhất để đánh giá đặc điểm của các giá trị ngoại lệ.

```sql
SELECT TOP 20
    sk_id_prev,
    sk_id_curr,
    contract_type,
    contract_status,
    amt_application,
    amt_credit,
    credit_application_ratio,
    credit_application_diff
FROM dbo.previous_application
WHERE credit_application_ratio IS NOT NULL
ORDER BY credit_application_ratio DESC;
```

**Kết quả kiểm chứng:**

| Chỉ tiêu                       | Kết quả         |
| :----------------------------- | :-------------- |
| Số hồ sơ được kiểm tra         | 20              |
| Loại hợp đồng                  | Revolving loans |
| Trạng thái hồ sơ               | Refused         |
| Số hồ sơ thuộc Revolving loans | 20/20           |
| Số hồ sơ thuộc Refused         | 20/20           |
| Tỷ lệ nhỏ nhất trong Top 20    | 8.5             |
| Tỷ lệ lớn nhất                 | 20              |

**Một số bản ghi tiêu biểu:**

| amt_application | amt_credit | credit_application_ratio | credit_application_diff |
| --------------: | ---------: | -----------------------: | ----------------------: |
|          45,000 |    900,000 |                20.000000 |                 855,000 |
|          45,000 |    765,000 |                17.000000 |                 720,000 |
|          45,000 |    720,000 |                16.000000 |                 675,000 |
|          67,500 |    900,000 |                13.333333 |                 832,500 |
|          90,000 |    900,000 |                10.000000 |                 810,000 |
|          90,000 |    765,000 |                 8.500000 |                 675,000 |

**Hồ sơ có tỷ lệ lớn nhất:**

| Chỉ tiêu                 | Giá trị         |
| :----------------------- | :-------------- |
| sk_id_prev               | 2636848         |
| sk_id_curr               | 386834          |
| contract_type            | Revolving loans |
| contract_status          | Refused         |
| amt_application          | 45,000          |
| amt_credit               | 900,000         |
| credit_application_ratio | 20.000000       |
| credit_application_diff  | 855,000         |

**Nhận xét:**

- Toàn bộ 20 hồ sơ có tỷ lệ cao nhất thuộc nhóm Revolving loans.
- Toàn bộ 20 hồ sơ thuộc trạng thái Refused.
- Các giá trị tỷ lệ cao nhất trong mẫu kiểm tra có chung đặc điểm về loại hợp đồng và trạng thái hồ sơ.
- Giá trị ngoại lệ có thể liên quan đến đặc điểm sản phẩm tín dụng hoặc quy trình xét duyệt.
- Chưa đủ căn cứ để xác định nguyên nhân chính xác của các giá trị này.
- Các hồ sơ thuộc nhóm Refused, do đó không thể xem số tiền tín dụng ghi nhận là số tiền thực tế đã giải ngân.
- Kết quả Top 20 không đại diện cho toàn bộ phân phối của credit_application_ratio.

**Phương pháp xử lý:**

- Giữ nguyên giá trị gốc trong schema stg.
- Giữ nguyên credit_application_ratio và credit_application_diff đã tính.
- Không tự động loại bỏ các giá trị ngoại lệ.
- Không giới hạn tỷ lệ tối đa bằng 1.
- Không thay thế các giá trị ngoại lệ bằng Mean hoặc Median.
- Chưa tạo thêm cờ ngoại lệ vì chưa xác định được ngưỡng phù hợp.
- Khi phân tích, cần xem xét kết hợp loại hợp đồng và trạng thái hồ sơ.
- Có thể sử dụng Median, Percentile hoặc phân tích độ nhạy để đánh giá ảnh hưởng của các giá trị ngoại lệ.

#### 5.5.8. Kiểm tra dữ liệu thiếu sau làm sạch

| Cột                       | NULL trước | NULL sau | Chênh lệch |
| :------------------------ | ---------: | -------: | ---------: |
| amt_annuity               |    372,235 |  372,235 |          0 |
| amt_application           |          0 |        0 |          0 |
| amt_credit                |          1 |        1 |          0 |
| amt_down_payment          |    895,844 |  895,844 |          0 |
| amt_goods_price           |    385,515 |  385,515 |          0 |
| rate_down_payment         |    895,844 |  895,844 |          0 |
| cnt_payment               |    372,230 |  372,230 |          0 |
| is_insured_on_approval    |    673,065 |  673,065 |          0 |
| payment_type              |          0 |  627,384 |    627,384 |
| client_type               |          0 |    1,941 |      1,941 |
| cash_loan_purpose         |          0 |  677,918 |    677,918 |
| days_first_due            |    673,065 |  713,710 |     40,645 |
| days_last_due_1st_version |    673,065 |  766,929 |     93,864 |
| days_last_due             |    673,065 |  884,286 |    211,221 |
| days_termination          |    673,065 |  898,978 |    225,913 |

**Nhận xét:**

- Không phát sinh thêm NULL ngoài dự kiến trong tám cột số được kiểm tra tại CTE processed.
- Ba cột số tiền amt_annuity, amt_credit và amt_down_payment tiếp tục được kiểm chứng trên bảng vật lý.
- Các cột phân loại và thời gian có số lượng NULL tăng do chủ động xử lý mã quy ước.
- Số lượng NULL tăng khớp với kết quả khám phá dữ liệu.
- Không thay thế dữ liệu thiếu bằng số 0, Mean hoặc Median trong các cột được kiểm tra.
- Dữ liệu thiếu được xử lý dựa trên ý nghĩa nghiệp vụ.
- Các kiểm tra số lượng chưa thay thế cho việc đối chiếu giá trị chi tiết trên từng bản ghi.

#### 5.5.9. Thiết lập Primary Key và Index

| Tên                                | Loại                  | Cột        |
| :--------------------------------- | :-------------------- | :--------- |
| PK_previous_application            | Clustered Primary Key | sk_id_prev |
| IX_previous_application_sk_id_curr | Nonclustered Index    | sk_id_curr |

**Phương pháp thực hiện:**

- Thiết lập sk_id_prev là INT NOT NULL.
- Thiết lập sk_id_curr là INT NOT NULL.
- Tạo PRIMARY KEY CLUSTERED trên sk_id_prev.
- Tạo NONCLUSTERED INDEX trên sk_id_curr.
- Kiểm chứng Primary Key và Index bằng EXEC sp_helpindex.
- Không tạo FOREIGN KEY trực tiếp đến application_train do có 47,800 khách hàng ngoài tập train.

```sql
EXEC sp_helpindex 'dbo.previous_application';
```

Index trên sk_id_curr được tạo nhằm hỗ trợ các truy vấn tìm kiếm, tổng hợp và liên kết dữ liệu theo khách hàng.

#### 5.5.10. Đánh giá kết quả làm sạch previous_application

- Bảo toàn 100% số dòng dữ liệu gốc.
- Bảo toàn số lượng khách hàng và mã hồ sơ vay duy nhất.
- Không phát sinh khóa chính trùng lặp.
- Hoàn thành chuẩn hóa kiểu dữ liệu.
- Xử lý XNA, XAP và mã 365243 trong phạm vi đã xác định.
- Tạo thành công 7 biến dẫn xuất.
- Kiểm chứng các biến đánh dấu và biến tài chính.
- Kiểm tra bổ sung 20 hồ sơ có credit_application_ratio cao nhất.
- Giữ nguyên các giá trị ngoại lệ khi chưa đủ căn cứ để loại bỏ.
- Không phát sinh thêm dữ liệu thiếu ngoài dự kiến tại các cột được kiểm tra.
- Thiết lập thành công Primary Key và Nonclustered Index.
- Giữ nguyên dữ liệu gốc trong schema stg.
- Đã đạt các tiêu chí kiểm chứng trong phạm vi hiện tại.

**Kết luận:** Bảng `dbo.previous_application` có 1,670,214 dòng và 30 cột, đạt các tiêu chí kiểm chứng trong phạm vi hiện tại và sẵn sàng cho giai đoạn tổng hợp dữ liệu theo khách hàng.

---

### 5.6. Kiểm tra số cột thực tế của toàn bộ các bảng

```sql
SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    COUNT(*) AS total_columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'application_train',
    'bureau',
    'previous_application'
)
AND TABLE_SCHEMA IN ('stg', 'dbo')
GROUP BY TABLE_SCHEMA, TABLE_NAME
ORDER BY TABLE_NAME, TABLE_SCHEMA;
```

**Tổng hợp kết quả đã xác nhận từ các truy vấn kiểm chứng:**

| TABLE_SCHEMA | TABLE_NAME           | total_columns |
| :----------- | :------------------- | ------------: |
| dbo          | application_train    |            27 |
| stg          | application_train    |           122 |
| dbo          | bureau               |            20 |
| stg          | bureau               |            17 |
| dbo          | previous_application |            30 |
| stg          | previous_application |            37 |

Cả ba bảng sạch đều đã được tạo thành công trong schema dbo.

Số lượng cột thực tế của từng bảng khớp với cấu trúc đã thiết kế trong script làm sạch dữ liệu.

### 5.7. Tổng hợp kết quả trước và sau làm sạch

#### 5.7.1. Tổng hợp số dòng

| Bảng                 | Số dòng trước (stg) | Số dòng sau (dbo) | Số dòng bị loại bỏ | Tỷ lệ bảo toàn |
| :------------------- | ------------------: | ----------------: | -----------------: | -------------: |
| application_train    |             307,511 |           307,511 |                  0 |           100% |
| bureau               |           1,716,428 |         1,716,428 |                  0 |           100% |
| previous_application |           1,670,214 |         1,670,214 |                  0 |           100% |
| **Tổng cộng**        |       **3,694,153** |     **3,694,153** |              **0** |       **100%** |

**Nhận xét:**

- Không loại bỏ bất kỳ bản ghi nào trong quá trình làm sạch ba bảng.
- Bảo toàn 100% số dòng dữ liệu gốc.
- Tổng số dòng của ba bảng là 3,694,153.
- Tổng số dòng trên không phải số lượng khách hàng duy nhất vì hai bảng lịch sử chứa nhiều bản ghi trên một khách hàng.

#### 5.7.2. Tổng hợp số cột

| Bảng                 | Số cột gốc | Số cột gốc giữ trực tiếp | Số cột gốc không xuất trực tiếp | Biến dẫn xuất | Số cột đầu ra |
| :------------------- | ---------: | -----------------------: | ------------------------------: | ------------: | ------------: |
| application_train    |        122 |                       21 |                             101 |             6 |            27 |
| bureau               |         17 |                       16 |                               1 |             4 |            20 |
| previous_application |         37 |                       23 |                              14 |             7 |            30 |
| **Tổng cộng**        |    **176** |                   **60** |                         **116** |        **17** |        **77** |

**Lưu ý:**

- Đối với application_train, trong 101 cột gốc không xuất trực tiếp có hai cột DAYS_BIRTH và DAYS_EMPLOYED được sử dụng để tạo biến dẫn xuất.
- Các cột không được đưa vào bảng sạch vẫn tồn tại trong schema stg.
- Feature Selection được thực hiện theo phạm vi và mục tiêu phân tích hiện tại.
- Không loại bỏ cột chỉ dựa trên tỷ lệ dữ liệu thiếu.
- Tổng số biến dẫn xuất được tạo trong ba bảng là 17.
- Tổng số cột đầu ra của ba bảng sạch là 77.

#### 5.7.3. Tổng hợp các biến dẫn xuất

| Bảng                 | Biến dẫn xuất            | Ý nghĩa                                         |
| :------------------- | :----------------------- | :---------------------------------------------- |
| application_train    | age_years                | Tuổi khách hàng.                                |
| application_train    | years_employed           | Số năm làm việc.                                |
| application_train    | is_employed_anomaly      | Đánh dấu mã thời gian làm việc bất thường.      |
| application_train    | is_income_outlier        | Đánh dấu thu nhập vượt ngưỡng P99.              |
| application_train    | credit_income_ratio      | Tỷ lệ khoản vay trên thu nhập.                  |
| application_train    | annuity_income_ratio     | Tỷ lệ khoản trả nợ trên thu nhập.               |
| bureau               | is_negative_debt         | Đánh dấu dư nợ âm.                              |
| bureau               | has_overdue              | Đánh dấu có số tiền quá hạn.                    |
| bureau               | is_non_main_currency     | Đánh dấu mã tiền tệ khác currency 1.            |
| bureau               | amt_debt_nonneg          | Dư nợ không âm phục vụ phân tích.               |
| previous_application | is_payment_type_unknown  | Đánh dấu phương thức thanh toán XNA.            |
| previous_application | is_approved              | Đánh dấu hồ sơ được phê duyệt.                  |
| previous_application | is_refused               | Đánh dấu hồ sơ bị từ chối.                      |
| previous_application | is_canceled              | Đánh dấu hồ sơ bị hủy.                          |
| previous_application | is_unused_offer          | Đánh dấu đề nghị vay không được sử dụng.        |
| previous_application | credit_application_ratio | Tỷ lệ số tiền tín dụng trên số tiền đề nghị.    |
| previous_application | credit_application_diff  | Chênh lệch số tiền tín dụng và số tiền đề nghị. |

#### 5.7.4. Tổng hợp khóa chính và quan hệ dữ liệu

| Bảng                     | Primary Key  | Khóa liên kết theo khách hàng |
| :----------------------- | :----------- | :---------------------------- |
| dbo.application_train    | sk_id_curr   | sk_id_curr                    |
| dbo.bureau               | sk_id_bureau | sk_id_curr                    |
| dbo.previous_application | sk_id_prev   | sk_id_curr                    |

**Các Nonclustered Index đã tạo và kiểm chứng:**

| Bảng                     | Index                              | Cột        |
| :----------------------- | :--------------------------------- | :--------- |
| dbo.bureau               | IX_bureau_sk_id_curr               | sk_id_curr |
| dbo.previous_application | IX_previous_application_sk_id_curr | sk_id_curr |

**Nhận xét:**

- Cả ba bảng được thiết kế với khóa chính tương ứng.
- Không phát hiện khóa chính trùng lặp tại hai bảng lịch sử sau làm sạch.
- Hai bảng lịch sử sử dụng sk_id_curr để liên kết dữ liệu theo khách hàng.
- Không thiết lập FOREIGN KEY trực tiếp từ hai bảng lịch sử đến application_train vì phạm vi khách hàng không hoàn toàn trùng khớp.
- bureau có 42,320 khách hàng ngoài tập application_train.
- previous_application có 47,800 khách hàng ngoài tập application_train.
- Nonclustered Index trên sk_id_curr được tạo để hỗ trợ các truy vấn tìm kiếm, tổng hợp và JOIN dữ liệu.

#### 5.7.5. Tổng hợp trạng thái kiểm chứng dữ liệu

| Nhóm kiểm tra                      | application_train                      | bureau                     | previous_application       |
| :--------------------------------- | :------------------------------------- | :------------------------- | :------------------------- |
| Bảo toàn số dòng                   | Đạt                                    | Đạt                        | Đạt                        |
| Số cột đầu ra                      | Đạt                                    | Đạt                        | Đạt                        |
| Chuẩn hóa kiểu dữ liệu             | Đã thực hiện                           | Đã thực hiện               | Đã thực hiện               |
| Xử lý dữ liệu thiếu                | Đã thực hiện                           | Đã thực hiện               | Đã thực hiện               |
| Xử lý giá trị đặc biệt             | Đã thực hiện                           | Theo phạm vi đã xác định   | Đã thực hiện               |
| Xử lý giá trị ngoại lệ             | Đã thực hiện                           | Đã thực hiện               | Đã thực hiện               |
| Tạo biến dẫn xuất                  | 6                                      | 4                          | 7                          |
| Thiết lập Primary Key              | Đã thực hiện                           | Đã thực hiện               | Đã thực hiện               |
| Nonclustered Index theo khách hàng | Không cần thêm trong thiết kế hiện tại | Đã thực hiện               | Đã thực hiện               |
| Kiểm chứng dữ liệu sau làm sạch    | Đạt trong phạm vi hiện tại             | Đạt trong phạm vi hiện tại | Đạt trong phạm vi hiện tại |
| Bảo toàn dữ liệu gốc tại staging   | Đạt                                    | Đạt                        | Đạt                        |

### 5.8. Đánh giá chung giai đoạn Data Cleaning

Quá trình làm sạch dữ liệu được thực hiện dựa trên các kết quả khám phá, kiểm chứng giả thuyết và ý nghĩa nghiệp vụ của từng trường dữ liệu.

**Các kết quả đạt được:**

- Hoàn thành tạo ba bảng sạch trong schema dbo.
- Bảo toàn toàn bộ 3,694,153 bản ghi dữ liệu gốc.
- Chuẩn hóa cấu trúc và kiểu dữ liệu.
- Chuẩn hóa tên các cột theo snake_case.
- Xử lý chuỗi rỗng bằng NULLIF.
- Xử lý mã quy ước 365243 trong các cột thời gian được lựa chọn.
- Phân biệt XNA và XAP dựa trên kết quả kiểm chứng.
- Bảo toàn các giá trị NULL có ý nghĩa nghiệp vụ.
- Không tự động điền dữ liệu thiếu bằng giá trị trung bình hoặc số 0.
- Không tự động xóa các giá trị ngoại lệ.
- Tạo thành công 17 biến dẫn xuất phục vụ phân tích.
- Thiết lập Primary Key cho các bảng sạch.
- Thiết lập Nonclustered Index trên sk_id_curr cho hai bảng lịch sử.
- Kiểm chứng số dòng, số cột, dữ liệu thiếu, khóa và các biến dẫn xuất trong phạm vi đã xác định.
- Giữ nguyên toàn bộ dữ liệu gốc trong schema stg.

**Các giới hạn cần lưu ý:**

- Chưa kiểm chứng đầy đủ ý nghĩa chính thức của mọi mã XNA và XAP từ tài liệu nguồn.
- Chưa kiểm tra toàn bộ các mã đặc biệt ở tất cả các cột phân loại.
- Các giá trị số tiền có thể bị làm tròn khi chuẩn hóa sang DECIMAL(18,3).
- Chưa đối chiếu độ chính xác số học trên từng bản ghi giữa dữ liệu gốc và dữ liệu sạch.
- Một số cột ngày, số kỳ thanh toán và cờ bảo hiểm vẫn sử dụng FLOAT.
- Chưa xác định được tên và tỷ giá của các mã tiền tệ trong bureau.
- Chưa xác định nguyên nhân chính xác của các giá trị dư nợ âm.
- Chưa xác định ngưỡng ngoại lệ phù hợp cho credit_application_ratio.
- Các kết quả kiểm chứng số lượng không đồng nghĩa với việc đã xác nhận toàn bộ chất lượng dữ liệu.
- Cần xác nhận kỳ thời gian của các chỉ tiêu số tiền trước khi diễn giải các tỷ lệ tài chính.
- Không diễn giải hồ sơ được phê duyệt hoặc số tiền tín dụng ghi nhận là khoản vay thực tế đã được giải ngân.

### 5.9. Chuẩn bị cho giai đoạn Data Aggregation

Sau khi hoàn thành làm sạch ba bảng, dữ liệu được tổ chức như sau:

| Bảng                     |   Số dòng | Số cột | Grain                                  |
| :----------------------- | --------: | -----: | :------------------------------------- |
| dbo.application_train    |   307,511 |     27 | Một dòng trên mỗi khách hàng.          |
| dbo.bureau               | 1,716,428 |     20 | Một dòng trên mỗi bản ghi tín dụng.    |
| dbo.previous_application | 1,670,214 |     30 | Một dòng trên mỗi hồ sơ vay trước đây. |

Do cấp độ dữ liệu của ba bảng không giống nhau, không thực hiện JOIN trực tiếp toàn bộ hai bảng lịch sử vào application_train để tạo bảng phân tích ở cấp khách hàng.

Nếu JOIN trực tiếp, một khách hàng có nhiều bản ghi trong bureau và previous_application có thể bị nhân bản nhiều lần, dẫn đến sai lệch các chỉ tiêu như:

- Tổng số khách hàng.
- Tổng số khách hàng có TARGET = 1.
- Default Rate.
- Tổng thu nhập.
- Tổng số tiền tín dụng.
- Số lượng hồ sơ vay.
- Các tỷ lệ và chỉ tiêu tài chính khác.

**Định hướng xử lý tiếp theo:**

1. Tổng hợp bảng dbo.bureau về một dòng trên mỗi sk_id_curr.
2. Tạo bảng dbo.bureau_agg.
3. Tổng hợp bảng dbo.previous_application về một dòng trên mỗi sk_id_curr.
4. Tạo bảng dbo.prev_agg.
5. Kiểm chứng số dòng và tính duy nhất của sk_id_curr trong hai bảng tổng hợp.
6. Kiểm tra số lượng bản ghi và các chỉ tiêu trước và sau tổng hợp.
7. Sử dụng LEFT JOIN để liên kết hai bảng tổng hợp với dbo.application_train.
8. Bảo toàn toàn bộ 307,511 khách hàng trong tập application_train.
9. Xác định Problem Statement và các KPI nghiệp vụ.
10. Xây dựng Data Mart theo mô hình Star Schema để phục vụ phân tích SQL và Power BI.

**Số dòng kỳ vọng của các bảng tổng hợp:**

| Bảng dự kiến                 | Số dòng kỳ vọng | Khóa chính dự kiến |
| :--------------------------- | --------------: | :----------------- |
| dbo.bureau_agg               |         305,811 | sk_id_curr         |
| dbo.prev_agg                 |         338,857 | sk_id_curr         |
| Bảng phân tích sau LEFT JOIN |         307,511 | sk_id_curr         |

Các bảng tổng hợp trên chưa được tạo. Cần hoàn thành các kiểm chứng bổ sung tại mục 5.10 trước khi chuyển sang Data Aggregation.

**Kết luận chung:**

Giai đoạn Data Cleaning và Feature Engineering đã hoàn thành đối với cả ba bảng trong phạm vi phân tích hiện tại.

Toàn bộ dữ liệu gốc được bảo toàn trong schema stg. Các bảng sạch được lưu trong schema dbo và đã trải qua các bước kiểm chứng về cấu trúc, số dòng, dữ liệu thiếu, khóa và biến dẫn xuất.

Dữ liệu hiện tại là đầu vào dự kiến cho giai đoạn Data Aggregation sau khi hoàn thành các kiểm chứng bổ sung tại mục 5.10, với mục tiêu đưa dữ liệu lịch sử về cùng cấp độ một dòng trên mỗi khách hàng trước khi xây dựng Data Mart.

---

### 5.10. Kiểm chứng bổ sung sau làm sạch

**Trạng thái:** Đã thực hiện và hoàn thành các truy vấn kiểm chứng bổ sung.

**Ngày kiểm chứng:** 05/12/2026.

#### 5.10.1. Kiểm tra lỗi ép kiểu INT trong bureau

**Mục đích:**

Kiểm tra nguy cơ TRY_CAST trả về NULL khi chuyển dữ liệu nguồn dạng văn bản sang INT, đặc biệt đối với các giá trị số nguyên được biểu diễn dưới dạng chuỗi thập phân.

Đối chiếu dữ liệu gốc tại stg.bureau với dữ liệu sạch tại dbo.bureau thông qua sk_id_bureau.

```sql
SELECT
    SUM(CASE WHEN NULLIF(s.DAYS_CREDIT, '') IS NOT NULL
             AND d.days_credit IS NULL
        THEN 1 ELSE 0 END) AS days_credit_fail,

    SUM(CASE WHEN NULLIF(s.CREDIT_DAY_OVERDUE, '') IS NOT NULL
             AND d.credit_day_overdue IS NULL
        THEN 1 ELSE 0 END) AS overdue_days_fail,

    SUM(CASE WHEN NULLIF(s.CNT_CREDIT_PROLONG, '') IS NOT NULL
             AND d.cnt_credit_prolong IS NULL
        THEN 1 ELSE 0 END) AS prolong_fail,

    SUM(CASE WHEN NULLIF(s.DAYS_CREDIT_UPDATE, '') IS NOT NULL
             AND d.days_credit_update IS NULL
        THEN 1 ELSE 0 END) AS update_fail

FROM stg.bureau s
JOIN dbo.bureau d
    ON d.sk_id_bureau = TRY_CAST(s.SK_ID_BUREAU AS INT);
```

**Kết quả kiểm chứng:**

| Chỉ tiêu          | Kỳ vọng | Thực tế |
| :---------------- | ------: | ------: |
| days_credit_fail  |       0 |       0 |
| overdue_days_fail |       0 |       0 |
| prolong_fail      |       0 |       0 |
| update_fail       |       0 |       0 |

**Nhận xét:**

- Không phát hiện giá trị nguồn khác NULL và chuỗi rỗng bị chuyển thành NULL tại bốn cột được kiểm tra trong các bản ghi JOIN khớp.
- Kết quả phù hợp với kỳ vọng.
- Không cần thay đổi phương pháp ép kiểu INT hiện tại.
- Kết quả kiểm tra chỉ xác nhận nguy cơ phát sinh NULL khi ép kiểu, chưa thay thế cho việc đối chiếu toàn bộ giá trị số học trên từng bản ghi.

#### 5.10.2. Kiểm tra lỗi ép kiểu INT trong previous_application

```sql
SELECT
    SUM(CASE WHEN NULLIF(s.DAYS_DECISION, '') IS NOT NULL
             AND d.days_decision IS NULL
        THEN 1 ELSE 0 END) AS decision_fail

FROM stg.previous_application s
JOIN dbo.previous_application d
    ON d.sk_id_prev = TRY_CAST(s.SK_ID_PREV AS INT);
```

**Kết quả kiểm chứng:**

| Chỉ tiêu      | Kỳ vọng | Thực tế |
| :------------ | ------: | ------: |
| decision_fail |       0 |       0 |

**Nhận xét:**

- Không phát hiện giá trị DAYS_DECISION có dữ liệu tại nguồn nhưng bị chuyển thành NULL trong các bản ghi JOIN khớp.
- Phương pháp chuẩn hóa DAYS_DECISION sang INT đạt tiêu chí kiểm chứng hiện tại.
- Không cần sửa đổi script làm sạch.

#### 5.10.3. Kiểm chứng các hồ sơ có amt_application không dương

**Vấn đề phát hiện:**

Trong quá trình kiểm chứng biến credit_application_ratio, có 392,402 hồ sơ có amt_application nhỏ hơn hoặc bằng 0.

Các hồ sơ này chiếm khoảng 23.49% tổng số bản ghi của previous_application.

Cần xác định các giá trị không dương là số 0 hay số âm, đồng thời kiểm tra mối liên hệ với loại hợp đồng và trạng thái hồ sơ.

```sql
SELECT
    contract_type,
    contract_status,

    SUM(CASE WHEN amt_application = 0
        THEN 1 ELSE 0 END) AS eq_zero,

    SUM(CASE WHEN amt_application < 0
        THEN 1 ELSE 0 END) AS negative

FROM dbo.previous_application
WHERE amt_application <= 0
GROUP BY
    contract_type,
    contract_status
ORDER BY eq_zero DESC;
```

**Kết quả kiểm chứng:**

| contract_type   | contract_status |     eq_zero | negative |
| :-------------- | :-------------- | ----------: | -------: |
| Cash loans      | Canceled        |     258,575 |        0 |
| Revolving loans | Canceled        |      45,391 |        0 |
| Revolving loans | Approved        |      45,304 |        0 |
| Cash loans      | Refused         |      26,249 |        0 |
| Revolving loans | Refused         |      14,678 |        0 |
| Consumer loans  | Canceled        |       1,297 |        0 |
| Cash loans      | Unused offer    |         489 |        0 |
| XNA             | Canceled        |         315 |        0 |
| Consumer loans  | Refused         |          68 |        0 |
| XNA             | Refused         |          31 |        0 |
| Revolving loans | Unused offer    |           5 |        0 |
| **Tổng cộng**   |                 | **392,402** |    **0** |

Toàn bộ 392,402 hồ sơ có amt_application không dương đều có giá trị bằng 0.

Không phát hiện hồ sơ có amt_application âm.

#### 5.10.4. Tổng hợp theo trạng thái hồ sơ

| contract_status | Tổng số hồ sơ | Số hồ sơ amt_application = 0 | Tỷ trọng trong 392,402 hồ sơ | Tỷ lệ bằng 0 trong từng trạng thái |
| :-------------- | ------------: | ---------------------------: | ---------------------------: | ---------------------------------: |
| Canceled        |       316,319 |                      305,578 |                       77.87% |                             96.60% |
| Approved        |     1,036,781 |                       45,304 |                       11.55% |                              4.37% |
| Refused         |       290,678 |                       41,026 |                       10.46% |                             14.11% |
| Unused offer    |        26,436 |                          494 |                        0.13% |                              1.87% |
| **Tổng cộng**   | **1,670,214** |                  **392,402** |                     **100%** |                         **23.49%** |

Các tỷ lệ phần trăm được làm tròn đến hai chữ số thập phân. Tổng các tỷ trọng thành phần có thể chênh lệch 0.01 điểm phần trăm do làm tròn.

**Nhận xét:**

- Có 305,578 hồ sơ Canceled có số tiền đề nghị bằng 0.
- Nhóm Canceled chiếm khoảng 77.87% tổng số hồ sơ có amt_application bằng 0.
- Có khoảng 96.60% hồ sơ thuộc trạng thái Canceled có số tiền đề nghị bằng 0.
- Có 45,304 hồ sơ Approved có số tiền đề nghị bằng 0.
- Toàn bộ các hồ sơ Approved có số tiền đề nghị bằng 0 thuộc loại Revolving loans.
- Giá trị 0 có mối liên hệ rõ ràng với trạng thái hồ sơ và loại hợp đồng.
- Không thể xem mọi trường hợp có amt_application bằng 0 là lỗi nhập liệu.
- Chưa đủ căn cứ để xác định nguyên nhân nghiệp vụ chính xác.
- Không diễn giải hồ sơ Approved là khoản vay thực tế đã được giải ngân.

#### 5.10.5. Tổng hợp theo loại hợp đồng

| contract_type   | Số hồ sơ amt_application = 0 |
| :-------------- | ---------------------------: |
| Cash loans      |                      285,313 |
| Revolving loans |                      105,378 |
| Consumer loans  |                        1,365 |
| XNA             |                          346 |
| **Tổng cộng**   |                  **392,402** |

**Nhận xét:**

- Cash loans là nhóm có số lượng hồ sơ có amt_application bằng 0 lớn nhất.
- Revolving loans là nhóm có số lượng lớn thứ hai.
- Có 346 hồ sơ có loại hợp đồng XNA và số tiền đề nghị bằng 0.
- Số lượng hồ sơ bằng 0 của mỗi loại hợp đồng không đồng nghĩa với tỷ lệ bằng 0 của loại hợp đồng đó, vì chưa sử dụng tổng số hồ sơ từng loại làm mẫu số.

#### 5.10.6. Quyết định xử lý amt_application = 0

- Giữ nguyên toàn bộ 392,402 bản ghi.
- Giữ nguyên giá trị amt_application bằng 0.
- Không thay thế số 0 bằng Mean hoặc Median.
- Không tự động chuyển amt_application bằng 0 thành NULL.
- Không loại bỏ hồ sơ Canceled, Refused hoặc Unused offer.
- Giữ nguyên thông tin loại hợp đồng và trạng thái hồ sơ.
- Chuyển credit_application_ratio thành NULL khi amt_application không dương.
- Giữ nguyên credit_application_diff theo công thức hiện tại.
- Khi phân tích tỷ lệ tài chính, cần kết hợp thông tin loại hợp đồng và trạng thái hồ sơ.

**Công thức hiện tại:**

```sql
CASE
    WHEN amt_application > 0
    THEN CAST(
        amt_credit / NULLIF(amt_application, 0)
        AS DECIMAL(18,6)
    )
    ELSE NULL
END AS credit_application_ratio
```

Phương pháp trên đảm bảo không xảy ra lỗi chia cho 0 và không tạo ra tỷ lệ tài chính không có ý nghĩa khi số tiền đề nghị bằng 0.

**Kết quả kiểm chứng:**

| Chỉ tiêu                                        |   Giá trị |
| :---------------------------------------------- | --------: |
| Tổng số hồ sơ previous_application              | 1,670,214 |
| Số hồ sơ amt_application = 0                    |   392,402 |
| Số hồ sơ amt_application < 0                    |         0 |
| Số hồ sơ credit_application_ratio IS NULL       |   392,402 |
| Số hồ sơ tính được credit_application_ratio     | 1,277,812 |
| Số trường hợp tính tỷ lệ với mẫu số không dương |         0 |

Số lượng hồ sơ không tính được credit_application_ratio khớp với số lượng hồ sơ có amt_application bằng 0.

Không cần điều chỉnh logic làm sạch hiện tại.

#### 5.10.7. Kết luận kiểm chứng bổ sung

- Đã kiểm tra nguy cơ phát sinh NULL khi ép kiểu INT tại bốn cột của bureau và một cột của previous_application.
- Không phát hiện lỗi thuộc phạm vi kiểm tra tại năm cột trên.
- Đã kiểm chứng toàn bộ 392,402 hồ sơ có amt_application không dương.
- Xác nhận toàn bộ các giá trị không dương trong bảng sạch đều bằng 0, không có giá trị âm.
- Đã phân tích các hồ sơ theo loại hợp đồng và trạng thái.
- Phát hiện mối liên hệ rõ ràng giữa amt_application bằng 0 với trạng thái Canceled.
- Giữ nguyên dữ liệu và phương pháp xử lý hiện tại.
- Không cần sửa đổi script sql/03_clean.sql.
- Không phát sinh thêm biến dẫn xuất.
- Không thay đổi số dòng hoặc số cột của các bảng sạch.
- Các kiểm chứng bổ sung đã đạt yêu cầu trong phạm vi hiện tại.

**Kết luận:** Ba bảng sạch đã hoàn thành các bước kiểm chứng chính và kiểm chứng bổ sung, sẵn sàng làm đầu vào cho giai đoạn Data Aggregation.

---

## 6. Tổng hợp phương pháp Data Cleaning

| Phương pháp                | application_train                   | bureau                                               | previous_application                                                           |
| :------------------------- | :---------------------------------- | :--------------------------------------------------- | :----------------------------------------------------------------------------- |
| Data Type Conversion       | Đã thực hiện                        | Đã thực hiện                                         | Đã thực hiện                                                                   |
| Empty String Handling      | Đã thực hiện trong phạm vi đã chọn  | Đã thực hiện                                         | Đã thực hiện                                                                   |
| Missing Value Handling     | Giữ NULL                            | Giữ NULL                                             | Giữ NULL, chuyển mã quy ước thành NULL                                         |
| Invalid Value Handling     | Đã thực hiện                        | Theo phạm vi đã xác định                             | Đã thực hiện trong phạm vi đã chọn                                             |
| Sentinel Value Handling    | Đã xử lý 365243                     | Không áp dụng quy tắc 365243 trong thiết kế hiện tại | Đã xử lý 365243 ở bốn cột ngày                                                 |
| Outlier Flagging           | Đã tạo cờ thu nhập                  | Đã tạo cờ dư nợ âm                                   | Giữ nguyên tỷ lệ ngoại lệ, chưa tạo cờ riêng                                   |
| Feature Selection          | Đã thực hiện                        | Đã thực hiện                                         | Đã thực hiện                                                                   |
| Feature Engineering        | 6 biến                              | 4 biến                                               | 7 biến                                                                         |
| Primary Key Validation     | Đã thực hiện trong phạm vi hiện tại | Đã kiểm chứng                                        | Đã kiểm chứng                                                                  |
| Cross-table Validation     | Đã kiểm tra phạm vi khách hàng      | Đã kiểm tra phạm vi khách hàng                       | Đã kiểm tra phạm vi khách hàng                                                 |
| Business-driven Validation | Đã thực hiện trong phạm vi hiện tại | Đã thực hiện trong phạm vi hiện tại                  | Đã thực hiện trong phạm vi hiện tại                                            |
| Post-cleaning Validation   | Đạt các kiểm tra đã thực hiện       | Đạt các kiểm tra đã thực hiện; còn kiểm tra INT      | Đạt các kiểm tra đã thực hiện; còn kiểm tra INT và số tiền đề nghị không dương |

Các bảng sạch đã được tạo. Các kiểm chứng bổ sung ở mục 5.10 chưa có kết quả thực tế; không đánh dấu hoàn thành trước khi chạy SQL.

---

## 7. Định hướng tổng hợp dữ liệu và xây dựng Data Mart

### 7.1. Nguyên tắc tổng hợp dữ liệu

Bảng application_train có một dòng trên mỗi khách hàng, trong khi bureau và previous_application có nhiều dòng trên mỗi khách hàng.

Nếu JOIN trực tiếp cả ba bảng bằng SK_ID_CURR, có thể phát sinh hiện tượng nhân bản dữ liệu và làm sai lệch các chỉ tiêu thống kê.

Do đó, cần tổng hợp hai bảng lịch sử về cùng cấp độ dữ liệu (Grain) là một dòng trên mỗi khách hàng trước khi nối vào bảng phân tích chính.

### 7.2. Các bảng tổng hợp dự kiến

| Bảng                       | Cấp độ dữ liệu          | Mục đích                                    |
| :------------------------- | :---------------------- | :------------------------------------------ |
| `dbo.application_train`    | 1 dòng/khách hàng       | Thông tin khách hàng và hồ sơ vay hiện tại. |
| `dbo.bureau`               | 1 dòng/bản ghi tín dụng | Lịch sử tín dụng tại các tổ chức khác.      |
| `dbo.previous_application` | 1 dòng/hồ sơ vay trước  | Lịch sử hồ sơ vay tại Home Credit.          |
| `dbo.bureau_agg`           | 1 dòng/khách hàng       | Tổng hợp các chỉ số lịch sử tín dụng.       |
| `dbo.prev_agg`             | 1 dòng/khách hàng       | Tổng hợp các chỉ số lịch sử hồ sơ vay.      |

### 7.3. Các chỉ tiêu tổng hợp dự kiến

| Nguồn dữ liệu        | Chỉ tiêu dự kiến        | Ý nghĩa                                 |
| :------------------- | :---------------------- | :-------------------------------------- |
| bureau               | `n_bureau`              | Tổng số bản ghi tín dụng trước đây.     |
| bureau               | `n_active`              | Số khoản vay đang hoạt động.            |
| bureau               | `n_closed`              | Số khoản vay đã đóng.                   |
| bureau               | `n_bad_debt`            | Số bản ghi có trạng thái Bad debt.      |
| bureau               | `n_overdue`             | Số bản ghi có số tiền quá hạn dương.    |
| bureau               | `total_debt_main_ccy`   | Tổng dư nợ không âm thuộc currency 1.   |
| bureau               | `total_credit_main_ccy` | Tổng số tiền tín dụng thuộc currency 1. |
| previous_application | `n_prev`                | Tổng số hồ sơ vay trước đây.            |
| previous_application | `n_approved`            | Số hồ sơ được phê duyệt.                |
| previous_application | `n_refused`             | Số hồ sơ bị từ chối.                    |
| previous_application | `n_canceled`            | Số hồ sơ bị hủy.                        |
| previous_application | `approval_rate`         | Tỷ lệ hồ sơ được phê duyệt.             |

**Lưu ý:**

- Các chỉ tiêu trên mới là thiết kế dự kiến.
- Chưa thực hiện tạo bảng tổng hợp.
- Khi tổng hợp các chỉ tiêu số tiền, cần lưu ý số bản ghi bị thiếu dữ liệu.
- Không mặc định toàn bộ giá trị NULL sau LEFT JOIN là 0.
- Chỉ chuyển số lượng bản ghi lịch sử thành 0 khi xác định khách hàng không có bản ghi tương ứng.
- Không diễn giải việc thiếu lịch sử tín dụng thành việc khách hàng chưa từng vay.

### 7.4. Thiết kế Data Mart dự kiến

| Bảng                    | Vai trò                                                                                                             |
| :---------------------- | :------------------------------------------------------------------------------------------------------------------ |
| `mart.fact_application` | Bảng sự kiện chứa thông tin hồ sơ vay, TARGET, số tiền, các tỷ lệ tài chính và chỉ số lịch sử tín dụng đã tổng hợp. |
| `mart.dim_customer`     | Bảng chiều chứa thông tin nhân khẩu học và đặc điểm khách hàng.                                                     |
| `mart.dim_income_band`  | Bảng chiều phân nhóm thu nhập.                                                                                      |
| `mart.dim_contract`     | Bảng chiều phân loại hợp đồng vay.                                                                                  |

Thiết kế Data Mart sẽ được hoàn thiện sau khi làm sạch toàn bộ các bảng, kiểm chứng dữ liệu tổng hợp và xác định đầy đủ câu hỏi nghiệp vụ trong Problem Statement.

---

## 8. Tiến độ thực hiện

### 8.1. Khám phá và kiểm chứng dữ liệu

- [x] Khám phá dữ liệu thô application_train.
- [x] Phát hiện dữ liệu thiếu và giá trị bất thường trong application_train.
- [x] Kiểm chứng DAYS_EMPLOYED và ORGANIZATION_TYPE.
- [x] Khám phá dữ liệu thô bureau.
- [x] Kiểm tra NULL của toàn bộ 17 cột bureau.
- [x] Kiểm chứng dư nợ âm theo trạng thái và loại khoản vay.
- [x] Kiểm chứng DAYS_ENDDATE_FACT theo trạng thái khoản vay.
- [x] Khám phá dữ liệu thô previous_application.
- [x] Kiểm tra NULL của toàn bộ 37 cột previous_application.
- [x] Kiểm tra XNA và XAP tại ba cột phân loại đã chọn.
- [x] Kiểm chứng XNA và XAP theo loại hợp đồng.
- [x] Kiểm tra mã quy ước 365243 trong năm cột DAYS\_\*.
- [x] Kiểm chứng DAYS_FIRST_DRAWING theo trạng thái hồ sơ.
- [x] Kiểm tra khách hàng trong application_train không có bản ghi lịch sử tương ứng.
- [x] Kiểm tra khách hàng ngoài tập application_train.
- [x] Kiểm chứng OWN_CAR_AGE theo FLAG_OWN_CAR.
- [x] Kiểm chứng NAME_PAYMENT_TYPE theo NAME_CONTRACT_STATUS.
- [x] Kiểm tra chuỗi rỗng tại bốn cột số của application_train.
- [ ] Kiểm tra XNA và XAP ở các cột phân loại còn lại nếu được sử dụng.
- [x] Kiểm tra tổng số của bảng phân bổ chi tiết NAME_CASH_LOAN_PURPOSE (69,635).

### 8.2. Làm sạch dữ liệu

- [x] Viết SQL làm sạch application_train.
- [x] Tạo các biến dẫn xuất trong application_train.
- [x] Kiểm tra số dòng trước và sau làm sạch.
- [x] Xác nhận 27 cột trong dbo.application_train.
- [x] Xác định phương pháp làm sạch dự kiến cho bureau.
- [x] Xác định phương pháp làm sạch dự kiến cho previous_application.
- [x] Cập nhật Cleaning Log với kết quả kiểm chứng bổ sung.
- [x] Kiểm tra chất lượng dbo.application_train trong phạm vi hiện tại.
- [x] Viết SQL làm sạch bureau.
- [x] Tạo dbo.bureau.
- [x] Viết SQL làm sạch previous_application.
- [x] Tạo dbo.previous_application.
- [x] Kiểm tra chất lượng hai bảng lịch sử sau làm sạch.
- [x] Cập nhật kết quả trước và sau làm sạch vào Cleaning Log.
- [x] Kiểm tra lỗi ép kiểu INT tại bureau và previous_application (mục 5.10.1).
- [x] Kiểm tra số tiền đề nghị bằng 0 hoặc âm theo loại hợp đồng và trạng thái (mục 5.10.2).

### 8.3. Tổng hợp dữ liệu và xây dựng Data Mart

- [ ] Tạo bảng dbo.bureau_agg.
- [ ] Tạo bảng dbo.prev_agg.
- [ ] Kiểm tra số dòng và tính duy nhất của SK_ID_CURR trong các bảng tổng hợp.
- [ ] Kiểm tra tổng số bản ghi trước và sau tổng hợp.
- [ ] Hoàn thiện Problem Statement và các KPI nghiệp vụ.
- [ ] Thiết kế schema mart.
- [ ] Xây dựng bảng Fact và Dimension.
- [ ] Kiểm tra quan hệ giữa các bảng.
- [ ] Kiểm tra số dòng sau JOIN.

### 8.4. Phân tích và trực quan hóa

- [ ] Thực hiện EDA trên dữ liệu sạch.
- [ ] Phân tích nghiệp vụ Credit Risk bằng SQL.
- [ ] Xây dựng Dashboard Power BI.
- [ ] Tổng hợp Insights và Recommendations.
- [ ] Hoàn thiện README và tài liệu dự án.

---

## 9. Kết luận

Quá trình khám phá dữ liệu cho thấy chất lượng dữ liệu không chỉ phụ thuộc vào tỷ lệ NULL mà còn liên quan đến các mã quy ước, giá trị không xác định, dữ liệu ngoại lệ và ngữ cảnh nghiệp vụ.

**Các phát hiện quan trọng:**

- TARGET có hiện tượng mất cân bằng lớp với tỷ lệ TARGET = 1 là 8.07%.
- Mã DAYS_EMPLOYED = 365243 liên quan đến nhóm Pensioner và Unemployed.
- Phần lớn dữ liệu thiếu trong OWN_CAR_AGE xuất phát từ việc khách hàng không sở hữu ô tô.
- Chỉ có 5 khách hàng sở hữu ô tô nhưng thiếu thông tin tuổi xe.
- Toàn bộ 8,418 bản ghi dư nợ âm trong bureau thuộc nhóm Credit card.
- Dữ liệu thiếu DAYS_ENDDATE_FACT có mối liên hệ rõ ràng với trạng thái khoản vay.
- XNA và XAP trong NAME_CASH_LOAN_PURPOSE có đặc điểm phân bố khác nhau theo loại hợp đồng.
- XNA trong NAME_PAYMENT_TYPE có mối liên hệ với trạng thái hồ sơ vay, nhưng vẫn xuất hiện trong nhóm Approved.
- Mã 365243.0 trong DAYS_FIRST_DRAWING chỉ xuất hiện ở nhóm Approved.
- Tỷ lệ thiếu thông tin có thể tăng đáng kể sau khi loại bỏ các mã quy ước không hợp lệ.
- Không phát hiện chuỗi rỗng tại bốn cột số được kiểm tra trong application_train.
- Có 44,020 khách hàng trong application_train không xuất hiện trong bureau.
- Có 16,454 khách hàng trong application_train không xuất hiện trong previous_application.
- Hai bảng lịch sử chứa các khách hàng ngoài tập application_train.
- Bảng application_train đã được làm sạch với 307,511 dòng và 27 cột.

Phương pháp làm sạch được lựa chọn dựa trên kết quả kiểm chứng dữ liệu, ý nghĩa nghiệp vụ và mục tiêu phân tích rủi ro tín dụng.

Dữ liệu gốc được bảo toàn trong schema stg. Cả ba bảng sạch đã được tạo trong schema dbo với tổng cộng 3,694,153 dòng và 77 cột, bao gồm 17 biến dẫn xuất. Các kiểm tra đã thực hiện đạt yêu cầu trong phạm vi hiện tại.

Sau khi hoàn thành các kiểm chứng bổ sung tại mục 5.10, dữ liệu lịch sử sẽ được tổng hợp về một dòng trên mỗi khách hàng để xây dựng Data Mart, tránh nhân bản dữ liệu khi JOIN và bảo toàn toàn bộ 307,511 khách hàng thuộc tập application_train.

Giai đoạn tiếp theo là hoàn thành hai kiểm chứng bổ sung ở mục 5.10, sau đó thực hiện Data Aggregation và xây dựng Data Mart phục vụ phân tích. Trong dự án, Default Rate là tỷ lệ TARGET = 1 (khó khăn thanh toán theo định nghĩa Home Credit), không phải tỷ lệ vỡ nợ pháp lý.
