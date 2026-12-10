# Home Credit Default Risk Analysis

> Dự án phân tích rủi ro tín dụng khách hàng bằng SQL Server, Python và Power BI.

![SQL Server](https://img.shields.io/badge/SQL_Server-Database-CC2927)
![Python](https://img.shields.io/badge/Python-Analysis-3776AB)
![Power BI](https://img.shields.io/badge/Power_BI-Dashboard-F2C811)
![DAX](https://img.shields.io/badge/DAX-Data_Modeling-0078D4)
![Git](https://img.shields.io/badge/Git-Version_Control-F05032)

## 1. Tổng quan dự án

### Bối cảnh

Phân tích rủi ro tín dụng giúp các tổ chức tài chính nhận diện
những nhóm khách hàng có nguy cơ gặp khó khăn thanh toán,
đánh giá chất lượng danh mục và hỗ trợ quản trị rủi ro.

Dự án sử dụng bộ dữ liệu Home Credit Default Risk để thực hiện
quy trình phân tích dữ liệu End-to-End, từ làm sạch, tổng hợp,
phân tích nghiệp vụ đến phân tầng rủi ro và xây dựng Dashboard.

### Mục tiêu

- Phân tích tổng quan danh mục tín dụng.
- Xác định các yếu tố có liên hệ với rủi ro tín dụng.
- Phân tích đặc điểm tài chính và lịch sử vay của khách hàng.
- Xây dựng hệ thống điểm rủi ro dựa trên bộ quy tắc.
- Phân tầng khách hàng và đánh giá mức độ tập trung rủi ro.
- Xây dựng Dashboard tương tác phục vụ phân tích nghiệp vụ.

### Kết quả nổi bật

| Chỉ tiêu               |   Kết quả |
| :--------------------- | --------: |
| Tổng số bản ghi nguồn  | 3.694.153 |
| Tổng số khách hàng     |   307.511 |
| Default Customers      |    24.825 |
| Portfolio Default Rate |     8,07% |
| Tổng giá trị tín dụng  | 184,21 tỷ |
| Scoring Coverage       |    85,39% |
| High Risk Default Rate |    34,75% |
| High Risk Lift         |  4,30 lần |
| ROC-AUC                |    0,6777 |
| Gini                   |    35,53% |
| KS                     |    26,02% |
| Power BI Dashboard     |   4 trang |
| DAX Measures           |        52 |

Các giá trị tài chính sử dụng đơn vị của bộ dữ liệu nguồn,
không quy đổi sang VND.

---

## 2. Công cụ sử dụng

| Công cụ               | Mục đích                              |
| :-------------------- | :------------------------------------ |
| SQL Server            | Lưu trữ, làm sạch và tổng hợp dữ liệu |
| SQL                   | Truy vấn và phân tích nghiệp vụ       |
| Python                | EDA, thống kê và đánh giá Risk Score  |
| Pandas, NumPy         | Xử lý và tính toán dữ liệu            |
| Matplotlib, Seaborn   | Trực quan hóa dữ liệu                 |
| SQLAlchemy, PyODBC    | Kết nối cơ sở dữ liệu                 |
| Scikit-learn          | Đánh giá khả năng phân hóa Risk Score |
| Power BI, Power Query | Mô hình hóa và trực quan hóa          |
| DAX                   | Xây dựng các chỉ tiêu phân tích       |
| Git, GitHub           | Quản lý phiên bản mã nguồn            |

---

## 3. Nguồn dữ liệu

Nguồn: [Home Credit Default Risk - Kaggle](https://www.kaggle.com/competitions/home-credit-default-risk/data)

| Dataset              |       Số dòng | Số cột | Nội dung                              |
| :------------------- | ------------: | -----: | :------------------------------------ |
| application_train    |       307.511 |    122 | Thông tin hồ sơ vay hiện tại          |
| bureau               |     1.716.428 |     17 | Lịch sử tín dụng tại các tổ chức khác |
| previous_application |     1.670.214 |     37 | Lịch sử đăng ký vay                   |
| **Tổng cộng**        | **3.694.153** |        |                                       |

Biến mục tiêu TARGET:

- TARGET = 0: Không thuộc nhóm khó khăn thanh toán.
- TARGET = 1: Thuộc nhóm khó khăn thanh toán theo định nghĩa
  của bộ dữ liệu.

Trong dự án, Default được sử dụng để biểu thị TARGET = 1.
Default Rate là tỷ lệ quan sát được, không phải xác suất
vỡ nợ dự báo (PD).

Chi tiết: [Data Dictionary](docs/02_data_dictionary.md)

---

## 4. Quy trình triển khai

```mermaid
flowchart TD
    A[Raw CSV Data] --> B[SQL Server Staging]
    B --> C[Data Cleaning]
    C --> D[Data Aggregation]
    D --> E[SQL Business Analysis]
    D --> F[Python EDA]
    E --> G[Rule-based Risk Scoring]
    F --> G
    G --> H[Risk Score Evaluation]
    D --> I[Power BI Data Modeling]
    G --> I
    I --> J[DAX Measures]
    J --> K[Power BI Dashboard]
    H --> L[Business Insights]
    K --> L
```

### 4.1. Data Cleaning

Các công việc chính:

- Kiểm tra dữ liệu thiếu, trùng lặp và kiểu dữ liệu.
- Xử lý giá trị bất thường và giá trị sentinel.
- Chuẩn hóa các trường tài chính và thời gian.
- Tạo các biến phân tích và cờ nhận diện dữ liệu bất thường.
- Thiết lập Primary Key và Index.
- Kiểm tra chất lượng dữ liệu sau xử lý.

Một số vấn đề phát hiện:

| Vấn đề                          | Số bản ghi | Phương pháp xử lý               |
| :------------------------------ | ---------: | :------------------------------ |
| DAYS_EMPLOYED bất thường        |     55.374 | Chuyển NULL và tạo cờ nhận diện |
| Thu nhập vượt P99               |      3.014 | Đánh dấu, giữ nguyên dữ liệu    |
| Dư nợ âm                        |      8.418 | Tạo biến dư nợ không âm         |
| Thiếu thông tin dư nợ           |    257.669 | Giữ NULL                        |
| Giá trị đăng ký vay không dương |    392.402 | Không tính tỷ lệ tài chính      |

Chi tiết: [Data Cleaning Log](docs/03_cleaning_log.md)

### 4.2. Data Aggregation & Data Modeling

Tổng hợp hai bảng lịch sử về cấp độ khách hàng
để tránh nhân bản dữ liệu khi kết nối các bảng.

| Bảng sau xử lý    | Số dòng |
| :---------------- | ------: |
| application_train | 307.511 |
| bureau_agg        | 305.811 |
| prev_agg          | 338.857 |

```mermaid
flowchart LR
    A[application_train]
    B[bureau_agg]
    C[prev_agg]

    A <-->|1:1| B
    A <-->|1:1| C
```

Mô hình Power BI sử dụng ba bảng độc lập,
liên kết thông qua khóa sk_id_curr.

Các chỉ tiêu danh mục được tính trong phạm vi
307.511 khách hàng thuộc application_train.

### 4.3. SQL Business Analysis

| Nhóm phân tích        | Nội dung                                             |
| :-------------------- | :--------------------------------------------------- |
| Portfolio Overview    | Quy mô danh mục, Default Rate, loại hợp đồng         |
| Customer Demographics | Tuổi, thu nhập, học vấn, đặc điểm khách hàng         |
| Financial Risk        | CTI, ATI, External Score, thời gian làm việc         |
| Previous Application  | Tần suất vay, Approval Rate, Rejection Rate          |
| Bureau Analysis       | Dư nợ, quá hạn, Debt Ratio, Credit Recency           |
| Risk Segmentation     | Risk Score, Risk Tier, Risk Lift, Risk Concentration |

Mã nguồn: [SQL Business Analysis](sql/05_analysis/)

### 4.4. Python EDA

- Phân tích thống kê mô tả và phân phối dữ liệu.
- Phân tích mất cân bằng TARGET.
- Phân tích Outliers bằng IQR.
- Pearson và Spearman Correlation.
- Histogram, Boxplot và Correlation Heatmap.
- Phân tích các yếu tố rủi ro tín dụng.
- Đánh giá Risk Score bằng ROC-AUC, Gini, KS,
  Cumulative Gains và Lift.

Notebook:

- [Data Overview](notebooks/01_data_overview.ipynb)
- [Exploratory Data Analysis](notebooks/02_eda.ipynb)

---

## 5. Hệ thống điểm và phân tầng rủi ro

### 5.1. Rule-based Risk Scoring

Hệ thống điểm được xây dựng dựa trên năm yếu tố:

| Yếu tố                    | Điểm tối đa |
| :------------------------ | ----------: |
| External Score            |          30 |
| Overdue Credits           |          30 |
| Historical Rejection Rate |          20 |
| Debt-to-Credit Ratio      |          15 |
| Annuity-to-Income Ratio   |           5 |
| **Tổng cộng**             |     **100** |

Công thức:

**Normalized Risk Score = (Raw Risk Score / Available Max Score) \* 100**

**Score Coverage = (Available Max Score / 100) \* 100%**

Khách hàng có Score Coverage dưới 70% hoặc không xác định
được điểm sẽ thuộc nhóm Insufficient Information.

### 5.2. Kết quả phân tầng

| Risk Tier                |   Customers |   Defaults | Default Rate | Risk Lift |
| :----------------------- | ----------: | ---------: | -----------: | --------: |
| Very Low Risk            |     141.273 |      6.134 |        4,34% |      0,54 |
| Low Risk                 |      99.108 |      9.671 |        9,76% |      1,21 |
| Medium Risk              |      21.073 |      4.137 |       19,63% |      2,43 |
| High Risk                |       1.110 |        380 |       34,23% |      4,24 |
| Very High Risk           |          21 |         13 |       61,90% |      7,67 |
| Insufficient Information |      44.926 |      4.490 |        9,99% |      1,24 |
| **Tổng cộng**            | **307.511** | **24.825** |    **8,07%** |  **1,00** |

Default Rate tăng từ 4,34% lên 61,90% qua năm tầng
rủi ro đủ điều kiện chấm điểm.

Risk Lift = Segment Default Rate / Portfolio Default Rate.

### 5.3. Đánh giá Risk Score

| Chỉ tiêu         | Kết quả |
| :--------------- | ------: |
| Scored Customers | 262.585 |
| Scoring Coverage |  85,39% |
| ROC-AUC          |  0,6777 |
| Gini             |  35,53% |
| KS               |  26,02% |

Hệ thống điểm có khả năng phân hóa rủi ro tốt hơn
xếp hạng ngẫu nhiên trên tập dữ liệu đánh giá.

Kết quả được đánh giá trong mẫu (In-sample),
chưa được kiểm định trên tập dữ liệu độc lập.

---

## 6. Power BI Dashboard

Dashboard gồm 4 trang báo cáo tương tác, sử dụng
52 DAX Measures được tổ chức thành các Display Folders.

Các kỹ thuật chính:

- Kết nối SQL Server và Parameter hóa nguồn dữ liệu.
- Data Modeling và Relationships.
- Calculated Columns và DAX Measures.
- Slicers, Filter Context và Tooltips.
- Conditional Formatting.
- Page Navigation.
- Portfolio Baseline và Risk Lift.

### 6.1. Portfolio Overview

Tổng quan danh mục tín dụng, quy mô khách hàng,
Default Rate, giá trị tín dụng và cơ cấu khoản vay.

![Portfolio Overview](docs/images/01_portfolio_overview.png)

### 6.2. Customer & Financial Risk

Phân tích đặc điểm khách hàng, thu nhập, học vấn,
thời gian làm việc, External Score, CTI và ATI.

![Customer Financial Risk](docs/images/02_customer_financial_risk.png)

### 6.3. Credit History Analysis

Phân tích lịch sử đăng ký vay, tỷ lệ xét duyệt,
tỷ lệ từ chối, dư nợ, khoản quá hạn và Credit Recency.

![Credit History Analysis](docs/images/03_credit_history.png)

### 6.4. Risk Segmentation

Phân tầng khách hàng, Scoring Coverage, Risk Lift,
Default Contribution và mức độ tập trung rủi ro.

![Risk Segmentation](docs/images/04_risk_segmentation.png)

File báo cáo: [Credit_Risk_Dashboard.pbix](powerbi/Credit_Risk_Dashboard.pbix)

Có thể mở file bằng Power BI Desktop để xem và tương tác
với dữ liệu đã Import mà không cần kết nối SQL Server ngay.

---

## 7. Key Business Insights

| Phát hiện            | Kết quả và hàm ý                                                                    |
| :------------------- | :---------------------------------------------------------------------------------- |
| Rủi ro toàn danh mục | Default Rate đạt 8,07% trên 307.511 khách hàng                                      |
| Loại hợp đồng        | Cash Loans có Default Rate 8,35%, cao hơn Revolving Loans (5,48%)                   |
| Độ tuổi              | Default Rate giảm từ 12,35% ở nhóm dưới 25 tuổi xuống 3,74% ở nhóm từ 65 tuổi       |
| External Score       | Default Rate giảm từ 18,84% xuống 1,76% qua các khoảng EXT_SOURCE_2                 |
| Lịch sử từ chối      | Nhóm Rejection Rate từ 75% đến dưới 100% có Default Rate 18,53%                     |
| Khoản quá hạn        | Nhóm từ 3 khoản quá hạn trở lên có Default Rate 58,62%                              |
| Debt Ratio           | Nhóm có Debt Ratio trên 100% có Default Rate 18,50%                                 |
| High Risk            | 1.131 khách hàng có Default Rate kết hợp 34,75%, cao gấp 4,30 lần danh mục          |
| Risk Concentration   | Nhóm Medium Risk trở lên chiếm 7,22% khách hàng nhưng đóng góp 18,25% tổng Defaults |
| Missing Information  | 14,61% khách hàng không đủ thông tin chấm điểm, có Default Rate 9,99%               |

### Hàm ý nghiệp vụ

- Kết hợp nhiều nguồn dữ liệu để phân tích rủi ro tín dụng.
- Chú trọng External Score, lịch sử quá hạn và tỷ lệ dư nợ.
- Phân biệt Default Rate với mức độ đóng góp vào tổng Defaults.
- Theo dõi riêng nhóm khách hàng thiếu thông tin.
- Thận trọng với các nhóm có quy mô mẫu nhỏ.

Chi tiết: [Business Insights](docs/04_insights.md)

---

## 8. Dữ liệu mẫu (Sample Dataset)

Để người xem có thể kiểm thử quy trình mà không cần tải
toàn bộ 3,69 triệu bản ghi, dự án xây dựng bộ dữ liệu mẫu
gồm 1.000 khách hàng.

### Phương pháp lấy mẫu

- Stratified Sampling theo TARGET.
- Sử dụng HASHBYTES và ROW_NUMBER để tái lập kết quả.
- Chọn 920 Non-default và 80 Default.
- Lấy toàn bộ lịch sử tương ứng từ ba bảng Staging.
- Sử dụng Python xuất dữ liệu thành CSV.

### Kết quả

| File                            |    Số dòng | Số cột |
| :------------------------------ | ---------: | -----: |
| application_train_sample.csv    |      1.000 |    122 |
| bureau_sample.csv               |      4.783 |     17 |
| previous_application_sample.csv |      4.530 |     37 |
| **Tổng cộng**                   | **10.313** |        |

### Kiểm tra chất lượng

| Chỉ tiêu          | Full Dataset | Sample Dataset |
| :---------------- | -----------: | -------------: |
| Total Customers   |      307.511 |          1.000 |
| Default Rate      |        8,07% |          8,00% |
| Bureau Coverage   |       85,69% |         87,40% |
| Previous Coverage |       94,65% |         93,40% |

- Không có khóa khách hàng trùng lặp trong Application.
- Không có khóa khách hàng không khớp trong hai bảng lịch sử.
- Giữ nguyên cấu trúc cột của dữ liệu nguồn.

Dữ liệu mẫu có dung lượng khoảng 2,03 MiB,
phục vụ kiểm thử quy trình, không đảm bảo đại diện
cho toàn bộ phân phối của dữ liệu gốc.

- [Sample Dataset](data/sample/)
- [SQL Sampling](sql/06_create_sample.sql)
- [Python Export & Validation](notebooks/03_export_sample.ipynb)

Việc chia sẻ dữ liệu mẫu và file PBIX chứa dữ liệu Import
phải tuân thủ điều khoản sử dụng dữ liệu của Kaggle.

---

## 9. Cấu trúc thư mục

```text
credit-risk-analysis/
│
├── data/
│   ├── raw/                         # Dữ liệu gốc (local)
│   └── sample/
│       ├── application_train_sample.csv
│       ├── bureau_sample.csv
│       └── previous_application_sample.csv
│
├── docs/
│   ├── images/                      # Ảnh Dashboard
│   ├── 01_problem_statement.md
│   ├── 02_data_dictionary.md
│   ├── 03_cleaning_log.md
│   └── 04_insights.md
│
├── notebooks/
│   ├── 01_data_overview.ipynb
│   ├── 02_eda.ipynb
│   └── 03_export_sample.ipynb
│
├── powerbi/
│   └── Credit_Risk_Dashboard.pbix
│
├── sql/
│   ├── 01_create_schema.sql
│   ├── 02_load_staging.sql
│   ├── 03_clean.sql
│   ├── 04_aggregation.sql
│   ├── 05_analysis/
│   │   ├── 01_portfolio_overview.sql
│   │   ├── 02_customer_demographics.sql
│   │   ├── 03_financial_risk.sql
│   │   ├── 04_previous_application.sql
│   │   ├── 05_bureau_analysis.sql
│   │   └── 06_risk_segmentation.sql
│   └── 06_create_sample.sql
│
├── .gitignore
├── requirements.txt
└── README.md
```

---

## 10. Hướng dẫn chạy dự án

### Bước 1: Chuẩn bị môi trường

- SQL Server và SQL Server Management Studio (SSMS).
- Python và VS Code hoặc Jupyter Notebook.
- ODBC Driver 17 for SQL Server.
- Power BI Desktop.
- Git.

Clone Repository hoặc tải mã nguồn về máy,
sau đó mở Terminal tại thư mục gốc dự án.

Cài đặt các thư viện Python:

```bash
pip install -r requirements.txt
```

### Bước 2: Chuẩn bị dữ liệu

Có thể lựa chọn một trong hai phương án:

**Phương án A - Dữ liệu đầy đủ**

Tải ba file CSV từ
[Kaggle](https://www.kaggle.com/competitions/home-credit-default-risk/data)
và đặt vào thư mục data/raw:

- application_train.csv
- bureau.csv
- previous_application.csv

**Phương án B - Dữ liệu mẫu**

Sử dụng ba file trong thư mục data/sample
nếu được cung cấp trong Repository.

Sao chép vào một thư mục kiểm thử riêng và đổi tên:

| Tên file mẫu                    | Tên file dùng để nạp SQL |
| :------------------------------ | :----------------------- |
| application_train_sample.csv    | application_train.csv    |
| bureau_sample.csv               | bureau.csv               |
| previous_application_sample.csv | previous_application.csv |

Nên sử dụng database riêng có tên CreditRisk_Sample
để tránh ghi đè dữ liệu đầy đủ.

### Bước 3: Khởi tạo và xử lý dữ liệu SQL Server

Mở SSMS và kết nối SQL Server.

Cập nhật tên database và đường dẫn BULK INSERT
trong SQL Scripts phù hợp với môi trường sử dụng.

Đảm bảo tài khoản dịch vụ SQL Server có quyền đọc
thư mục chứa các file CSV.

Chạy các file theo thứ tự:

| Thứ tự | File                 | Chức năng                             |
| -----: | :------------------- | :------------------------------------ |
|      1 | 01_create_schema.sql | Khởi tạo database và cấu trúc dữ liệu |
|      2 | 02_load_staging.sql  | Nạp CSV vào Staging                   |
|      3 | 03_clean.sql         | Làm sạch dữ liệu                      |
|      4 | 04_aggregation.sql   | Tổng hợp theo khách hàng              |
|      5 | 05_analysis/         | Chạy các truy vấn phân tích           |

Nếu sử dụng CreditRisk_Sample, cần cập nhật các câu lệnh USE
và tên database được tham chiếu trong mã nguồn.

### Bước 4: Chạy Python Notebooks

Mở các Notebook theo thứ tự:

1. notebooks/01_data_overview.ipynb
2. notebooks/02_eda.ipynb

Cập nhật các thông tin kết nối:

- Server Name.
- Database Name.
- Username.
- Password.
- ODBC Driver.

Đối với Notebook đọc CSV trực tiếp, cập nhật đường dẫn
đến thư mục chứa bộ dữ liệu đang sử dụng.

Có thể sử dụng getpass hoặc biến môi trường
để nhập mật khẩu an toàn khi chạy.

Không lưu mật khẩu thật vào mã nguồn.

### Bước 5: Mở Power BI Dashboard

Mở file:

powerbi/Credit_Risk_Dashboard.pbix

Để xem báo cáo có sẵn, không cần Refresh dữ liệu.

Để kết nối với SQL Server trên máy cá nhân:

1. Chọn Transform Data.
2. Chọn Manage Parameters hoặc Edit Parameters.
3. Cập nhật ServerName và DatabaseName.
4. Cấu hình thông tin xác thực SQL Server.
5. Chọn Close & Apply.
6. Refresh dữ liệu.

Khi chạy với dữ liệu mẫu, các KPI sẽ khác kết quả
trên Dashboard sử dụng dữ liệu đầy đủ.

### Bước 6: Tạo lại dữ liệu mẫu (không bắt buộc)

Sau khi nạp và làm sạch dữ liệu đầy đủ:

1. Chạy sql/06_create_sample.sql.
2. Mở notebooks/03_export_sample.ipynb.
3. Cập nhật thông tin kết nối SQL Server.
4. Chạy toàn bộ các Cell.
5. Kiểm tra ba file CSV trong data/sample.

Bước này không cần thực hiện nếu chỉ sử dụng
bộ dữ liệu mẫu đã được cung cấp.

---

## 11. Hạn chế của dự án

- TARGET phản ánh khó khăn thanh toán theo định nghĩa
  của bộ dữ liệu, không nhất thiết là vỡ nợ pháp lý.
- Risk Score sử dụng trọng số và ngưỡng xác định thủ công.
- Chưa thực hiện Out-of-sample và Out-of-time Validation.
- Một số nhóm rủi ro có quy mô mẫu nhỏ.
- Dữ liệu thiếu có thể ảnh hưởng đến khả năng so sánh điểm.
- Tương quan không chứng minh quan hệ nhân quả.
- Chưa đánh giá Calibration và Fairness.
- Hệ thống điểm không được sử dụng trực tiếp cho
  quyết định cấp tín dụng thực tế.

---

## 12. Kỹ năng thể hiện

| Nhóm kỹ năng      | Nội dung                                                       |
| :---------------- | :------------------------------------------------------------- |
| SQL               | JOIN, CTE, Window Functions, Aggregation, Index, Data Cleaning |
| Python            | Pandas, NumPy, EDA, Correlation, Statistical Visualization     |
| Power BI          | Data Modeling, Power Query, DAX, Filter Context, Dashboard     |
| Data Quality      | Missing Values, Outliers, Data Validation, Stratified Sampling |
| Business Analysis | KPI, Credit Risk, Risk Segmentation, Business Insights         |
| Git & GitHub      | Version Control, Documentation, Repository Management          |

---

## 13. Kết luận

Dự án thể hiện khả năng triển khai quy trình phân tích
dữ liệu End-to-End, từ xử lý hơn 3,69 triệu bản ghi nguồn,
phân tích rủi ro của 307.511 khách hàng đến xây dựng
hệ thống điểm và Dashboard tương tác.

Trọng tâm của dự án là chất lượng dữ liệu,
tính nhất quán giữa SQL, Python và Power BI,
tư duy phân tích nghiệp vụ và khả năng truyền đạt
kết quả thông qua trực quan hóa.

---

**Loại dự án:** Personal Project - Data Analytics Portfolio

**Lĩnh vực:** Banking & Financial Services - Credit Risk Analytics

**Công nghệ:** SQL Server | Python | Power BI | DAX | Git
