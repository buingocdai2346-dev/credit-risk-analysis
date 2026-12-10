--tổng quan danh mục hồ sơ tín dụng hiện tại,quy mô khách hàng,
--số lượng hồ sơ gặp khó khăn trong thanh toán, tỷ lệ rủi ro và tổng giá trị tín dụng

SELECT 
	COUNT(*) AS total_customers,
	SUM(CASE WHEN target = 1 
		THEN 1 ELSE 0 END) AS default_customers,
	SUM(CASE WHEN target = 0 
		THEN 1 ELSE 0 END) AS non_default_customers,
	CAST(
		100.0 * SUM(CASE WHEN target = 1
						THEN 1 ELSE 0 END)/COUNT(*)
						AS DECIMAL(10,4)
	) AS default_rate_pct,
	SUM(amt_credit) AS total_credit,
	AVG(amt_credit) AS avg_credit,
	AVG(amt_income) AS avg_income,
	AVG(amt_annuity) AS avg_annuity
FROM dbo.application_train;

--Phân tích theo loại hợp đồng vay
--Sản phẩm tín dụng nào có nhiều khách hàng nhất?
--Sản phẩm nào có tỷ lệ khách hàng gặp khó khăn trong thanh toán cao hơn?
--Giá trị khoản vay và thu nhập trung bình khác nhau như thế nào giữa các sản phẩm?
--Sản phẩm nào có mức rủi ro cao hơn mức chung của danh mục (8.0729%)?

SELECT 
	contract_type,
	COUNT(*) AS total_customers,
	SUM(CASE WHEN target = 1 
		THEN 1 ELSE 0 END) AS default_customers,
	SUM(CASE WHEN target = 0
		THEN 1 ELSE 0 END) AS non_default_customers,
	CAST(
		100.0* SUM(CASE WHEN target = 1 THEN 1 ELSE 0 END) /NULLIF(COUNT(*),0) AS DECIMAL(10,4))AS default_rate_pct,
	CAST(
		100.0* COUNT(*) / NULLIF(SUM(COUNT(*)) OVER(),0)AS DECIMAL(10,4))AS customer_pct,
	SUM(amt_credit) AS total_credit,
	AVG(amt_credit) AS avg_credit,
	AVG(amt_income) AS avg_income
FROM dbo.application_train
GROUP BY contract_type
ORDER BY default_rate_pct DESC;

--Relative Risk (Lift)
;WITH contract_summary AS (
    SELECT
        contract_type,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers

    FROM dbo.application_train

    GROUP BY contract_type
)

SELECT
    contract_type,
    total_customers,
    default_customers,

    CAST(
        100.0 * default_customers
        / NULLIF(total_customers, 0)
        AS DECIMAL(10,4)
    ) AS default_rate_pct,

    CAST(
        100.0 * SUM(default_customers) OVER()
        / NULLIF(SUM(total_customers) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS portfolio_default_rate_pct,

    CAST(
        (1.0 * default_customers
            / NULLIF(total_customers, 0))
        /
        NULLIF(
            1.0 * SUM(default_customers) OVER()
            / NULLIF(SUM(total_customers) OVER(), 0),
            0
        )
        AS DECIMAL(18,6)
    ) AS risk_lift

FROM contract_summary

ORDER BY risk_lift DESC;

--Phân tích mức độ mất cân bằng TARGET
--cơ cấu khách hàng và giá trị tín dụng giữa hai nhóm TARGET = 0 và TARGET = 1

SELECT
    target,

    CASE
        WHEN target = 1 THEN 'Default'
        WHEN target = 0 THEN 'Non-default'
        ELSE 'Unknown'
    END AS target_label,

    COUNT(*) AS total_customers,

    CAST(
        100.0 * COUNT(*)
        / NULLIF(SUM(COUNT(*)) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS customer_pct,

    SUM(amt_credit) AS total_credit,

    CAST(
        100.0 * SUM(amt_credit)
        / NULLIF(SUM(SUM(amt_credit)) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS credit_pct,

    AVG(amt_credit) AS avg_credit,

    AVG(amt_income) AS avg_income,

    AVG(credit_income_ratio) AS avg_credit_income_ratio

FROM dbo.application_train

GROUP BY target

ORDER BY target;






