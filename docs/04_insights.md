# Business Insights - Home Credit Default Risk

## 1. Portfolio Overview

### 1.1. Quy mô và rủi ro danh mục tín dụng

- Tổng số khách hàng: 307,511.
- Số khách hàng TARGET = 1: 24,825.
- Số khách hàng TARGET = 0: 282,686.
- Default Rate: 8.0729%.
- Tổng giá trị tín dụng: 184,207,084,195.50.
- Giá trị tín dụng trung bình: 599,025.999705.
- Thu nhập trung bình: 168,797.919297.
- Khoản trả định kỳ trung bình: 27,108.573909.

Default Rate 8.0729% được sử dụng làm mức tham chiếu
(Baseline) để so sánh rủi ro giữa các nhóm khách hàng
trong những phân tích tiếp theo.

### 1.2. Rủi ro theo loại hợp đồng vay

| Chỉ tiêu                    |     Cash loans | Revolving loans |
| :-------------------------- | -------------: | --------------: |
| Tổng khách hàng             |        278,232 |          29,279 |
| TARGET = 1                  |         23,221 |           1,604 |
| Tỷ trọng khách hàng         |       90.4787% |         9.5213% |
| Default Rate                |        8.3459% |         5.4783% |
| Risk Lift                   |       1.033821 |        0.678609 |
| Giá trị tín dụng trung bình | 627,965.732537 |  324,017.982171 |

**Business Insights:**

- Cash loans chiếm phần lớn quy mô danh mục tín dụng.
- Default Rate của Cash loans cao gấp khoảng 1.52 lần
  Revolving loans.
- Rủi ro của Cash loans cao hơn mức chung khoảng 3.38%.
- Rủi ro của Revolving loans thấp hơn mức chung khoảng 32.14%.
- Cash loans là nhóm cần ưu tiên phân tích sâu hơn
  do có quy mô lớn và tỷ lệ rủi ro cao hơn.

### 1.3. Phân phối giá trị tín dụng

| Chỉ tiêu           |           Giá trị |
| :----------------- | ----------------: |
| Minimum            |            45,000 |
| P25                |           270,000 |
| Median (P50)       |           513,531 |
| Average            |    599,025.999705 |
| P75                |           808,650 |
| P95                |         1,350,000 |
| Maximum            |         4,050,000 |
| Standard Deviation | 402,490.776995531 |

**Business Insights:**

- Khoảng 50% hồ sơ có giá trị tín dụng nằm trong
  khoảng từ 270,000 đến 808,650.
- Giá trị trung bình cao hơn trung vị khoảng 16.65%,
  gợi ý phân phối có xu hướng lệch phải.
- Giá trị tín dụng lớn nhất cao gấp 90 lần giá trị nhỏ nhất.
- Giá trị tín dụng có mức độ phân tán tương đối lớn.
- Cần sử dụng cả Mean và Median khi phân tích
  giá trị tín dụng để hạn chế ảnh hưởng của ngoại lệ.

### 1.4. Mức độ mất cân bằng TARGET

| Chỉ tiêu                    |         TARGET = 0 |        TARGET = 1 |
| :-------------------------- | -----------------: | ----------------: |
| Tổng khách hàng             |            282,686 |            24,825 |
| Tỷ trọng khách hàng         |           91.9271% |           8.0729% |
| Tổng giá trị tín dụng       | 170,360,232,246.00 | 13,846,851,949.50 |
| Tỷ trọng tín dụng           |           92.4830% |           7.5170% |
| Giá trị tín dụng trung bình |     602,648.282001 |    557,778.527673 |
| Thu nhập trung bình         |     169,077.722265 |    165,611.760906 |
| Credit-to-Income Ratio TB   |           3.963832 |          3.887521 |

**Business Insights:**

- Dữ liệu TARGET mất cân bằng với tỷ lệ khoảng 11.39:1
  giữa nhóm TARGET = 0 và TARGET = 1.
- Nhóm TARGET = 1 chiếm 8.0729% số khách hàng
  và 7.5170% tổng giá trị tín dụng.
- Nhóm TARGET = 1 có giá trị tín dụng trung bình thấp hơn
  nhóm TARGET = 0.
- Credit-to-Income Ratio trung bình của nhóm TARGET = 1
  cũng thấp hơn nhóm TARGET = 0.
- Chưa thể kết luận rủi ro tín dụng chỉ dựa trên
  giá trị khoản vay hoặc tỷ lệ khoản vay trên thu nhập.
- Cần phân tích kết hợp nhiều yếu tố tài chính,
  nhân khẩu học và lịch sử tín dụng.

## 2. Customer Demographics

### 2.1. Credit Risk by Age Group

| Age Group | Customers | Defaults | Default Rate | Risk Lift |
| :-------- | --------: | -------: | -----------: | --------: |
| Under 25  |    11,993 |    1,481 |     12.3489% |  1.529673 |
| 25-34     |    72,267 |    7,718 |     10.6798% |  1.322928 |
| 35-44     |    84,310 |    7,085 |      8.4035% |  1.040955 |
| 45-54     |    70,109 |    4,952 |      7.0633% |  0.874940 |
| 55-64     |    60,672 |    3,284 |      5.4127% |  0.670481 |
| 65+       |     8,160 |      305 |      3.7377% |  0.463000 |

#### Financial Characteristics

| Age Group |    Avg Credit | Median Credit |    Avg Income | Credit/Income |
| :-------- | ------------: | ------------: | ------------: | ------------: |
| Under 25  | 414126.515925 |        288873 | 145216.635654 |      2.979713 |
| 25-34     | 541963.705986 |        450000 | 172004.757154 |      3.494434 |
| 35-44     | 637658.315846 |        545040 | 180442.644959 |      3.962342 |
| 45-54     | 661418.861679 |      571486.5 | 175528.898787 |      4.236679 |
| 55-64     | 620849.443952 |        540000 | 152369.208855 |      4.552765 |
| 65+       | 278653.027389 |        247275 | 119062.066544 |      2.627436 |

#### Business Insights

- Default Rate giảm dần khi độ tuổi tăng lên.
- Nhóm dưới 25 tuổi có Default Rate cao nhất,
  đạt 12.3489%, cao hơn mức chung khoảng 52.97%.
- Nhóm 25-34 có số khách hàng TARGET = 1 lớn nhất,
  với 7,718 khách hàng.
- Nhóm 35-44 chiếm tỷ trọng khách hàng lớn nhất,
  đạt 27.4169%, đồng thời có thu nhập trung bình cao nhất.
- Nhóm 45-54 có giá trị tín dụng trung bình cao nhất.
- Nhóm 55-64 có Credit-to-Income Ratio trung bình
  cao nhất nhưng Default Rate thấp hơn mức chung.
- Giá trị tín dụng trung bình cao hơn trung vị
  ở tất cả các nhóm tuổi.
- Không thể đánh giá rủi ro chỉ dựa trên độ tuổi
  hoặc tỷ lệ khoản vay trên thu nhập.

#### Further Analysis

- Phân tích kết hợp độ tuổi và loại thu nhập.
- Phân tích kết hợp độ tuổi và nghề nghiệp.
- Kiểm tra sự khác biệt về lịch sử tín dụng
  giữa các nhóm tuổi.
- Phân tích tác động của các yếu tố tài chính
  trong từng phân khúc khách hàng.
- Kiểm chứng các giả thuyết bằng phân tích đa biến.

#### Limitations

- Kết quả thể hiện mối liên hệ thống kê,
  không chứng minh quan hệ nhân quả.
- TARGET = 1 phản ánh khó khăn trong thanh toán
  theo định nghĩa của bộ dữ liệu.
- Không sử dụng riêng độ tuổi để đưa ra quyết định
  chấp thuận hoặc từ chối cấp tín dụng.

**SQL Source:**
[02_customer_demographics.sql](../sql/05_analysis/02_customer_demographics.sql)

### 2.2. Credit Risk by Gender

- Nữ chiếm 65.8344% tổng số khách hàng.
- Default Rate của nam là 10.1419%, nữ là 6.9993%.
- Risk Lift của nam là 1.256295 và nữ là 0.867017.
- Nam có thu nhập trung bình cao hơn nhưng tỷ lệ
  khó khăn trong thanh toán cũng cao hơn.
- Nữ có Credit-to-Income và Annuity-to-Income Ratio
  trung bình cao hơn nam.
- Có 4 khách hàng thiếu thông tin giới tính.

### 2.3. Credit Risk by Education Level

| Education                     | Customers | Default Rate | Risk Lift |
| :---------------------------- | --------: | -----------: | --------: |
| Lower secondary               |      3816 |     10.9277% |  1.353627 |
| Secondary / secondary special |    218391 |      8.9399% |  1.107402 |
| Incomplete higher             |     10277 |      8.4850% |  1.051046 |
| Higher education              |     74863 |      5.3551% |  0.663346 |
| Academic degree               |       164 |      1.8293% |  0.226594 |

**Business Insights:**

- Default Rate có xu hướng giảm khi trình độ học vấn tăng.
- Thu nhập trung bình và trung vị tăng theo trình độ học vấn.
- Secondary chiếm 71.0189% tổng khách hàng
  và khoảng 78.65% tổng TARGET = 1.
- Higher education có tỷ lệ rủi ro thấp hơn
  mức chung khoảng 33.67%.
- Academic degree chỉ có 164 khách hàng,
  cần thận trọng khi diễn giải.

### 2.4. Credit Risk by Family Status

- Married chiếm 63.8780% tổng khách hàng.
- Civil marriage có Default Rate cao nhất: 9.9446%.
- Single / not married có Default Rate là 9.8077%.
- Married có Default Rate là 7.5599%,
  thấp hơn mức chung.
- Widow có Default Rate thấp nhất trong các nhóm
  có quy mô mẫu đáng kể: 5.8242%.
- Nhóm Married có Credit-to-Income Ratio cao nhất
  nhưng tỷ lệ rủi ro thấp hơn mức chung.
- Nhóm Unknown chỉ có 2 khách hàng.
- Thu nhập khai báo trên mỗi thành viên không đồng nghĩa
  với thu nhập bình quân đầu người thực tế của hộ gia đình.

### 2.5. Credit Risk by Income Type

| Income Type          | Customers | Default Rate | Risk Lift |
| :------------------- | --------: | -----------: | --------: |
| Working              |    158774 |      9.5885% |  1.187738 |
| Commercial associate |     71617 |      7.4843% |  0.927086 |
| State servant        |     21703 |      5.7550% |  0.712876 |
| Pensioner            |     55362 |      5.3864% |  0.667217 |

**Business Insights:**

- Working chiếm 51.6320% tổng khách hàng và khoảng
  61.33% tổng TARGET = 1.
- Commercial associate có thu nhập trung bình
  cao nhất trong bốn nhóm chính.
- State servant có thời gian làm việc trung bình
  khoảng 9.45 năm và Default Rate thấp hơn mức chung.
- Pensioner có Default Rate thấp nhất
  trong bốn nhóm chính.
- Có 55,374 hồ sơ chứa cờ Employment Anomaly,
  gồm 55,352 Pensioner và 22 Unemployed.
- Employment Coverage của Pensioner chỉ đạt 0.0181%.
- Không diễn giải thời gian làm việc trung bình
  của Pensioner như một giá trị đại diện toàn nhóm.
- Maternity leave, Unemployed, Businessman và Student
  có quy mô mẫu quá nhỏ để đưa ra kết luận đáng tin cậy.

### 2.6. Credit Risk by Occupation

| Occupation           | Customers | Default Rate | Risk Lift |
| :------------------- | --------: | -----------: | --------: |
| Low-skill Laborers   |      2093 |     17.1524% |  2.124695 |
| Drivers              |     18603 |     11.3261% |  1.402985 |
| Waiters/barmen staff |      1348 |     11.2760% |  1.396771 |
| Security staff       |      6721 |     10.7424% |  1.330683 |
| Laborers             |     55186 |     10.5788% |  1.310408 |

**Business Insights:**

- Low-skill Laborers có Default Rate cao nhất,
  gấp khoảng 2.12 lần mức chung.
- Laborers đóng góp 23.5166% tổng TARGET = 1.
- Sales staff đóng góp 12.4552% tổng TARGET = 1.
- Accountants có Default Rate thấp nhất: 4.8303%.
- Managers có thu nhập trung bình cao nhất.
- Unknown chiếm 31.3455% tổng khách hàng
  và 25.2890% tổng TARGET = 1.
- Thiếu dữ liệu nghề nghiệp là một hạn chế đáng kể.
- Cần xem xét đồng thời Default Rate,
  Risk Lift và Default Contribution.

### 2.7. Housing and Car Ownership Analysis

| Housing Type        |   No Car |  Own Car |
| :------------------ | -------: | -------: |
| Co-op apartment     |  7.8669% |  8.0260% |
| House / apartment   |  8.1847% |  7.0507% |
| Municipal apartment |  8.7293% |  7.9684% |
| Office apartment    |  7.8964% |  4.4177% |
| Rented apartment    | 13.5407% |  9.5618% |
| With parents        | 12.5677% | 10.1068% |

**Business Insights:**

- Khách hàng sở hữu ô tô có Default Rate thấp hơn
  ở 5/6 loại hình nhà ở.
- Rented apartment kết hợp No Car có Default Rate
  cao nhất: 13.5407%, Risk Lift đạt 1.677312.
- House / apartment kết hợp No Car đóng góp
  59.1057% tổng TARGET = 1.
- Office apartment kết hợp Own Car có Default Rate
  thấp nhất: 4.4177%.
- Khách hàng sở hữu ô tô có thu nhập trung bình
  cao hơn trong cả 6 loại hình nhà ở.
- Có 5 khách hàng sở hữu ô tô thiếu dữ liệu tuổi xe.
- Sở hữu ô tô không đồng nghĩa với khả năng thanh toán
  tốt hơn hoặc giá trị tài sản ròng cao hơn.

### 2.8. Multivariate Demographic Analysis

Phân tích kết hợp ba biến:

- Age Group.
- Income Type.
- Education Type.

Kết quả gồm 63 phân khúc có tối thiểu 100 khách hàng.

**Top 5 segments by Default Rate**

| Age      | Income               | Education       | Default Rate |     Lift |
| :------- | :------------------- | :-------------- | -----------: | -------: |
| 25-34    | Working              | Lower secondary |     17.0213% | 2.108451 |
| Under 25 | Working              | Secondary       |     15.6600% | 1.939833 |
| 25-34    | Commercial associate | Lower secondary |     15.3846% | 1.905715 |
| 25-34    | Pensioner            | Secondary       |     14.5833% | 1.806459 |
| 35-44    | Working              | Lower secondary |     14.0845% | 1.744669 |

**Top 5 segments by Default Contribution**

| Age   | Income               | Education | Defaults | Contribution |
| :---- | :------------------- | :-------- | -------: | -----------: |
| 25-34 | Working              | Secondary |     4140 |     16.6767% |
| 35-44 | Working              | Secondary |     4116 |     16.5801% |
| 45-54 | Working              | Secondary |     2721 |     10.9607% |
| 55-64 | Pensioner            | Secondary |     1882 |      7.5811% |
| 35-44 | Commercial associate | Secondary |     1228 |      4.9466% |

**Business Insights:**

- Phân tích kết hợp nhiều đặc điểm giúp phát hiện
  sự khác biệt mà phân tích đơn biến có thể bỏ qua.
- Nhóm 25-34, Working, Lower secondary có
  Default Rate cao nhất: 17.0213%.
- Nhóm 25-34, Working, Secondary có số lượng
  TARGET = 1 lớn nhất: 4,140 khách hàng.
- Hai nhóm Working, Secondary, độ tuổi 25-44
  đóng góp 33.2568% tổng TARGET = 1.
- Phân khúc có Default Rate cao nhất không nhất thiết
  đóng góp nhiều nhất vào tổng TARGET = 1.

### 2.9. Overall Demographic Insights

#### Key Findings

- Rủi ro tín dụng quan sát được có sự khác biệt
  giữa các nhóm nhân khẩu học.
- Độ tuổi, học vấn, nguồn thu nhập và nghề nghiệp
  có mối liên hệ thống kê với TARGET.
- Các nhóm có thu nhập cao hoặc Credit-to-Income Ratio
  thấp không nhất thiết có Default Rate thấp.
- Cần xem xét quy mô phân khúc kết hợp với
  Default Rate và Risk Lift.
- Default Contribution giúp xác định các phân khúc
  đóng góp nhiều nhất vào tổng TARGET = 1.

#### Data Quality Limitations

- 31.3455% khách hàng thiếu dữ liệu nghề nghiệp.
- Có 55,374 hồ sơ được gắn cờ Employment Anomaly.
- Một số phân khúc có quy mô mẫu nhỏ.
- Các chỉ tiêu AVG bỏ qua giá trị NULL.
- Ngưỡng tối thiểu 100 khách hàng được sử dụng
  trong Q6, Q7 và Q8 nhằm hạn chế nhóm quá nhỏ.
- Ngưỡng này không đảm bảo ý nghĩa thống kê.
- Portfolio Baseline vẫn được tính trên toàn bộ
  307,511 khách hàng, kể cả các nhóm bị lọc.

#### Further Analysis

- Phân tích Credit-to-Income Ratio.
- Phân tích Annuity-to-Income Ratio.
- Phân tích thu nhập và giá trị tín dụng.
- Phân tích thời gian làm việc.
- Phân tích External Source Scores.
- Kết hợp lịch sử tín dụng từ Bureau.
- Kết hợp lịch sử hồ sơ vay từ Previous Application.

#### Ethical and Analytical Limitations

- Kết quả là thống kê mô tả, không chứng minh
  quan hệ nhân quả.
- Phân tích đa chiều không thay thế cho mô hình
  thống kê đa biến kiểm soát yếu tố gây nhiễu.
- Không sử dụng các đặc điểm nhân khẩu học
  làm căn cứ duy nhất để chấp thuận hoặc từ chối tín dụng.
- TARGET = 1 phản ánh khó khăn trong thanh toán,
  không đồng nghĩa với vỡ nợ pháp lý.

**SQL Source:**
[02_customer_demographics.sql](../sql/05_analysis/02_customer_demographics.sql)

## 3. Financial Risk Analysis

### 3.1. Income Segmentation Analysis

Phân chia khách hàng thành 5 nhóm thu nhập bằng NTILE(5).

| Income Segment   | Customers | Default Rate | Risk Lift |
| :--------------- | --------: | -----------: | --------: |
| Very Low Income  |     61503 |      8.1882% |  1.014287 |
| Low Income       |     61502 |      8.7526% |  1.084193 |
| Middle Income    |     61502 |      8.4843% |  1.050960 |
| High Income      |     61502 |      8.1526% |  1.009872 |
| Very High Income |     61502 |      6.7868% |  0.840688 |

**Business Insights:**

- Low Income có Default Rate cao nhất.
- Very High Income là nhóm duy nhất có Risk Lift dưới 1.
- Giá trị tín dụng trung bình tăng theo thu nhập.
- Credit-to-Income Ratio giảm từ 5.088312 xuống 2.911804.
- Annuity-to-Income Ratio giảm từ 24.0886% xuống 12.9220%.
- Toàn bộ 3,014 hồ sơ Income Outlier nằm trong Q5.
- Thu nhập lớn nhất đạt 117,000,000.
- Median giúp hạn chế ảnh hưởng của các giá trị ngoại lệ.
- NTILE có thể chia các khách hàng có cùng thu nhập
  vào những nhóm khác nhau.

### 3.2. Credit Amount Segmentation

Phân nhóm giá trị tín dụng bằng PERCENTILE_CONT
kết hợp CASE WHEN.

| Credit Segment | Customers | Default Rate | Risk Lift | Credit % |
| :------------- | --------: | -----------: | --------: | -------: |
| Very Small     |     78421 |      7.2430% |  0.897196 |  8.3836% |
| Small          |     75428 |      9.6834% |  1.199498 | 15.9982% |
| Medium         |     77786 |      9.1610% |  1.134791 | 27.4403% |
| Large          |     61842 |      6.6007% |  0.817638 | 35.2305% |
| Very Large     |     14034 |      4.5105% |  0.558719 | 12.9475% |

**Business Insights:**

- Small Credit có Default Rate cao nhất.
- Small và Medium Credit đóng góp 58.1269%
  tổng TARGET = 1.
- Large và Very Large Credit chiếm 48.1780%
  tổng giá trị tín dụng.
- Very Large Credit có Default Rate thấp nhất
  mặc dù Credit-to-Income Ratio trung bình cao nhất.
- Giá trị khoản vay lớn không đồng nghĩa
  với tỷ lệ khó khăn thanh toán cao hơn.

### 3.3. Credit-to-Income Ratio Analysis

Formula: amt_credit / amt_income

| CTI Segment   | Customers | Default Rate | Risk Lift |
| :------------ | --------: | -----------: | --------: |
| Under 1x      |     14049 |      6.5485% |  0.811174 |
| 1-2x          |     56439 |      7.7039% |  0.954293 |
| 2-3x          |     66165 |      8.6859% |  1.075931 |
| 3-5x          |     86751 |      8.7745% |  1.086915 |
| 5-10x         |     73070 |      7.4873% |  0.927468 |
| 10x and above |     11037 |      6.5869% |  0.815934 |

**Business Insights:**

- Default Rate không tăng tuyến tính theo CTI.
- Nhóm 3-5x có Default Rate cao nhất.
- Nhóm 2-3x và 3-5x đóng góp 53.8127%
  tổng TARGET = 1.
- Nhóm 5-10x chiếm 37.2604% giá trị tín dụng.
- Annuity-to-Income Ratio tăng dần theo CTI.
- Không sử dụng riêng CTI để kết luận mức độ rủi ro.

### 3.4. Annuity-to-Income Ratio Analysis

Formula: amt_annuity / amt_income

| ATI Segment       | Customers | Default Rate | Risk Lift |
| :---------------- | --------: | -----------: | --------: |
| Under 10%         |     54219 |      7.2631% |  0.899696 |
| 10-20%            |    147875 |      8.0095% |  0.992145 |
| 20-30%            |     73970 |      8.7617% |  1.085320 |
| 30-40%            |     23494 |      8.1085% |  1.004406 |
| 40-50%            |      5384 |      8.6367% |  1.069841 |
| 50% and above     |      2557 |      7.5088% |  0.930126 |
| Unknown / Invalid |        12 |      0.0000% |  0.000000 |

**Business Insights:**

- Nhóm 20-30% có Default Rate cao nhất.
- Hai nhóm 10-20% và 20-30% đóng góp 73.8167%
  tổng TARGET = 1.
- Default Rate không tăng tuyến tính theo ATI.
- Giá trị ATI lớn nhất là 1.8760.
- Có 12 hồ sơ thiếu dữ liệu Annuity.
- Có 2,285 Income Outliers thuộc nhóm ATI dưới 10%.
- Giữ nguyên tỷ lệ tính từ dữ liệu gốc,
  không tự ý nhân thêm 12.
- Chưa xác nhận tính tương thích của kỳ thời gian
  giữa khoản trả định kỳ và thu nhập.

### 3.5. Employment Length Analysis

| Employment Segment | Customers | Default Rate | Risk Lift |
| :----------------- | --------: | -----------: | --------: |
| Under 1 year       |     26366 |     11.0711% |  1.371391 |
| 1-3 years          |     61704 |     11.0884% |  1.373539 |
| 3-5 years          |     47271 |      9.6761% |  1.198596 |
| 5-10 years         |     65436 |      7.3904% |  0.915463 |
| 10-20 years        |     38719 |      5.5115% |  0.682719 |
| 20+ years          |     12641 |      4.1927% |  0.519357 |
| Employment Anomaly |     55374 |      5.3996% |  0.668862 |

**Business Insights:**

- Default Rate có xu hướng giảm khi thời gian
  làm việc tăng lên.
- Nhóm 1-3 năm có Default Rate cao nhất.
- Khách hàng làm việc dưới 5 năm đóng góp
  57.7442% tổng TARGET = 1.
- Nhóm 20+ years có rủi ro quan sát được thấp hơn
  mức chung khoảng 48.06%.
- Có 55,374 hồ sơ Employment Anomaly.
- 99.9603% khách hàng trong nhóm Anomaly là Pensioner.
- Cơ cấu nguồn thu nhập có thể là yếu tố gây nhiễu.
- Không kết luận thiếu dữ liệu Employment làm giảm rủi ro.

### 3.6. External Source Scores Analysis

| Score Segment   | EXT_SOURCE_1 | EXT_SOURCE_2 | EXT_SOURCE_3 |
| :-------------- | -----------: | -----------: | -----------: |
| Very Low Score  |     18.2317% |     18.8444% |     20.9439% |
| Low Score       |     10.3121% |     11.6156% |     11.7779% |
| Medium Score    |      6.4229% |      7.7942% |      6.5192% |
| High Score      |      4.1637% |      4.5715% |      3.9989% |
| Very High Score |      2.4551% |      1.7575% |      2.8729% |
| Missing Score   |      8.5195% |      7.8788% |      9.3119% |

**Data Coverage**

| External Source | Missing Customers | Missing % | Coverage % |
| :-------------- | ----------------: | --------: | ---------: |
| EXT_SOURCE_1    |            173378 |  56.3811% |   43.6189% |
| EXT_SOURCE_2    |               660 |   0.2146% |   99.7854% |
| EXT_SOURCE_3    |             60965 |  19.8253% |   80.1747% |

**Business Insights:**

- Cả ba nguồn điểm đều có Default Rate giảm dần
  khi điểm số tăng lên.
- EXT_SOURCE_3 có chênh lệch Default Rate giữa
  hai nhóm điểm cực trị lớn nhất: 18.0710 điểm %.
- EXT_SOURCE_2 có độ bao phủ dữ liệu tốt nhất.
- EXT_SOURCE_1 có tỷ lệ thiếu dữ liệu cao nhất.
- Nhóm thiếu EXT_SOURCE_3 có Risk Lift là 1.153479.
- External Source Scores thể hiện khả năng phân hóa
  rủi ro quan sát được rõ hơn CTI và ATI.
- Cần AUC, Gini hoặc KS nếu muốn đánh giá chính thức
  khả năng phân biệt của từng nguồn điểm.
- Không thay Missing Score bằng 0.
- Không cộng số khách hàng của ba nguồn điểm
  thành số lượng khách hàng thực tế.

### 3.7. Combined Financial Risk Analysis

Phân tích kết hợp:

- Credit-to-Income Ratio.
- Annuity-to-Income Ratio.
- EXT_SOURCE_2.

Kết quả gồm 23 phân khúc có tối thiểu 100 khách hàng.

**Top 5 segments by Default Rate**

| CTI    | ATI    | Score | Customers | Default Rate | Risk Lift |
| :----- | :----- | :---- | --------: | -----------: | --------: |
| Medium | Medium | Low   |     35757 |     15.6585% |  1.939638 |
| Medium | High   | Low   |      1648 |     14.2597% |  1.766372 |
| Medium | Low    | Low   |      2212 |     13.3363% |  1.651993 |
| High   | High   | Low   |      7176 |     13.3082% |  1.648513 |
| Low    | Medium | Low   |      7404 |     12.9930% |  1.609460 |

**Top 5 segments by Default Contribution**

| CTI    | ATI    | Score  | Defaults | Contribution |
| :----- | :----- | :----- | -------: | -----------: |
| Medium | Medium | Low    |     5599 |     22.5539% |
| Medium | Medium | Medium |     3728 |     15.0171% |
| Medium | Medium | High   |     2776 |     11.1823% |
| High   | Medium | Low    |     1762 |      7.0977% |
| Low    | Low    | Low    |     1376 |      5.5428% |

**Business Insights:**

- Cả 5 phân khúc có Default Rate cao nhất
  đều thuộc nhóm Low Score.
- Medium CTI, Medium ATI, Low Score có Default Rate
  cao nhất và đóng góp nhiều nhất vào TARGET = 1.
- Trong cả 7 tổ hợp CTI và ATI có đủ ba nhóm điểm,
  Default Rate giảm khi External Score tăng.
- Nhóm Medium CTI, Medium ATI có Default Rate lần lượt
  là 15.6585%, 8.5362% và 4.9414% theo mức điểm tăng dần.
- Chênh lệch giữa Low Score và High Score
  trong nhóm này là 10.7171 điểm phần trăm.
- Không thể đánh giá rủi ro chỉ dựa vào CTI hoặc ATI.
- Kết quả phân tích kết hợp là cơ sở để xây dựng
  Risk Segmentation Dashboard.

### 3.8. Overall Financial Risk Insights

#### Key Findings

- Income và Credit Amount không thể hiện mối quan hệ
  đơn điệu với Default Rate.
- CTI và ATI không tăng tuyến tính cùng Default Rate.
- Employment Length thể hiện xu hướng rủi ro giảm
  khi thời gian làm việc tăng.
- External Source Scores thể hiện xu hướng
  phân hóa rủi ro rõ ràng nhất trong các biến
  tài chính và điểm số đã khảo sát.
- Cần kết hợp nhiều biến để phân tích rủi ro.
- Cần xem xét đồng thời Risk Lift, Default Contribution
  và mức độ tập trung giá trị tín dụng.

#### Data Quality Limitations

- Có 3,014 Income Outliers.
- Có 55,374 Employment Anomalies.
- Có 12 hồ sơ thiếu Annuity.
- External Source Scores có mức độ thiếu dữ liệu khác nhau.
- Các tỷ lệ tài chính được sử dụng theo độ chính xác
  đã lưu trong bảng dữ liệu sạch.
- Ngưỡng phân nhóm chỉ phục vụ phân tích mô tả.
- Ngưỡng tối thiểu 100 khách hàng trong Q7
  không đảm bảo ý nghĩa thống kê.
- Portfolio Baseline luôn được tính trên toàn danh mục.

#### Further Analysis

- Phân tích lịch sử hồ sơ vay trước đây.
- Phân tích tỷ lệ chấp thuận và từ chối khoản vay.
- Phân tích lịch sử tín dụng từ Bureau.
- Phân tích dư nợ và tình trạng quá hạn.
- Kết hợp đặc điểm tài chính với lịch sử tín dụng.
- Xây dựng Risk Segmentation Dashboard.

#### Analytical Limitations

- Kết quả là thống kê mô tả,
  không chứng minh quan hệ nhân quả.
- Default Rate là tỷ lệ TARGET = 1 quan sát được,
  không phải xác suất vỡ nợ dự báo.
- Giá trị tín dụng không phải tổn thất tín dụng.
- Không sử dụng các ngưỡng phân tích
  như tiêu chuẩn phê duyệt tín dụng thực tế.

**SQL Source:**
[03_financial_risk.sql](../sql/05_analysis/03_financial_risk.sql)

## 4. Previous Application Analysis

### 4.1. Previous Application Coverage

| History Status       | Customers | Default Rate | Risk Lift |
| :------------------- | --------: | -----------: | --------: |
| Has Previous History |    291057 |      8.1926% |  1.014824 |
| No Previous History  |     16454 |      5.9560% |  0.737778 |

**Business Insights:**

- Previous Application có độ bao phủ 94.6493%.
- Có 291,057 khách hàng có lịch sử hồ sơ vay được ghi nhận.
- Có 16,454 khách hàng không có lịch sử được ghi nhận.
- Tổng số hồ sơ lịch sử liên kết được là 1,413,701.
- Trung bình mỗi khách hàng có lịch sử có 4.857127 hồ sơ.
- Nhóm có lịch sử đóng góp 96.0524% tổng TARGET = 1.
- Approval Rate trung bình theo khách hàng là 74.8855%.
- Rejection Rate trung bình theo khách hàng là 11.0901%.
- Không có lịch sử trong dữ liệu không đồng nghĩa
  với việc khách hàng chưa từng vay tiền.
- Số lượng hồ sơ được ghi nhận có thể thay NULL bằng 0.
- Các tỷ lệ không xác định phải giữ nguyên NULL.

### 4.2. Previous Application Frequency

| Frequency Segment   | Customers | Default Rate | Risk Lift |
| :------------------ | --------: | -----------: | --------: |
| No Previous History |     16454 |      5.9560% |  0.737778 |
| 1 Application       |     52533 |      8.3757% |  1.037509 |
| 2-3 Applications    |     85813 |      7.8368% |  0.970757 |
| 4-5 Applications    |     59560 |      7.7032% |  0.954202 |
| 6-10 Applications   |     67646 |      8.2769% |  1.025274 |
| 11-20 Applications  |     23004 |      9.7027% |  1.201883 |
| 21+ Applications    |      2501 |     12.0352% |  1.490817 |

**Business Insights:**

- Nhóm 21+ Applications có Default Rate cao nhất.
- Nhóm 2-3 Applications đóng góp 27.0896%
  tổng TARGET = 1.
- Default Rate tăng từ nhóm 4-5 Applications trở lên.
- Weighted Approval Rate giảm từ 98.9511%
  xuống 31.6367%.
- Weighted Rejection Rate tăng từ 0.4759%
  lên 38.5441%.
- Số lượng hồ sơ lớn nhất của một khách hàng là 73.
- Average Rate và Weighted Rate có ý nghĩa khác nhau.
- Average Rate tính trung bình theo khách hàng.
- Weighted Rate tính trên tổng số hồ sơ.
- Số lượng hồ sơ không đồng nghĩa với số khoản vay
  thực tế đã được giải ngân.

### 4.3. Approval and Rejection Rate Analysis

| Rate Segment        | Approval Default Rate | Rejection Default Rate |
| :------------------ | --------------------: | ---------------------: |
| No Previous History |               5.9560% |                5.9560% |
| 0%                  |               8.6694% |                7.0732% |
| 0-25%               |              15.2190% |                7.7966% |
| 25-50%              |              11.6656% |               10.5129% |
| 50-75%              |               8.3603% |               13.7070% |
| 75-100%             |               6.3018% |               18.5295% |
| 100%                |               7.1338% |               11.0345% |

**Business Insights:**

- Default Rate có xu hướng tăng theo Rejection Rate,
  ngoại trừ nhóm 100%.
- Default Rate giảm theo Approval Rate trong các
  nhóm từ trên 0% đến dưới 100%.
- Rejection Rate từ 75% đến dưới 100%
  có Default Rate 18.5295% và Risk Lift 2.295282.
- Approval Rate từ trên 0% đến dưới 25%
  có Default Rate 15.2190% và Risk Lift 1.885195.
- Nhóm Approval Rate 100% có 9,012 khách hàng TARGET = 1.
- Nhóm này đóng góp 36.3021% tổng TARGET = 1.
- Nhóm Rejection Rate 100% chỉ có 435 khách hàng,
  trung bình 1.875862 hồ sơ trước đây.
- Cần xem xét đồng thời tỷ lệ và số lượng hồ sơ.
- Rejection Rate thể hiện khả năng phân hóa
  rủi ro quan sát được khá rõ.

### 4.4. Cancellation and Unused Offer Analysis

| Rate Segment        | Cancellation Default Rate | Unused Offer Default Rate |
| :------------------ | ------------------------: | ------------------------: |
| No Previous History |                   5.9560% |                   5.9560% |
| 0%                  |                   7.9116% |                   8.1938% |
| 0-25%               |                   8.4776% |                   8.1055% |
| 25-50%              |                   8.7765% |                   7.9130% |
| 50-75%              |                   8.6404% |                   9.2344% |
| 75-100%             |                   9.2924% |                  13.0435% |
| 100%                |                   3.5242% |                   7.4830% |

**Business Insights:**

- Cancellation Rate thể hiện sự phân hóa
  rủi ro yếu hơn Rejection Rate.
- Cancellation Rate từ 75% đến dưới 100%
  có Default Rate cao nhất là 9.2924%.
- Nhóm Cancellation Rate 100% chỉ có 227 khách hàng.
- Có 272,024 khách hàng có lịch sử nhưng không có
  hồ sơ thuộc trạng thái Unused offer.
- Nhóm Unused Offer Rate từ 75% đến dưới 100%
  có Default Rate 13.0435%.
- Tuy nhiên, nhóm này chỉ có 23 khách hàng
  và 3 trường hợp TARGET = 1.
- Không đủ cơ sở đưa ra kết luận mạnh từ nhóm mẫu nhỏ.
- Không đánh đồng Canceled và Unused offer với Refused.
- Chưa xác định được nguyên nhân hủy hoặc không
  sử dụng đề nghị vay của từng khách hàng.

### 4.5. Previous Credit Amount Analysis

Current-to-Previous Credit Ratio (CPCR):

CPCR = current_credit / avg_previous_approved_credit

| CPCR Segment        | Customers | Default Rate | Risk Lift |
| :------------------ | --------: | -----------: | --------: |
| No Previous History |     16454 |      5.9560% |  0.737778 |
| No Approved History |       992 |      8.6694% |  1.073886 |
| Under 0.5x          |      6487 |      7.3840% |  0.914667 |
| 0.5-1x              |     20594 |      7.1477% |  0.885398 |
| 1-2x                |     53605 |      7.2717% |  0.900758 |
| 2-5x                |    100807 |      8.2078% |  1.016708 |
| 5-10x               |     60264 |      8.8411% |  1.095160 |
| 10x and above       |     48299 |      8.9194% |  1.104864 |
| Unknown / Invalid   |         9 |      0.0000% |  0.000000 |

**Business Insights:**

- Default Rate tăng từ nhóm CPCR 0.5-1x trở lên.
- Các nhóm CPCR từ 2x trở lên có Risk Lift trên 1.
- Nhóm 2-5x đóng góp 33.3293% tổng TARGET = 1.
- Nhóm CPCR từ 5x trở lên chiếm 35.3037% khách hàng
  và 46.6257% tổng giá trị tín dụng hiện tại.
- CPCR lớn nhất đạt 149.253731.
- Có 992 khách hàng có lịch sử hồ sơ nhưng chưa có
  hồ sơ được chấp thuận.
- Có 9 khách hàng có hồ sơ được chấp thuận nhưng
  giá trị tín dụng trung bình được chấp thuận bằng 0.
- Giữ riêng No History, No Approved History
  và Unknown / Invalid.
- CPCR không phản ánh trực tiếp mức tăng dư nợ thực tế.
- Approved không đồng nghĩa với đã giải ngân.

### 4.6. Credit Application Ratio Analysis

Credit Application Ratio = amt_credit / amt_application

| Ratio Segment       | Customers | Default Rate | Risk Lift |
| :------------------ | --------: | -----------: | --------: |
| No Previous History |     16454 |      5.9560% |  0.737778 |
| No Valid Ratio      |      1015 |      5.5172% |  0.683429 |
| Under 0.5x          |       298 |      7.3826% |  0.914488 |
| 0.5-0.9x            |     27986 |      5.9351% |  0.735191 |
| 0.9-1x              |     75322 |      6.6183% |  0.819813 |
| Exactly 1x          |     19384 |      7.8260% |  0.969424 |
| 1-1.1x              |    118480 |      8.2807% |  1.025746 |
| 1.1-1.5x            |     48396 |     11.9121% |  1.475575 |
| 1.5x and above      |       176 |     15.9091% |  1.970683 |

**Business Insights:**

- Default Rate tăng từ nhóm 0.5-0.9x trở lên.
- Các nhóm có Average Credit Application Ratio
  trên 1 đều có Risk Lift lớn hơn 1.
- Nhóm 1-1.1x chiếm 38.5287% khách hàng
  và đóng góp 39.5206% tổng TARGET = 1.
- Nhóm 1.1-1.5x có Default Rate 11.9121%.
- Nhóm từ 1.5x trở lên có Default Rate 15.9091%,
  nhưng chỉ có 176 khách hàng.
- Có 1,015 khách hàng không có hồ sơ tính được tỷ lệ.
- Nhóm này có 1,339 hồ sơ có amt_application = 0.
- Trung bình tỷ lệ bằng 1 không có nghĩa
  mọi hồ sơ đều có Credit bằng Application.
- Average Ratio khác Ratio of Sums.
- Cần đánh giá Valid Ratio Coverage trước khi
  diễn giải các chỉ tiêu tỷ lệ.

### 4.7. Application Recency Analysis

Application History Span =
days_since_first_decision - days_since_last_decision

| Recency Segment     | Customers | Default Rate | Risk Lift |
| :------------------ | --------: | -----------: | --------: |
| No Previous History |     16454 |      5.9560% |  0.737778 |
| Within 30 Days      |     19746 |      9.6323% |  1.193171 |
| 31-90 Days          |     25396 |      8.3320% |  1.032100 |
| 91-180 Days         |     44973 |      8.8453% |  1.095681 |
| 181-365 Days        |     78870 |      8.5153% |  1.054800 |
| 1-2 Years           |     67804 |      7.5703% |  0.937751 |
| 2-3 Years           |     25116 |      7.2583% |  0.899099 |
| Over 3 Years        |     29152 |      7.4678% |  0.925042 |

**Business Insights:**

- Within 30 Days có Default Rate cao nhất: 9.6323%.
- Các nhóm có Recency không quá 365 ngày
  đều có Risk Lift lớn hơn 1.
- Nhóm 181-365 Days đóng góp 27.0534%
  tổng TARGET = 1.
- Số lượng hồ sơ trung bình giảm từ 7.449458
  xuống 1.990635 giữa hai nhóm thời gian cực trị.
- Approval Rate tăng từ 57.8251% lên 91.1963%.
- Cancellation Rate giảm đáng kể ở nhóm có
  quyết định gần nhất cách hiện tại hơn một năm.
- Recency lớn nhất là 2,922 ngày.
- Recency khác Application History Span.
- Thời điểm quyết định hồ sơ không đồng nghĩa
  với thời điểm giải ngân.

### 4.8. Combined Previous Application Risk

Phân tích kết hợp ba chiều:

- Previous Application Frequency.
- Previous Application Rejection Rate.
- Previous Application Recency.

Kết quả gồm 34 phân khúc có tối thiểu 100 khách hàng.

**Top 5 Segments by Default Rate**

| Frequency | Rejection | Recency | Customers | Default Rate | Risk Lift |
| :-------- | :-------- | :------ | --------: | -----------: | --------: |
| High      | High      | Recent  |       817 |     18.6047% |  2.304586 |
| Medium    | High      | Medium  |      5472 |     16.5022% |  2.044151 |
| Medium    | High      | Recent  |      1392 |     15.3736% |  1.904346 |
| High      | High      | Old     |       533 |     15.0094% |  1.859235 |
| High      | High      | Medium  |      2144 |     14.8321% |  1.837273 |

**Top 5 Segments by Default Contribution**

| Frequency | Rejection    | Recency | Defaults | Contribution |
| :-------- | :----------- | :------ | -------: | -----------: |
| Low       | No Rejection | Old     |     5584 |     22.4935% |
| Low       | No Rejection | Medium  |     2997 |     12.0725% |
| Medium    | No Rejection | Medium  |     1961 |      7.8993% |
| Medium    | Medium       | Medium  |     1475 |      5.9416% |
| Medium    | Low          | Medium  |     1192 |      4.8016% |

**Business Insights:**

- Cả 5 phân khúc có Default Rate cao nhất
  đều thuộc nhóm High Rejection.
- High Frequency, High Rejection, Recent
  có Default Rate cao nhất: 18.6047%.
- Risk Lift của nhóm này đạt 2.304586.
- Nhóm có Default Rate cao nhất chỉ đóng góp
  0.6123% tổng TARGET = 1.
- Low Frequency, No Rejection, Old History
  có Default Contribution cao nhất: 22.4935%.
- Trong nhóm High Frequency và Recent,
  Default Rate tăng theo Rejection Rate:
  - No Rejection: 6.4682%.
  - Low Rejection: 7.7624%.
  - Medium Rejection: 12.1786%.
  - High Rejection: 18.6047%.

- Chênh lệch giữa High Rejection và No Rejection
  trong nhóm này là 12.1365 điểm phần trăm.
- High Frequency không nhất thiết đi kèm
  Default Rate cao.
- Cần kết hợp Frequency, Rejection và Recency
  để phân tích hành vi tín dụng.
- Nhóm có tỷ lệ rủi ro cao nhất có
  EXT_SOURCE_2 trung bình bằng 0.464758615286277.
- External Score được sử dụng để mô tả phân khúc,
  chưa được sử dụng làm điều kiện phân nhóm trong Q8.

### 4.9. Overall Previous Application Insights

#### Key Findings

- Previous Application có độ bao phủ 94.6493%.
- Rejection Rate là một trong những biến thể hiện
  sự phân hóa rủi ro rõ nhất trong lịch sử hồ sơ vay.
- Số lượng hồ sơ vay cao cần được phân tích
  kết hợp với kết quả xét duyệt.
- Cancellation và Unused Offer không thể hiện
  xu hướng rủi ro rõ như Rejection Rate.
- CPCR có thể hỗ trợ đánh giá sự thay đổi quy mô
  tín dụng hiện tại so với lịch sử được chấp thuận.
- Average Credit Application Ratio trên 1
  có liên hệ với Default Rate cao hơn mức chung.
- Hồ sơ có quyết định gần đây có xu hướng
  đi kèm rủi ro quan sát được cao hơn.
- Cần phân biệt Risk Rate, Risk Lift,
  Default Contribution và Credit Concentration.

#### Data Quality Limitations

- Có 16,454 khách hàng không có lịch sử Previous Application.
- Có 992 khách hàng không có hồ sơ được chấp thuận.
- Có 9 khách hàng có lịch sử được chấp thuận
  nhưng không tính được CPCR.
- Có 1,015 khách hàng không tính được
  Average Credit Application Ratio.
- Không thay các tỷ lệ không xác định bằng 0.
- Các nhóm mẫu nhỏ cần được diễn giải thận trọng.
- Ngưỡng 100 khách hàng trong Q8 chỉ là
  điều kiện hiển thị phân khúc.
- Các phân khúc dưới ngưỡng không xuất hiện trong Q8.
- Các tỷ lệ được phân nhóm theo độ chính xác
  của dữ liệu đã lưu.

#### SQL and Data Modeling Considerations

- Sử dụng application_train làm bảng chính.
- LEFT JOIN với prev_agg thông qua sk_id_curr.
- prev_agg có một dòng cho mỗi khách hàng.
- Không JOIN trực tiếp bảng lịch sử one-to-many
  rồi tính tổng các chỉ tiêu cấp khách hàng.
- Sử dụng CROSS APPLY và VALUES để chuyển
  Wide Format sang Long Format.
- Sử dụng PARTITION BY khi phân tích
  nhiều loại tỷ lệ trong cùng một truy vấn.
- Phân biệt Average Rate và Weighted Rate.
- Sử dụng CROSS JOIN với Portfolio Summary
  để giữ đúng Baseline sau khi lọc phân khúc.

#### Analytical Limitations

- Kết quả là thống kê mô tả,
  không chứng minh quan hệ nhân quả.
- Default Rate là tỷ lệ TARGET = 1 quan sát được,
  không phải xác suất vỡ nợ dự báo.
- Hồ sơ được chấp thuận không đồng nghĩa
  với khoản vay đã giải ngân.
- Giá trị tín dụng lịch sử không phải dư nợ hiện tại.
- No History không có nghĩa khách hàng chưa từng vay.
- Các ngưỡng phân nhóm không phải tiêu chuẩn
  phê duyệt tín dụng thực tế.

#### Further Analysis

- Phân tích lịch sử tín dụng từ Bureau.
- Phân tích số lượng khoản tín dụng Active và Closed.
- Phân tích tình trạng quá hạn.
- Phân tích tổng dư nợ và Debt-to-Credit Ratio.
- Kết hợp Financial Risk, Previous Application
  và Bureau History.
- Xây dựng Risk Segmentation Dashboard.

**SQL Source:**
[04_previous_application.sql](../sql/05_analysis/04_previous_application.sql)

## 5. Bureau Analysis

### 5.1. Bureau History Coverage

| History Status     | Customers | Default Rate | Risk Lift |
| :----------------- | --------: | -----------: | --------: |
| Has Bureau History |    263491 |      7.7301% |  0.957534 |
| No Bureau History  |     44020 |     10.1249% |  1.254192 |

**Business Insights:**

- Bureau có độ bao phủ 85.6851%.
- Previous Application có độ bao phủ 94.6493%.
- Có 263,491 khách hàng có lịch sử Bureau.
- Có 44,020 khách hàng không có lịch sử Bureau.
- Nhóm No Bureau History có Default Rate cao hơn
  mức chung khoảng 25.42%.
- Tổng số khoản tín dụng Bureau liên kết được
  là 1,465,325.
- Trung bình mỗi khách hàng có lịch sử Bureau
  có 5.561195 khoản tín dụng.
- Có 541,919 khoản Active và 917,733 khoản Closed.
- Có 3,644 khoản tín dụng mang cờ quá hạn.
- Tổng giá trị tín dụng Bureau là 508886903600.190.
- Tổng dư nợ Bureau là 168035883825.240.
- Tổng giá trị quá hạn là 58766425.515.
- Average Debt-to-Credit Ratio là 32.4369%.
- Weighted Debt-to-Credit Ratio là 40.6243%.
- Debt Coverage đạt 84.7751%.
- Có 223,094 khoản tín dụng thiếu thông tin dư nợ.
- Overdue Flag Coverage đạt 100%.
- Coverage của cờ quá hạn không đồng nghĩa với
  tất cả trường dữ liệu quá hạn đều đầy đủ.

### 5.2. Bureau Credit Frequency

| Frequency Segment | Customers | Default Rate | Risk Lift |
| :---------------- | --------: | -----------: | --------: |
| No Bureau History |     44020 |     10.1249% |  1.254192 |
| 1 Credit          |     36072 |      8.5884% |  1.063855 |
| 2-3 Credits       |     68560 |      7.7144% |  0.955596 |
| 4-5 Credits       |     53958 |      7.2742% |  0.901063 |
| 6-10 Credits      |     72624 |      7.4562% |  0.923612 |
| 11-20 Credits     |     29808 |      7.9341% |  0.982810 |
| 21+ Credits       |      2469 |     11.1786% |  1.384712 |

**Business Insights:**

- Default Rate có xu hướng dạng chữ U.
- Nhóm 4-5 Credits có Default Rate thấp nhất.
- Nhóm 21+ Credits có Default Rate cao nhất.
- Nhóm 6-10 Credits đóng góp 21.8127%
  tổng TARGET = 1.
- Số lượng khoản tín dụng lớn nhất của
  một khách hàng là 116.
- Weighted Active Rate giảm từ 49.8448%
  xuống 26.3184%.
- Weighted Closed Rate tăng từ 49.6951%
  lên 73.2139%.
- Weighted Debt-to-Credit Ratio giảm từ
  52.0198% xuống 31.2010%.
- Dư nợ trung bình vẫn tăng khi số khoản
  tín dụng tăng.
- Số khoản tín dụng lịch sử không đồng nghĩa
  với số khoản tín dụng đang hoạt động.
- Cần phân biệt quy mô dư nợ tuyệt đối
  và tỷ lệ dư nợ tương đối.

### 5.3. Active and Closed Credit Analysis

| Rate Segment      | Active Default Rate | Closed Default Rate |
| :---------------- | ------------------: | ------------------: |
| No Bureau History |            10.1249% |            10.1249% |
| 0%                |             5.6559% |            11.0844% |
| 0-25%             |             5.1915% |            14.4641% |
| 25-50%            |             6.9486% |            10.3346% |
| 50-75%            |             8.9893% |             7.4361% |
| 75-100%           |            12.3552% |             5.3045% |
| 100%              |            10.9985% |             5.5400% |

**Business Insights:**

- Default Rate có xu hướng tăng theo
  Active Credit Rate trong các nhóm nội khoảng.
- Closed Credit Rate thể hiện xu hướng ngược lại.
- Active Rate từ 75% đến dưới 100%
  có Default Rate 12.3552%.
- Risk Lift của nhóm này là 1.530459.
- Closed Rate từ trên 0% đến dưới 25%
  có Default Rate 14.4641%.
- Risk Lift của nhóm này là 1.791684.
- Weighted Debt-to-Credit Ratio tăng từ
  1.1077% lên 71.1396% theo Active Rate.
- Weighted Overdue Credit Rate tăng dần
  theo Active Credit Rate.
- Active Rate và Closed Rate không nhất thiết
  cộng lại bằng 100% do có Sold và Bad debt.
- Closed không đồng nghĩa với dư nợ bằng 0.
- Active không đồng nghĩa với quá hạn.

### 5.4. Overdue Credit Analysis

| Overdue Segment    | Customers | Defaults | Default Rate | Risk Lift |
| :----------------- | --------: | -------: | -----------: | --------: |
| No Bureau History  |     44020 |     4457 |     10.1249% |  1.254192 |
| No Overdue         |    260157 |    19828 |      7.6216% |  0.944093 |
| 1 Overdue Credit   |      3116 |      456 |     14.6341% |  1.812754 |
| 2 Overdue Credits  |       160 |       50 |     31.2500% |  3.870984 |
| 3+ Overdue Credits |        58 |       34 |     58.6207% |  7.261433 |

**Business Insights:**

- Có 3,334 khách hàng mang cờ quá hạn.
- Nhóm này chiếm khoảng 1.0842% toàn danh mục.
- Tổng số khách hàng TARGET = 1 của nhóm
  có quá hạn là 540.
- Default Rate của nhóm có quá hạn
  đạt khoảng 16.20%.
- Default Rate cao gấp khoảng 2.13 lần
  nhóm No Overdue.
- Default Rate tăng rõ rệt theo số khoản quá hạn.
- Nhóm 3+ Overdue Credits có Default Rate
  cao nhất là 58.6207%.
- Risk Lift của nhóm này đạt 7.261433.
- Tuy nhiên, nhóm này chỉ có 58 khách hàng.
- Dư nợ trung bình tăng từ 652894.699853
  lên 1768340.625000.
- Weighted Debt-to-Credit Ratio tăng từ
  40.5451% lên 50.8608%.
- EXT_SOURCE_2 trung bình giảm từ
  0.517812698350288 xuống 0.423960012735419.
- Số khoản quá hạn lớn nhất của một khách hàng là 8.
- Cần phân biệt Credit-level Overdue Rate
  và Customer-level Overdue Rate.

**Data Quality Observations:**

- Nhóm No Overdue vẫn có max_overdue_days = 2792.
- Nhóm No Overdue vẫn có các khoản Bad debt.
- Cờ quá hạn, số ngày quá hạn và trạng thái
  khoản tín dụng không hoàn toàn đồng nhất.
- Cần đối chiếu định nghĩa cờ has_overdue trong
  Data Cleaning trước khi sử dụng như một quy tắc
  nghiệp vụ hoặc biến mô hình chính thức.
- Không tự ý sửa dữ liệu nguồn để làm cho
  các chỉ tiêu đồng nhất.

### 5.5. Debt Amount Analysis

| Debt Segment      | Customers | Default Rate | Risk Lift |   Debt % |
| :---------------- | --------: | -----------: | --------: | -------: |
| No Bureau History |     44020 |     10.1249% |  1.254192 |     NULL |
| Zero Debt         |     70928 |      5.5634% |  0.689145 |  0.0000% |
| Very Low Debt     |     46292 |      7.8891% |  0.977229 |  1.7887% |
| Low Debt          |     46290 |      8.4554% |  1.047382 |  6.9508% |
| Medium Debt       |     46290 |      9.0365% |  1.119366 | 17.6060% |
| High Debt         |     37032 |      9.5053% |  1.177435 | 37.7680% |
| Very High Debt    |      9259 |      7.1066% |  0.880305 | 35.8864% |
| Unknown / Invalid |      7400 |      6.6892% |  0.828600 |     NULL |

**Business Insights:**

- Default Rate tăng từ Zero Debt đến High Debt
  nhưng giảm tại nhóm Very High Debt.
- Không thể kết luận dư nợ càng lớn
  thì rủi ro càng cao.
- High Debt và Very High Debt có
  tổng cộng 46,291 khách hàng.
- Hai nhóm này chiếm khoảng 15.0534% khách hàng
  nhưng tập trung 73.6544% tổng dư nợ.
- Very High Debt có thu nhập trung bình
  cao hơn High Debt.
- Very High Debt có CTI và ATI trung bình thấp hơn.
- Very High Debt có EXT_SOURCE_2 trung bình cao hơn.
- Đây là các yếu tố có thể góp phần giải thích
  sự khác biệt về Default Rate.
- Có 70,928 khách hàng có dư nợ ghi nhận bằng 0.
- Có 7,400 khách hàng không xác định được dư nợ.
- Dư nợ lớn nhất là 334498331.205.
- Debt Coverage của Zero Debt chỉ đạt 80.6606%.
- Zero Debt không đồng nghĩa với việc
  khách hàng không còn nghĩa vụ nợ.

**Feature Engineering:**

Debt-to-Income Ratio = Bureau Debt / Income

- Đây là tỷ lệ quy mô dư nợ trên thu nhập.
- Không phải tỷ lệ nghĩa vụ trả nợ hàng tháng.
- Các ngưỡng P25, P50, P75, P95 chỉ được tính
  trên nhóm có dư nợ dương.
- Nhóm Zero Debt và Unknown vẫn được giữ lại
  khi phân tích toàn bộ danh mục.

### 5.6. Debt-to-Credit Ratio Analysis

Debt-to-Credit Ratio =
matched_total_debt / matched_total_credit

| Ratio Segment     | Customers | Default Rate | Risk Lift |
| :---------------- | --------: | -----------: | --------: |
| No Bureau History |     44020 |     10.1249% |  1.254192 |
| Zero Ratio        |     69845 |      5.5509% |  0.687594 |
| 0-25%             |     51386 |      5.5813% |  0.691362 |
| 25-50%            |     58992 |      7.4112% |  0.918033 |
| 50-75%            |     45152 |     10.3960% |  1.287768 |
| 75-100%           |     26730 |     13.0902% |  1.621498 |
| Exactly 100%      |       813 |     13.7761% |  1.706471 |
| Above 100%        |      1914 |     18.4953% |  2.291040 |
| Unknown / Invalid |      8659 |      6.8368% |  0.846887 |

**Business Insights:**

- Default Rate tăng liên tục theo các nhóm
  Debt-to-Credit Ratio hợp lệ.
- Tất cả nhóm có Ratio từ 50% trở lên
  đều có Risk Lift lớn hơn 1.
- Above 100% có Default Rate 18.4953%.
- Nhóm này có 1,914 khách hàng và 354 defaults.
- Hai nhóm Ratio từ 50% đến dưới 100%
  chiếm 62.8688% tổng dư nợ.
- Debt-to-Credit Ratio lớn nhất là 7.789100.
- Có 8,659 khách hàng có lịch sử Bureau
  nhưng không tính được Debt-to-Credit Ratio.
- Debt-to-Credit Ratio thể hiện sự phân hóa
  rủi ro nhất quán hơn Debt Amount trong EDA.
- Không tự động giới hạn Ratio về 100%.

**Data Quality Observations:**

- Zero Ratio có tổng dư nợ là 5422921.740.
- Matched Debt của nhóm này là 17.640.
- Weighted Ratio được hiển thị bằng 0
  do độ chính xác của chỉ tiêu.
- Zero Ratio không đồng nghĩa với Zero Debt.
- Phạm vi tính Matched Debt khác Total Debt.
- Exactly 100% được xác định theo Ratio đã lưu.
- Các giá trị sát ngưỡng có thể được
  làm tròn thành 0 hoặc 1.
- Matched Credit Coverage cần được xem xét
  cùng Debt-to-Credit Ratio.

### 5.7. Bureau Credit Recency

Credit History Span =
days_since_first_credit - days_since_last_credit

| Recency Segment   | Customers | Default Rate | Risk Lift |
| :---------------- | --------: | -----------: | --------: |
| No Bureau History |     44020 |     10.1249% |  1.254192 |
| Within 30 Days    |      9381 |     14.4654% |  1.791852 |
| 31-90 Days        |     29098 |     10.7121% |  1.326921 |
| 91-180 Days       |     45309 |      8.9607% |  1.109974 |
| 181-365 Days      |     67974 |      7.8000% |  0.966203 |
| 1-2 Years         |     57852 |      6.1208% |  0.758192 |
| 2-3 Years         |     24086 |      5.0942% |  0.631032 |
| Over 3 Years      |     29791 |      5.9213% |  0.733474 |

**Business Insights:**

- Within 30 Days có Default Rate cao nhất
  là 14.4654%.
- Nhóm 2-3 Years có Default Rate thấp nhất
  là 5.0942%.
- Các nhóm Recency không quá 180 ngày
  đều có Risk Lift lớn hơn 1.
- Nhóm 181-365 Days tập trung 34.9984%
  tổng dư nợ Bureau.
- Nhóm này đóng góp 21.3575% tổng TARGET = 1.
- Active Credit Rate nhìn chung giảm
  khi Recency tăng.
- Closed Credit Rate nhìn chung tăng
  khi Recency tăng.
- Debt-to-Credit Ratio nhìn chung giảm
  ở nhóm có lịch sử xa hơn.
- Bureau Credit Recency thể hiện sự phân hóa
  rủi ro rõ hơn Previous Application Recency
  theo các nhóm thời gian đã lựa chọn.
- Recency lớn nhất là 2,922 ngày.
- Credit Recency khác Application Recency.
- Credit Recency khác thời điểm cập nhật dữ liệu.
- Credit History Span khác Credit Recency.

### 5.8. Combined Bureau Risk

Phân tích kết hợp ba chiều:

- Overdue Status.
- Debt-to-Credit Ratio.
- Active Credit Rate.

Kết quả gồm 22 phân khúc có tối thiểu
100 khách hàng.

**Top 5 Segments by Default Rate**

| Overdue | Debt Ratio | Active Rate | Customers | Default Rate | Risk Lift |
| :------ | :--------- | :---------- | --------: | -----------: | --------: |
| Has     | High       | High        |       922 |     23.9696% |  2.969154 |
| Has     | High       | Medium      |       249 |     20.4819% |  2.537127 |
| No      | Excess     | High        |      1676 |     18.7947% |  2.328134 |
| Has     | Medium     | High        |       484 |     15.9091% |  1.970683 |
| Has     | Medium     | Medium      |       415 |     13.2530% |  1.641670 |

**Top 5 Segments by Default Contribution**

| Overdue    | Debt Ratio | Active Rate | Defaults | Contribution |
| :--------- | :--------- | :---------- | -------: | -----------: |
| No         | High       | High        |     6101 |     24.5760% |
| No History | No History | No History  |     4457 |     17.9537% |
| No         | Low        | Low         |     3279 |     13.2085% |
| No         | Medium     | High        |     1986 |      8.0000% |
| No         | Medium     | Medium      |     1798 |      7.2427% |

**Business Insights:**

- Có 4/5 phân khúc có Default Rate cao nhất
  thuộc nhóm Has Overdue.
- Has Overdue, High Debt Ratio, High Active Rate
  có Default Rate cao nhất là 23.9696%.
- Risk Lift của nhóm này đạt 2.969154.
- Nhóm này chỉ đóng góp 0.8902% tổng TARGET = 1.
- No Overdue, High Debt Ratio, High Active Rate
  có Default Contribution cao nhất là 24.5760%.
- Nhóm này có 50,765 khách hàng.
- Default Rate của nhóm đạt 12.0181%.
- Nhóm này tập trung 36.5958% tổng dư nợ Bureau.
- No Overdue không đồng nghĩa với rủi ro thấp.
- No Overdue, Excess Debt Ratio, High Active Rate
  vẫn có Default Rate cao là 18.7947%.
- Không nên chỉ dựa vào tình trạng quá hạn
  để đánh giá rủi ro tín dụng.

**Controlled Segment Comparison:**

| Debt Ratio | Active Rate | No Overdue | Has Overdue |
| :--------- | :---------- | ---------: | ----------: |
| Low        | Low         |    5.2892% |     7.9070% |
| Low        | Medium      |    5.2152% |     8.0913% |
| Low        | High        |    6.5095% |    11.6788% |
| Medium     | Medium      |    7.0221% |    13.2530% |
| Medium     | High        |    7.9920% |    15.9091% |
| High       | Medium      |    9.7136% |    20.4819% |
| High       | High        |   12.0181% |    23.9696% |

- Trong cả 7 tổ hợp có thể so sánh,
  Has Overdue có Default Rate cao hơn No Overdue.
- Tại nhóm High Debt Ratio và High Active Rate,
  Default Rate tăng từ 12.0181% lên 23.9696%.
- Không cộng hoặc nhân trực tiếp Risk Lift
  của các biến đơn lẻ để xác định rủi ro kết hợp.
- Phân tích theo cùng phân khúc không đồng nghĩa
  với đã kiểm soát toàn bộ yếu tố gây nhiễu.

### 5.9. Overall Bureau Insights

#### Key Findings

- Bureau cung cấp thông tin về lịch sử tín dụng,
  cơ cấu khoản tín dụng, dư nợ và quá hạn.
- Bureau có độ bao phủ 85.6851%.
- Overdue Credit Count thể hiện sự phân hóa
  rủi ro rất mạnh trong các nhóm quan sát được.
- Debt-to-Credit Ratio thể hiện xu hướng
  Default Rate tăng nhất quán.
- Active Credit Rate cao có xu hướng
  đi kèm Default Rate cao hơn.
- Closed Credit Rate cao có xu hướng
  đi kèm Default Rate thấp hơn.
- Bureau Credit Recency có khả năng phân hóa
  rủi ro quan sát được khá rõ.
- Debt Amount tuyệt đối không thể hiện
  xu hướng tăng rủi ro liên tục.
- Cần kết hợp Overdue, Debt-to-Credit Ratio
  và Active Credit Rate.
- Cần phân biệt mức độ rủi ro của một nhóm
  với đóng góp rủi ro vào toàn danh mục.
- Debt Concentration không đồng nghĩa
  với Expected Credit Loss.

#### Data Quality Limitations

- Có 44,020 khách hàng không có lịch sử Bureau.
- Có 7,400 khách hàng có lịch sử nhưng
  không xác định được tổng dư nợ.
- Có 8,659 khách hàng có lịch sử nhưng
  không tính được Debt-to-Credit Ratio.
- Debt Coverage chỉ đạt 84.7751%.
- Các chỉ tiêu tiền tệ chỉ tổng hợp
  trên đồng tiền chính (currency 1).
- Dư nợ âm được xử lý thành 0 trong biến phân tích.
- Dữ liệu gốc của dư nợ âm vẫn được giữ lại.
- Các trường hợp Debt-to-Credit Ratio trên 1
  được giữ lại để phân tích.
- Zero Debt không đồng nghĩa với Zero Ratio.
- Cờ quá hạn và số ngày quá hạn có thể
  không đồng nhất về định nghĩa.
- Các nhóm mẫu nhỏ cần được diễn giải thận trọng.
- Ngưỡng 100 khách hàng chỉ là điều kiện
  hiển thị phân khúc trong Q8.
- Các tỷ lệ được phân nhóm theo độ chính xác
  của dữ liệu đã lưu.

#### SQL and Data Modeling Considerations

- Sử dụng application_train làm bảng chính.
- LEFT JOIN với bureau_agg qua sk_id_curr.
- bureau_agg có một dòng trên mỗi khách hàng.
- Không tạo trùng dữ liệu cấp khách hàng
  khi JOIN bảng lịch sử one-to-many.
- COALESCE các biến số lượng khi không có lịch sử.
- Giữ NULL đối với các giá trị tài chính
  và tỷ lệ không xác định được.
- Phân biệt Credit-level và Customer-level KPIs.
- Phân biệt Average Ratio và Weighted Ratio.
- Tính Debt-to-Credit Ratio trên cùng tập
  khoản tín dụng đủ điều kiện.
- Sử dụng Matched Credit Coverage.
- Sử dụng CROSS APPLY và VALUES để chuyển
  Wide Format sang Long Format.
- Sử dụng PERCENTILE_CONT trên dư nợ dương.
- Sử dụng CROSS JOIN để đưa ngưỡng phân vị
  trở lại toàn bộ khách hàng.
- Sử dụng CROSS JOIN Portfolio Summary
  để giữ đúng mẫu số sau HAVING.
- Sử dụng DENSE_RANK để xếp hạng phân khúc.

#### Analytical Limitations

- Kết quả là thống kê mô tả,
  chưa chứng minh quan hệ nhân quả.
- Default Rate là tỷ lệ TARGET = 1 quan sát được.
- TARGET = 1 phản ánh khó khăn thanh toán
  theo định nghĩa của bộ dữ liệu.
- Default Rate không phải PD dự báo.
- Không có lịch sử Bureau không có nghĩa
  khách hàng chưa từng vay.
- Dư nợ Bureau không nhất thiết phản ánh
  toàn bộ nghĩa vụ nợ của khách hàng.
- Debt-to-Income Ratio không phải tỷ lệ
  nghĩa vụ trả nợ hàng tháng.
- Tổng giá trị tín dụng không phải tổn thất tín dụng.
- Chưa thực hiện kiểm định AUC, Gini, KS
  hoặc kiểm định ngoài mẫu.
- Các ngưỡng phân nhóm không phải tiêu chuẩn
  phê duyệt tín dụng chính thức.

#### Further Analysis

- Kết hợp Application Train, Previous Application
  và Bureau History.
- Phân tích mức độ bao phủ đồng thời của hai
  nguồn lịch sử tín dụng.
- Kết hợp External Score với các biến tài chính.
- Xây dựng phân khúc rủi ro tổng hợp.
- Phân tích mức độ tập trung rủi ro.
- Xây dựng Risk Segmentation Dashboard.
- Đánh giá độ ổn định và khả năng dự báo
  của các biến trong giai đoạn tiếp theo.

**SQL Source:**
[05_bureau_analysis.sql](../sql/05_analysis/05_bureau_analysis.sql)

## 6. Risk Segmentation

### 6.1. Integrated History Coverage

| History Segment       | Customers | Customer % | Defaults | Default Rate | Risk Lift |
| :-------------------- | --------: | ---------: | -------: | -----------: | --------: |
| Both Histories        |    249507 |   81.1376% |    19568 |      7.8427% |  0.971483 |
| Only Previous History |     41550 |   13.5117% |     4277 |     10.2936% |  1.275086 |
| Only Bureau History   |     13984 |    4.5475% |      800 |      5.7208% |  0.708647 |
| No History            |      2470 |    0.8032% |      180 |      7.2874% |  0.902707 |

**Business Insights:**

- Tổng số khách hàng là 307,511.
- Tổng TARGET = 1 là 24,825.
- Portfolio Default Rate là 8.0729%.
- Có 249,507 khách hàng có cả hai nguồn lịch sử.
- Có 305,041 khách hàng có ít nhất một nguồn lịch sử.
- Độ bao phủ kết hợp đạt 99.1968%.
- Only Previous History có Default Rate cao nhất
  là 10.2936%.
- Only Bureau History có Default Rate thấp nhất
  là 5.7208%.
- Both Histories đóng góp 78.8238% tổng defaults.
- Only Previous History có thu nhập trung bình
  thấp nhất và ATI trung bình cao nhất.
- Mức độ đầy đủ của lịch sử tín dụng không có
  quan hệ tuyến tính với Default Rate.

**Data Integration:**

- Sử dụng application_train làm bảng chính.
- LEFT JOIN prev_agg và bureau_agg qua sk_id_curr.
- Giữ nguyên cấp độ Customer-level.
- Không tạo bảng tích hợp vật lý trong bước phân tích.
- Không nhân bản dòng khi kết hợp lịch sử tín dụng.
- Phân biệt không có lịch sử với giá trị bằng 0.

### 6.2. Combined Financial and Previous Application Risk

Phân tích kết hợp:

- External Score (EXT_SOURCE_2).
- Annuity-to-Income Ratio.
- Previous Rejection Rate.

Kết quả gồm 46 phân khúc có tối thiểu 100 khách hàng.

**Top 5 Segments by Default Rate**

| Score | ATI    | Rejection | Customers | Default Rate | Risk Lift |
| :---- | :----- | :-------- | --------: | -----------: | --------: |
| Low   | High   | High      |       639 |     25.1956% |  3.121019 |
| Low   | Medium | High      |      4772 |     24.0989% |  2.985168 |
| Low   | High   | Medium    |      1051 |     18.7441% |  2.321854 |
| Low   | Low    | High      |      1117 |     17.8156% |  2.206842 |
| Low   | Medium | Medium    |      8144 |     17.6081% |  2.181136 |

**Business Insights:**

- Cả 6 phân khúc có Default Rate cao nhất
  đều thuộc Low Score.
- Trong cả 12 tổ hợp ATI và Rejection
  có thể so sánh đầy đủ, Default Rate giảm
  khi External Score tăng.
- Rejection Rate tiếp tục thể hiện sự phân hóa
  rủi ro khi giữ nguyên nhóm Score và ATI.
- Low Score, High ATI, High Rejection
  có Default Rate cao nhất là 25.1956%.
- Risk Lift của nhóm này đạt 3.121019.
- Low Score, Medium ATI, No Rejection
  có 34,989 khách hàng và 4,532 defaults.
- Nhóm này đóng góp 18.2558% tổng defaults.
- ATI không thể hiện xu hướng tăng rủi ro
  nhất quán như External Score và Rejection Rate.

**Controlled Comparison: Medium ATI**

| Rejection        | Low Score | Medium Score | High Score |
| :--------------- | --------: | -----------: | ---------: |
| No Rejection     |  12.9526% |      7.0763% |    4.0424% |
| Low Rejection    |  13.1801% |      7.1770% |    4.7945% |
| Medium Rejection |  17.6081% |      9.6086% |    6.4390% |
| High Rejection   |  24.0989% |     13.6805% |    8.2269% |

### 6.3. Combined Financial and Bureau Risk

Phân tích kết hợp:

- External Score.
- Overdue Status.
- Debt-to-Credit Ratio.

Kết quả gồm 29 phân khúc có tối thiểu 100 khách hàng.

**Top 5 Segments by Default Rate**

| Score  | Overdue | Debt Ratio | Customers | Default Rate | Risk Lift |
| :----- | :------ | :--------- | --------: | -----------: | --------: |
| Low    | Has     | High       |       371 |     32.0755% |  3.973237 |
| Low    | No      | Excess     |       606 |     27.5578% |  3.413621 |
| Medium | Has     | High       |       391 |     24.8082% |  3.073027 |
| Low    | Has     | Medium     |       292 |     22.2603% |  2.757414 |
| Low    | No      | High       |     19218 |     18.6804% |  2.313970 |

**Business Insights:**

- Low Score, Has Overdue, High Debt Ratio
  có Default Rate cao nhất là 32.0755%.
- Risk Lift của nhóm này đạt 3.973237.
- Trong cả 9 tổ hợp Score và Debt Ratio
  có thể so sánh, nhóm Has Overdue
  có Default Rate cao hơn No Overdue.
- External Score tiếp tục thể hiện xu hướng
  phân hóa rủi ro nhất quán.
- Low Score, No Overdue, High Debt Ratio
  có 3,590 defaults.
- Nhóm này đóng góp 14.4612% tổng defaults.
- High Score, No Overdue, High Debt Ratio
  tập trung 29.3703% tổng dư nợ Bureau.
- Default Rate của nhóm này chỉ đạt 6.7184%.
- Debt Ratio cao không nên được đánh giá
  độc lập với các yếu tố rủi ro khác.
- Không có quá hạn không đồng nghĩa
  với rủi ro thấp.

**Controlled Comparison: High Debt Ratio**

| External Score | No Overdue | Has Overdue |
| :------------- | ---------: | ----------: |
| Low            |   18.6804% |    32.0755% |
| Medium         |   10.6541% |    24.8082% |
| High           |    6.7184% |    13.5632% |

### 6.4. Combined Previous Application and Bureau Risk

Phân tích kết hợp:

- Previous Rejection Rate.
- Overdue Status.
- Debt-to-Credit Ratio.

Kết quả gồm 42 phân khúc có tối thiểu 100 khách hàng.

**Top 5 Segments by Default Rate**

| Rejection | Overdue | Debt Ratio | Customers | Default Rate | Risk Lift |
| :-------- | :------ | :--------- | --------: | -----------: | --------: |
| High      | Has     | High       |       159 |     32.0755% |  3.973237 |
| Medium    | Has     | High       |       214 |     28.0374% |  3.473033 |
| High      | Has     | Medium     |       112 |     24.1071% |  2.986188 |
| High      | No      | Excess     |       156 |     23.0769% |  2.858573 |
| Low       | Has     | High       |       132 |     21.2121% |  2.627577 |

**Business Insights:**

- Có 4/5 phân khúc rủi ro cao nhất
  thuộc nhóm Has Overdue.
- High Rejection, Has Overdue, High Debt Ratio
  có Default Rate cao nhất là 32.0755%.
- Nhóm này có 159 khách hàng và 51 defaults.
- No Rejection, No Overdue, High Debt Ratio
  có 42,074 khách hàng và 4,096 defaults.
- Nhóm này đóng góp 16.4995% tổng defaults.
- Nhóm này tập trung 35.3725% tổng dư nợ.
- Không có lịch sử bị từ chối và không có
  quá hạn chưa đủ để kết luận rủi ro thấp.
- Rejection Rate và Overdue phản ánh
  hai khía cạnh khác nhau của lịch sử tín dụng.

**Controlled Comparison: High Debt Ratio**

| Rejection        | No Overdue | Has Overdue |
| :--------------- | ---------: | ----------: |
| No Rejection     |    9.7352% |    19.1523% |
| Low Rejection    |   11.1212% |    21.2121% |
| Medium Rejection |   14.1964% |    28.0374% |
| High Rejection   |   17.7057% |    32.0755% |

### 6.5. Integrated Risk Factor Analysis

**Risk Flag Definition**

| Risk Flag          | Condition                    | Source      |
| :----------------- | :--------------------------- | :---------- |
| Low External Score | EXT_SOURCE_2 < 0.4           | Application |
| High ATI           | ATI >= 0.30                  | Application |
| High Rejection     | Rejection Rate >= 0.50       | Previous    |
| Has Overdue        | n_overdue > 0                | Bureau      |
| High Debt Ratio    | Debt-to-Credit Ratio >= 0.50 | Bureau      |

Risk Flag Values:

- 1: Có yếu tố rủi ro theo quy tắc.
- 0: Không thỏa mãn điều kiện rủi ro.
- NULL: Không đủ thông tin xác định.

**Risk Factor Count Analysis**

| Risk Factors | Customers | Defaults | Default Rate | Risk Lift |
| -----------: | --------: | -------: | -----------: | --------: |
|            0 |    144081 |     6900 |      4.7890% |  0.593217 |
|            1 |    121493 |    10989 |      9.0450% |  1.120413 |
|            2 |     37060 |     5791 |     15.6260% |  1.935618 |
|            3 |      4638 |     1067 |     23.0056% |  2.849739 |
|            4 |       236 |       77 |     32.6271% |  4.041570 |
|            5 |         3 |        1 |     33.3333% |  4.129050 |

**Business Insights:**

- Default Rate tăng liên tục theo số Risk Factors.
- Nhóm 1 Risk Factor đóng góp 44.2659%
  tổng defaults.
- Có 41,937 khách hàng có ít nhất 2 Risk Factors.
- Nhóm này có 6,936 defaults.
- Nhóm 0 Risk Factors vẫn có 6,900 defaults.
- Có 37,796 khách hàng trong nhóm 0 Risk Factors
  thiếu ít nhất một yếu tố đánh giá.
- Nhóm 5 Risk Factors chỉ có 3 khách hàng.
- Không thể đưa ra kết luận chắc chắn
  từ nhóm có quy mô mẫu rất nhỏ.
- Risk Factor Count chỉ đếm các yếu tố
  đã được xác định.
- Không có yếu tố được ghi nhận không đồng nghĩa
  với không có rủi ro.
- Các yếu tố có thể tương quan với nhau.
- Risk Factor Count không phải xác suất vỡ nợ.

**Data Completeness:**

| Risk Factors | Factor Coverage | Complete Data Customers |
| -----------: | --------------: | ----------------------: |
|            0 |        90.9183% |                  106285 |
|            1 |        93.3051% |                   97628 |
|            2 |        96.0086% |                   32644 |
|            3 |        98.5683% |                    4432 |
|            4 |        99.7458% |                     233 |
|            5 |       100.0000% |                       3 |

### 6.6. Rule-based Risk Scoring

Xây dựng hệ thống điểm rủi ro thử nghiệm
trên thang 100 điểm.

**Risk Factor Weighting**

| Risk Factor             | Maximum Points |
| :---------------------- | -------------: |
| External Score          |             30 |
| Overdue Credits         |             30 |
| Rejection Rate          |             20 |
| Debt-to-Credit Ratio    |             15 |
| Annuity-to-Income Ratio |              5 |
| Total                   |            100 |

**Scoring Rules**

| Factor         | Condition            | Points |
| :------------- | :------------------- | -----: |
| External Score | 0.6 <= Score <= 1    |      0 |
| External Score | 0.4 <= Score < 0.6   |     10 |
| External Score | 0.2 <= Score < 0.4   |     20 |
| External Score | 0 <= Score < 0.2     |     30 |
| Overdue        | 0 Credits            |      0 |
| Overdue        | 1 Credit             |     15 |
| Overdue        | 2 Credits            |     25 |
| Overdue        | 3+ Credits           |     30 |
| Rejection      | 0%                   |      0 |
| Rejection      | 0% < Rate < 25%      |      5 |
| Rejection      | 25% <= Rate < 50%    |     10 |
| Rejection      | 50% <= Rate <= 100%  |     20 |
| Debt Ratio     | 0% <= Ratio < 25%    |      0 |
| Debt Ratio     | 25% <= Ratio < 50%   |      5 |
| Debt Ratio     | 50% <= Ratio <= 100% |     10 |
| Debt Ratio     | Ratio > 100%         |     15 |
| ATI            | 0% <= ATI < 10%      |      0 |
| ATI            | 10% <= ATI < 30%     |      2 |
| ATI            | ATI >= 30%           |      5 |

**Score Calculation**

Raw Risk Score =
SUM(Available Component Scores)

Available Max Score =
SUM(Maximum Points of Available Factors)

Normalized Risk Score =
(Raw Risk Score / Available Max Score) \* 100

Factor Coverage =
(Known Factor Count / 5) \* 100

Score Coverage =
(Available Max Score / 100) \* 100

**Scoring Principles:**

- Điểm cao hơn thể hiện nhiều tín hiệu rủi ro hơn
  theo bộ quy tắc thử nghiệm.
- Yếu tố thiếu thông tin được giữ NULL.
- Không mặc định yếu tố chưa xác định bằng 0.
- Overdue Score yêu cầu xác định đầy đủ
  số khoản tín dụng mang cờ quá hạn.
- Sử dụng NULLIF để tránh chia cho 0.
- Tính đồng thời điểm số và độ bao phủ dữ liệu.
- Phân biệt Factor Coverage và Score Coverage.
- Trọng số được lựa chọn dựa trên EDA
  và giả định phân tích.
- Trọng số chưa được huấn luyện hoặc tối ưu
  bằng phương pháp thống kê hay Machine Learning.
- Normalized Risk Score không phải PD.
- Không sử dụng TARGET trong công thức tính điểm
  của từng khách hàng.
- TARGET được dùng để đánh giá kết quả phân tầng.
- Tuy nhiên, việc lựa chọn quy tắc dựa trên EDA
  có TARGET có thể gây thiên lệch trong mẫu.

**Execution Result:**

- SQL executed successfully.
- Total output rows: 307511.
- Output grain: Customer-level.
- Không tạo bảng tích hợp vật lý.
- Phạm vi toàn bộ điểm số chưa được xác nhận
  riêng bằng truy vấn kiểm định Q6.

### 6.7. Risk Tier Segmentation

**Risk Tier Definition**

| Risk Tier                | Score Range                     |
| :----------------------- | :------------------------------ |
| Very Low Risk            | 0 <= Score < 20                 |
| Low Risk                 | 20 <= Score < 40                |
| Medium Risk              | 40 <= Score < 60                |
| High Risk                | 60 <= Score < 80                |
| Very High Risk           | 80 <= Score <= 100              |
| Insufficient Information | Coverage < 70% or Score is NULL |

**Risk Tier Results**

| Risk Tier                | Customers | Defaults | Default Rate | Risk Lift |
| :----------------------- | --------: | -------: | -----------: | --------: |
| Very Low Risk            |    141273 |     6134 |      4.3419% |  0.537844 |
| Low Risk                 |     99108 |     9671 |      9.7580% |  1.208743 |
| Medium Risk              |     21073 |     4137 |     19.6318% |  2.431815 |
| High Risk                |      1110 |      380 |     34.2342% |  4.240646 |
| Very High Risk           |        21 |       13 |     61.9048% |  7.668236 |
| Insufficient Information |     44926 |     4490 |      9.9942% |  1.237998 |

**Portfolio Distribution**

| Risk Tier    | Customer % | Default Contribution | Current Credit % |
| :----------- | ---------: | -------------------: | ---------------: |
| Very Low     |   45.9408% |             24.7090% |         49.2342% |
| Low          |   32.2291% |             38.9567% |         30.7747% |
| Medium       |    6.8528% |             16.6647% |          6.0501% |
| High         |    0.3610% |              1.5307% |          0.2903% |
| Very High    |    0.0068% |              0.0524% |          0.0055% |
| Insufficient |   14.6096% |             18.0866% |         13.6451% |

**Business Insights:**

- Default Rate tăng liên tục qua 5 Risk Tiers.
- Very Low Risk có Default Rate 4.3419%.
- Very High Risk có Default Rate 61.9048%.
- Risk Lift của Very High Risk đạt 7.668236.
- Tuy nhiên, nhóm này chỉ có 21 khách hàng.
- Có 262,585 khách hàng đủ điều kiện phân tầng.
- Tỷ lệ khách hàng được phân tầng đạt 85.3904%.
- Có 44,926 khách hàng thuộc
  Insufficient Information.
- Nhóm thiếu thông tin có Default Rate 9.9942%.
- Nhóm này đóng góp 18.0866% tổng defaults.
- Low Risk đóng góp nhiều nhất vào tổng defaults.
- Very Low Risk tập trung 49.2342%
  giá trị tín dụng hiện tại.
- Cần đánh giá Coverage trước Risk Score.
- Không nên xem nhóm thiếu thông tin
  là nhóm có rủi ro thấp.

### 6.8. Risk Concentration and Customer Profiling

**Cumulative Risk Concentration**

| Review Scope     | Cumulative Customers | Cumulative Defaults | Customer % | Default Capture % | Cumulative Lift |
| :--------------- | -------------------: | ------------------: | ---------: | ----------------: | --------------: |
| Very High        |                   21 |                  13 |    0.0068% |           0.0524% |        7.668236 |
| High and Above   |                 1131 |                 393 |    0.3678% |           1.5831% |        4.304288 |
| Medium and Above |                22204 |                4530 |    7.2206% |          18.2477% |        2.527193 |
| Low and Above    |               121312 |               14201 |   39.4496% |          57.2044% |        1.450062 |
| All Scored Tiers |               262585 |               20335 |   85.3904% |          81.9134% |        0.959281 |

**Cumulative Financial Concentration**

| Review Scope     | Cumulative Credit % | Cumulative Debt % |
| :--------------- | ------------------: | ----------------: |
| Very High        |             0.0055% |           0.0231% |
| High and Above   |             0.2959% |           0.6934% |
| Medium and Above |             6.3460% |          11.4976% |
| Low and Above    |            37.1207% |          55.2491% |
| All Scored Tiers |            86.3549% |          99.9853% |

**Business Insights:**

- High Risk trở lên có 1,131 khách hàng.
- Cumulative Default Rate của nhóm đạt 34.7480%.
- Cumulative Lift đạt 4.304288.
- Medium Risk trở lên chiếm 7.2206% khách hàng
  và bao phủ 18.2477% tổng defaults.
- Cumulative Lift của phạm vi này đạt 2.527193.
- Low Risk trở lên chiếm 39.4496% khách hàng
  và bao phủ 57.2044% tổng defaults.
- Các tầng đủ thông tin bao phủ
  81.9134% tổng defaults.
- Các tầng này tập trung 86.3549%
  giá trị tín dụng hiện tại.
- Các tầng này tập trung 99.9853%
  tổng dư nợ Bureau được ghi nhận.
- Insufficient Information được phân tích riêng.
- Không đưa nhóm thiếu thông tin vào thứ tự
  xếp hạng rủi ro lũy kế.
- Mẫu số vẫn là toàn bộ danh mục.
- Cumulative KPIs của nhóm này được giữ NULL.
- Không coi Default Capture trên dữ liệu lịch sử
  là hiệu quả phát hiện rủi ro trong tương lai.

**Customer Risk Profiling**

| Risk Tier    | Avg Score |    Avg Income | EXT_SOURCE_2 | Avg Rejection | Avg Debt Ratio |
| :----------- | --------: | ------------: | -----------: | ------------: | -------------: |
| Very Low     |  9.176875 | 178442.013320 |     0.632675 |      0.045368 |       0.240119 |
| Low          | 26.926147 | 163465.978592 |     0.419736 |      0.160396 |       0.393818 |
| Medium       | 44.819087 | 161102.499869 |     0.226242 |      0.321972 |       0.536111 |
| High         | 62.986699 | 151338.385135 |     0.127701 |      0.565739 |       0.691419 |
| Very High    | 83.726190 | 137142.857142 |     0.108773 |      0.538716 |       0.725354 |
| Insufficient | 27.908763 | 154289.578850 |     0.496917 |      0.093503 |       0.322560 |

**Profiling Observations:**

- Thu nhập trung bình giảm qua 5 tầng rủi ro.
- External Score giảm khi Risk Score tăng.
- Debt-to-Credit Ratio tăng qua 5 tầng rủi ro.
- Rejection Rate nhìn chung cao hơn
  ở các tầng rủi ro cao.
- Active Credit Rate nhìn chung tăng.
- Nhóm Very High có 21/21 khách hàng
  mang cờ quá hạn.
- Average Score của Insufficient Information
  không nên được so sánh trực tiếp với các
  tầng đủ thông tin.
- Một phần sự phân hóa đặc điểm khách hàng
  là hệ quả của chính scoring rules.
- Không diễn giải các đặc điểm này
  như bằng chứng nhân quả.

### 6.9. Overall Risk Segmentation Insights

#### Key Risk Drivers

Các biến đáng chú ý trong phân tích mô tả:

- External Score.
- Overdue Credit Count.
- Previous Rejection Rate.
- Debt-to-Credit Ratio.
- Bureau Credit Recency.
- Previous Application Recency.
- Active Credit Rate.
- Employment Duration.
- Credit-to-Income Ratio.
- Annuity-to-Income Ratio.

External Score, Overdue và Debt-to-Credit Ratio
thể hiện sự phân hóa rủi ro đáng chú ý.

Không sử dụng Risk Lift của phân khúc đơn lẻ
như Feature Importance của mô hình dự báo.

#### Integrated Risk Framework

Risk Analysis Framework:

1. Portfolio Overview.
2. Customer Demographics.
3. Financial Risk Analysis.
4. Previous Application Analysis.
5. Bureau Analysis.
6. Integrated Risk Segmentation.
7. Risk Factor Identification.
8. Rule-based Risk Scoring.
9. Risk Tier Classification.
10. Risk Concentration and Customer Profiling.

#### SQL Techniques Applied

- SELECT, WHERE, GROUP BY, HAVING.
- CASE WHEN.
- INNER JOIN and LEFT JOIN.
- Multiple LEFT JOIN.
- Common Table Expressions (CTE).
- CROSS JOIN.
- CROSS APPLY.
- VALUES.
- COALESCE.
- NULLIF.
- CAST.
- SUM, COUNT, AVG, MIN, MAX.
- STDEV.
- PERCENTILE_CONT.
- NTILE.
- DENSE_RANK.
- Window Functions.
- PARTITION BY.
- Running Total.
- ROWS BETWEEN UNBOUNDED PRECEDING
  AND CURRENT ROW.
- Conditional Aggregation.
- Customer-level Aggregation.
- Dynamic Segmentation.
- Risk Flag Engineering.
- Rule-based Scoring.
- Cumulative Gains Analysis.

#### Business KPI Framework

Portfolio KPIs:

- Total Customers.
- Default Customers.
- Non-default Customers.
- Portfolio Default Rate.
- Total Credit Amount.
- Average Credit Amount.
- Average Income.
- Average Annuity.

Risk KPIs:

- Default Rate.
- Risk Lift.
- Default Contribution.
- Risk Factor Count.
- Raw Risk Score.
- Normalized Risk Score.
- Risk Tier.

Financial KPIs:

- Credit-to-Income Ratio.
- Annuity-to-Income Ratio.
- Debt-to-Income Ratio.
- Debt-to-Credit Ratio.
- Credit Concentration.
- Debt Concentration.
- Default Customer Credit Percentage.

Historical KPIs:

- Previous Application Frequency.
- Approval Rate.
- Rejection Rate.
- Cancellation Rate.
- Unused Offer Rate.
- Credit Application Ratio.
- Application Recency.
- Bureau Credit Frequency.
- Active Credit Rate.
- Closed Credit Rate.
- Overdue Credit Rate.
- Bureau Credit Recency.

Data Quality KPIs:

- History Coverage.
- Debt Coverage.
- Overdue Coverage.
- Matched Credit Coverage.
- Factor Coverage.
- Score Coverage.

Risk Concentration KPIs:

- Cumulative Customers.
- Cumulative Defaults.
- Cumulative Customer Percentage.
- Cumulative Default Capture.
- Cumulative Default Rate.
- Cumulative Lift.
- Cumulative Credit Percentage.
- Cumulative Debt Percentage.

#### Analytical Limitations

- TARGET = 1 phản ánh khó khăn thanh toán
  theo định nghĩa của bộ dữ liệu.
- Default Rate là tỷ lệ TARGET = 1 quan sát được.
- Default Rate không phải PD dự báo.
- Giá trị tín dụng của TARGET = 1
  không phải tổn thất tín dụng thực tế.
- Chưa có LGD và EAD phù hợp
  để tính Expected Credit Loss.
- Các kết quả chỉ phản ánh mối liên hệ thống kê.
- Không chứng minh quan hệ nhân quả.
- Không có lịch sử không đồng nghĩa
  với chưa từng vay.
- Thiếu dữ liệu không đồng nghĩa với rủi ro thấp.
- Các biến tài chính có thể chịu ảnh hưởng
  của giá trị cực trị.
- Các biến lịch sử có thể tương quan với nhau.
- Không cộng hoặc nhân trực tiếp Risk Lift.
- Các nhóm có quy mô mẫu nhỏ
  cần được diễn giải thận trọng.
- Ngưỡng 100 khách hàng không bảo đảm
  ý nghĩa thống kê.
- Trọng số Risk Score mang tính thử nghiệm.
- Ngưỡng Risk Tier mang tính thử nghiệm.
- Ngưỡng Score Coverage 70% mang tính thử nghiệm.
- Chuẩn hóa điểm khi thiếu dữ liệu không bảo đảm
  tính tương đương giữa các khách hàng.
- Scoring rules được lựa chọn từ chính dữ liệu EDA.
- Kết quả hiện tại là đánh giá trong mẫu.
- Chưa có Train/Test Validation.
- Chưa có Out-of-time Validation.
- Chưa có ROC-AUC, Gini, KS và Calibration.
- Chưa đánh giá đầy đủ Data Leakage.
- Chưa đánh giá Fairness và Model Stability.
- Không sử dụng các kết quả như một hệ thống
  phê duyệt tín dụng thực tế.

#### Further Development

- Xây dựng Analytical Data Mart.
- Thiết kế Star Schema.
- Chuẩn hóa Dimension và Fact Tables.
- Thiết lập quan hệ dữ liệu.
- Xây dựng KPI bằng DAX.
- Thực hiện Python EDA.
- Phân tích tương quan giữa các Risk Factors.
- Kiểm định mô hình trên dữ liệu ngoài mẫu.
- Xây dựng Risk Dashboard trong Power BI.
- Hoàn thiện tài liệu dự án.
- Quản lý phiên bản bằng Git và GitHub.

**SQL Source:**
[06_risk_segmentation.sql](../sql/05_analysis/06_risk_segmentation.sql)
