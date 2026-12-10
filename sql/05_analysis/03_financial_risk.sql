USE CreditRisk;
GO

-- Q1. Income Segmentation Analysis

;WITH portfolio_summary AS (
    SELECT
        COUNT(*) AS portfolio_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS portfolio_defaults

    FROM dbo.application_train
),

income_segment AS (
    SELECT
        sk_id_curr,
        target,
        amt_income,
        amt_credit,
        amt_annuity,
        credit_income_ratio,
        annuity_income_ratio,
        is_income_outlier,

        NTILE(5) OVER(
            ORDER BY amt_income, sk_id_curr
        ) AS income_quintile

    FROM dbo.application_train

    WHERE amt_income > 0
),

income_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (ORDER BY amt_income)
            OVER(PARTITION BY income_quintile)
            AS median_income

    FROM income_segment
),

income_summary AS (
    SELECT
        income_quintile,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        MIN(amt_income) AS min_income,

        MAX(amt_income) AS max_income,

        AVG(amt_income) AS avg_income,

        MAX(median_income) AS median_income,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_annuity) AS avg_annuity,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        SUM(CASE WHEN is_income_outlier = 1
            THEN 1 ELSE 0 END)
            AS income_outlier_count

    FROM income_median

    GROUP BY income_quintile
)

SELECT
    i.income_quintile,

    CASE i.income_quintile
        WHEN 1 THEN 'Very Low Income'
        WHEN 2 THEN 'Low Income'
        WHEN 3 THEN 'Middle Income'
        WHEN 4 THEN 'High Income'
        WHEN 5 THEN 'Very High Income'
    END AS income_segment,

    i.total_customers,
    i.default_customers,
    i.non_default_customers,

    CAST(
        100.0 * i.default_customers
        / NULLIF(i.total_customers, 0)
        AS DECIMAL(10,4)
    ) AS default_rate_pct,

    CAST(
        100.0 * i.total_customers
        / NULLIF(p.portfolio_customers, 0)
        AS DECIMAL(10,4)
    ) AS customer_pct,

    CAST(
        100.0 * i.default_customers
        / NULLIF(p.portfolio_defaults, 0)
        AS DECIMAL(10,4)
    ) AS default_contribution_pct,

    CAST(
        100.0 * p.portfolio_defaults
        / NULLIF(p.portfolio_customers, 0)
        AS DECIMAL(10,4)
    ) AS portfolio_default_rate_pct,

    CAST(
        (1.0 * i.default_customers
            / NULLIF(i.total_customers, 0))
        /
        NULLIF(
            1.0 * p.portfolio_defaults
            / NULLIF(p.portfolio_customers, 0),
            0
        )
        AS DECIMAL(18,6)
    ) AS risk_lift,

    i.min_income,
    i.max_income,
    i.avg_income,
    i.median_income,
    i.total_credit,
    i.avg_credit,
    i.avg_annuity,
    i.avg_credit_income_ratio,
    i.avg_annuity_income_ratio,
    i.income_outlier_count

FROM income_summary AS i

CROSS JOIN portfolio_summary AS p

ORDER BY i.income_quintile;

-- Q2. Credit Amount Segmentation

WITH portfolio_summary AS (
    SELECT
        COUNT(*) AS portfolio_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS portfolio_defaults,

        SUM(amt_credit) AS portfolio_credit

    FROM dbo.application_train
),

credit_percentile AS (
    SELECT
        target,
        amt_credit,
        amt_income,
        amt_annuity,
        credit_income_ratio,
        annuity_income_ratio,

        PERCENTILE_CONT(0.25)
            WITHIN GROUP (ORDER BY amt_credit)
            OVER() AS p25,

        PERCENTILE_CONT(0.50)
            WITHIN GROUP (ORDER BY amt_credit)
            OVER() AS p50,

        PERCENTILE_CONT(0.75)
            WITHIN GROUP (ORDER BY amt_credit)
            OVER() AS p75,

        PERCENTILE_CONT(0.95)
            WITHIN GROUP (ORDER BY amt_credit)
            OVER() AS p95

    FROM dbo.application_train

    WHERE amt_credit > 0
),

credit_segment AS (
    SELECT
        *,

        CASE
            WHEN amt_credit <= p25 THEN 1
            WHEN amt_credit <= p50 THEN 2
            WHEN amt_credit <= p75 THEN 3
            WHEN amt_credit <= p95 THEN 4
            ELSE 5
        END AS credit_segment_id

    FROM credit_percentile
),

credit_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (ORDER BY amt_credit)
            OVER(PARTITION BY credit_segment_id)
            AS median_credit

    FROM credit_segment
),

credit_summary AS (
    SELECT
        credit_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        MIN(amt_credit) AS min_credit,

        MAX(amt_credit) AS max_credit,

        AVG(amt_credit) AS avg_credit,

        MAX(median_credit) AS median_credit,

        SUM(amt_credit) AS total_credit,

        AVG(amt_income) AS avg_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM credit_median

    GROUP BY credit_segment_id
)

SELECT
    c.credit_segment_id,

    CASE c.credit_segment_id
        WHEN 1 THEN 'Very Small Credit'
        WHEN 2 THEN 'Small Credit'
        WHEN 3 THEN 'Medium Credit'
        WHEN 4 THEN 'Large Credit'
        WHEN 5 THEN 'Very Large Credit'
    END AS credit_segment,

    c.total_customers,
    c.default_customers,
    c.non_default_customers,

    CAST(
        100.0 * c.default_customers
        / NULLIF(c.total_customers, 0)
        AS DECIMAL(10,4)
    ) AS default_rate_pct,

    CAST(
        100.0 * c.total_customers
        / NULLIF(p.portfolio_customers, 0)
        AS DECIMAL(10,4)
    ) AS customer_pct,

    CAST(
        100.0 * c.default_customers
        / NULLIF(p.portfolio_defaults, 0)
        AS DECIMAL(10,4)
    ) AS default_contribution_pct,

    CAST(
        100.0 * p.portfolio_defaults
        / NULLIF(p.portfolio_customers, 0)
        AS DECIMAL(10,4)
    ) AS portfolio_default_rate_pct,

    CAST(
        (1.0 * c.default_customers
            / NULLIF(c.total_customers, 0))
        /
        NULLIF(
            1.0 * p.portfolio_defaults
            / NULLIF(p.portfolio_customers, 0),
            0
        )
        AS DECIMAL(18,6)
    ) AS risk_lift,

    c.min_credit,
    c.max_credit,
    c.avg_credit,
    c.median_credit,
    c.total_credit,

    CAST(
        100.0 * c.total_credit
        / NULLIF(p.portfolio_credit, 0)
        AS DECIMAL(10,4)
    ) AS credit_pct,

    c.avg_income,
    c.avg_annuity,
    c.avg_credit_income_ratio,
    c.avg_annuity_income_ratio

FROM credit_summary AS c

CROSS JOIN portfolio_summary AS p

ORDER BY c.credit_segment_id;

-- Q3. Credit-to-Income Ratio Analysis

WITH ratio_segment AS (
    SELECT
        target,
        amt_credit,
        amt_income,
        amt_annuity,
        credit_income_ratio,
        annuity_income_ratio,
        is_income_outlier,

        CASE
            WHEN credit_income_ratio IS NULL THEN 7
            WHEN credit_income_ratio < 0 THEN 7
            WHEN credit_income_ratio < 1 THEN 1
            WHEN credit_income_ratio < 2 THEN 2
            WHEN credit_income_ratio < 3 THEN 3
            WHEN credit_income_ratio < 5 THEN 4
            WHEN credit_income_ratio < 10 THEN 5
            ELSE 6
        END AS ratio_segment_id

    FROM dbo.application_train
),

ratio_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (ORDER BY credit_income_ratio)
            OVER(PARTITION BY ratio_segment_id)
            AS median_credit_income_ratio

    FROM ratio_segment
),

ratio_summary AS (
    SELECT
        ratio_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        MIN(credit_income_ratio)
            AS min_credit_income_ratio,

        MAX(credit_income_ratio)
            AS max_credit_income_ratio,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        MAX(median_credit_income_ratio)
            AS median_credit_income_ratio,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        SUM(CASE WHEN is_income_outlier = 1
            THEN 1 ELSE 0 END)
            AS income_outlier_count

    FROM ratio_median

    GROUP BY ratio_segment_id
)

SELECT
    ratio_segment_id,

    CASE ratio_segment_id
        WHEN 1 THEN 'Under 1x'
        WHEN 2 THEN '1-2x'
        WHEN 3 THEN '2-3x'
        WHEN 4 THEN '3-5x'
        WHEN 5 THEN '5-10x'
        WHEN 6 THEN '10x and above'
        WHEN 7 THEN 'Unknown / Invalid'
    END AS ratio_segment,

    total_customers,
    default_customers,
    non_default_customers,

    CAST(
        100.0 * default_customers
        / NULLIF(total_customers, 0)
        AS DECIMAL(10,4)
    ) AS default_rate_pct,

    CAST(
        100.0 * total_customers
        / NULLIF(SUM(total_customers) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS customer_pct,

    CAST(
        100.0 * default_customers
        / NULLIF(SUM(default_customers) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS default_contribution_pct,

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
    ) AS risk_lift,

    min_credit_income_ratio,
    max_credit_income_ratio,
    avg_credit_income_ratio,
    median_credit_income_ratio,

    total_credit,

    CAST(
        100.0 * total_credit
        / NULLIF(SUM(total_credit) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS credit_pct,

    avg_credit,
    avg_income,
    avg_annuity,
    avg_annuity_income_ratio,
    income_outlier_count

FROM ratio_summary

ORDER BY ratio_segment_id;

-- Q4. Annuity-to-Income Ratio Analysis

WITH ratio_segment AS (
    SELECT
        target,
        amt_credit,
        amt_income,
        amt_annuity,
        credit_income_ratio,
        annuity_income_ratio,
        is_income_outlier,

        CASE
            WHEN annuity_income_ratio IS NULL THEN 7
            WHEN annuity_income_ratio < 0 THEN 7
            WHEN annuity_income_ratio < 0.10 THEN 1
            WHEN annuity_income_ratio < 0.20 THEN 2
            WHEN annuity_income_ratio < 0.30 THEN 3
            WHEN annuity_income_ratio < 0.40 THEN 4
            WHEN annuity_income_ratio < 0.50 THEN 5
            ELSE 6
        END AS ratio_segment_id

    FROM dbo.application_train
),

ratio_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (ORDER BY annuity_income_ratio)
            OVER(PARTITION BY ratio_segment_id)
            AS median_annuity_income_ratio

    FROM ratio_segment
),

ratio_summary AS (
    SELECT
        ratio_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        MIN(annuity_income_ratio)
            AS min_annuity_income_ratio,

        MAX(annuity_income_ratio)
            AS max_annuity_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        MAX(median_annuity_income_ratio)
            AS median_annuity_income_ratio,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        SUM(CASE WHEN is_income_outlier = 1
            THEN 1 ELSE 0 END)
            AS income_outlier_count

    FROM ratio_median

    GROUP BY ratio_segment_id
)

SELECT
    ratio_segment_id,

    CASE ratio_segment_id
        WHEN 1 THEN 'Under 10%'
        WHEN 2 THEN '10-20%'
        WHEN 3 THEN '20-30%'
        WHEN 4 THEN '30-40%'
        WHEN 5 THEN '40-50%'
        WHEN 6 THEN '50% and above'
        WHEN 7 THEN 'Unknown / Invalid'
    END AS ratio_segment,

    total_customers,
    default_customers,
    non_default_customers,

    CAST(
        100.0 * default_customers
        / NULLIF(total_customers, 0)
        AS DECIMAL(10,4)
    ) AS default_rate_pct,

    CAST(
        100.0 * total_customers
        / NULLIF(SUM(total_customers) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS customer_pct,

    CAST(
        100.0 * default_customers
        / NULLIF(SUM(default_customers) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS default_contribution_pct,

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
    ) AS risk_lift,

    min_annuity_income_ratio,
    max_annuity_income_ratio,
    avg_annuity_income_ratio,
    median_annuity_income_ratio,

    total_credit,

    CAST(
        100.0 * total_credit
        / NULLIF(SUM(total_credit) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS credit_pct,

    avg_credit,
    avg_income,
    avg_annuity,
    avg_credit_income_ratio,
    income_outlier_count

FROM ratio_summary

ORDER BY ratio_segment_id;

-- Q5. Employment Length Analysis

WITH employment_segment AS (
    SELECT
        target,
        income_type,
        years_employed,
        is_employed_anomaly,
        amt_credit,
        amt_income,
        amt_annuity,
        credit_income_ratio,
        annuity_income_ratio,

        CASE
            WHEN is_employed_anomaly = 1 THEN 7
            WHEN years_employed IS NULL THEN 8
            WHEN years_employed < 0 THEN 8
            WHEN years_employed < 1 THEN 1
            WHEN years_employed < 3 THEN 2
            WHEN years_employed < 5 THEN 3
            WHEN years_employed < 10 THEN 4
            WHEN years_employed < 20 THEN 5
            ELSE 6
        END AS employment_segment_id

    FROM dbo.application_train
),

employment_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (ORDER BY years_employed)
            OVER(PARTITION BY employment_segment_id)
            AS median_years_employed

    FROM employment_segment
),

employment_summary AS (
    SELECT
        employment_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        MIN(years_employed) AS min_years_employed,

        MAX(years_employed) AS max_years_employed,

        AVG(years_employed) AS avg_years_employed,

        MAX(median_years_employed)
            AS median_years_employed,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        SUM(CASE WHEN income_type = 'Pensioner'
            THEN 1 ELSE 0 END) AS pensioner_count,

        SUM(CASE WHEN is_employed_anomaly = 1
            THEN 1 ELSE 0 END)
            AS employment_anomaly_count

    FROM employment_median

    GROUP BY employment_segment_id
)

SELECT
    employment_segment_id,

    CASE employment_segment_id
        WHEN 1 THEN 'Under 1 year'
        WHEN 2 THEN '1-3 years'
        WHEN 3 THEN '3-5 years'
        WHEN 4 THEN '5-10 years'
        WHEN 5 THEN '10-20 years'
        WHEN 6 THEN '20+ years'
        WHEN 7 THEN 'Employment Anomaly'
        WHEN 8 THEN 'Unknown / Invalid'
    END AS employment_segment,

    total_customers,
    default_customers,
    non_default_customers,

    CAST(
        100.0 * default_customers
        / NULLIF(total_customers, 0)
        AS DECIMAL(10,4)
    ) AS default_rate_pct,

    CAST(
        100.0 * total_customers
        / NULLIF(SUM(total_customers) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS customer_pct,

    CAST(
        100.0 * default_customers
        / NULLIF(SUM(default_customers) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS default_contribution_pct,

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
    ) AS risk_lift,

    min_years_employed,
    max_years_employed,
    avg_years_employed,
    median_years_employed,
    total_credit,
    avg_credit,
    avg_income,
    avg_annuity,
    avg_credit_income_ratio,
    avg_annuity_income_ratio,
    pensioner_count,

    CAST(
        100.0 * pensioner_count
        / NULLIF(total_customers, 0)
        AS DECIMAL(10,4)
    ) AS pensioner_pct,

    employment_anomaly_count

FROM employment_summary

ORDER BY employment_segment_id;

-- Q6. External Source Scores Analysis

WITH source_data AS (
    SELECT
        sk_id_curr,
        target,
        amt_credit,
        amt_income,
        credit_income_ratio,
        annuity_income_ratio,
        'EXT_SOURCE_1' AS source_name,
        ext_source_1 AS source_score

    FROM dbo.application_train

    UNION ALL

    SELECT
        sk_id_curr,
        target,
        amt_credit,
        amt_income,
        credit_income_ratio,
        annuity_income_ratio,
        'EXT_SOURCE_2',
        ext_source_2

    FROM dbo.application_train

    UNION ALL

    SELECT
        sk_id_curr,
        target,
        amt_credit,
        amt_income,
        credit_income_ratio,
        annuity_income_ratio,
        'EXT_SOURCE_3',
        ext_source_3

    FROM dbo.application_train
),

score_segment AS (
    SELECT
        *,

        CASE
            WHEN source_score IS NULL THEN 6
            WHEN source_score < 0
                OR source_score > 1 THEN 7
            WHEN source_score < 0.2 THEN 1
            WHEN source_score < 0.4 THEN 2
            WHEN source_score < 0.6 THEN 3
            WHEN source_score < 0.8 THEN 4
            ELSE 5
        END AS score_segment_id

    FROM source_data
),

score_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (ORDER BY source_score)
            OVER(
                PARTITION BY
                    source_name,
                    score_segment_id
            ) AS median_score

    FROM score_segment
),

score_summary AS (
    SELECT
        source_name,
        score_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        MIN(source_score) AS min_score,

        MAX(source_score) AS max_score,

        AVG(source_score) AS avg_score,

        MAX(median_score) AS median_score,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM score_median

    GROUP BY
        source_name,
        score_segment_id
)

SELECT
    source_name,
    score_segment_id,

    CASE score_segment_id
        WHEN 1 THEN 'Very Low Score'
        WHEN 2 THEN 'Low Score'
        WHEN 3 THEN 'Medium Score'
        WHEN 4 THEN 'High Score'
        WHEN 5 THEN 'Very High Score'
        WHEN 6 THEN 'Missing Score'
        WHEN 7 THEN 'Invalid Score'
    END AS score_segment,

    total_customers,
    default_customers,
    non_default_customers,

    CAST(
        100.0 * default_customers
        / NULLIF(total_customers, 0)
        AS DECIMAL(10,4)
    ) AS default_rate_pct,

    CAST(
        100.0 * total_customers
        / NULLIF(
            SUM(total_customers) OVER(
                PARTITION BY source_name
            ), 0
        )
        AS DECIMAL(10,4)
    ) AS customer_pct,

    CAST(
        100.0 * default_customers
        / NULLIF(
            SUM(default_customers) OVER(
                PARTITION BY source_name
            ), 0
        )
        AS DECIMAL(10,4)
    ) AS default_contribution_pct,

    CAST(
        100.0 * SUM(default_customers) OVER(
            PARTITION BY source_name
        )
        / NULLIF(
            SUM(total_customers) OVER(
                PARTITION BY source_name
            ), 0
        )
        AS DECIMAL(10,4)
    ) AS portfolio_default_rate_pct,

    CAST(
        (1.0 * default_customers
            / NULLIF(total_customers, 0))
        /
        NULLIF(
            1.0 * SUM(default_customers) OVER(
                PARTITION BY source_name
            )
            / NULLIF(
                SUM(total_customers) OVER(
                    PARTITION BY source_name
                ), 0
            ),
            0
        )
        AS DECIMAL(18,6)
    ) AS risk_lift,

    min_score,
    max_score,
    avg_score,
    median_score,
    total_credit,
    avg_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio

FROM score_summary

ORDER BY
    source_name,
    score_segment_id;

-- Q7. Combined Financial Risk Analysis

WITH portfolio_summary AS (
    SELECT
        COUNT(*) AS portfolio_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS portfolio_defaults,

        SUM(amt_credit) AS portfolio_credit

    FROM dbo.application_train
),

financial_segment AS (
    SELECT
        target,
        amt_credit,
        amt_income,
        amt_annuity,
        credit_income_ratio,
        annuity_income_ratio,
        ext_source_2,

        CASE
            WHEN credit_income_ratio IS NULL
                OR credit_income_ratio < 0
                THEN 'Unknown CTI'

            WHEN credit_income_ratio < 2
                THEN 'Low CTI'

            WHEN credit_income_ratio < 5
                THEN 'Medium CTI'

            ELSE 'High CTI'
        END AS cti_segment,

        CASE
            WHEN annuity_income_ratio IS NULL
                OR annuity_income_ratio < 0
                THEN 'Unknown ATI'

            WHEN annuity_income_ratio < 0.10
                THEN 'Low ATI'

            WHEN annuity_income_ratio < 0.30
                THEN 'Medium ATI'

            ELSE 'High ATI'
        END AS ati_segment,

        CASE
            WHEN ext_source_2 IS NULL
                OR ext_source_2 < 0
                OR ext_source_2 > 1
                THEN 'Unknown Score'

            WHEN ext_source_2 < 0.4
                THEN 'Low Score'

            WHEN ext_source_2 < 0.6
                THEN 'Medium Score'

            ELSE 'High Score'
        END AS score_segment

    FROM dbo.application_train
),

financial_summary AS (
    SELECT
        cti_segment,
        ati_segment,
        score_segment,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        AVG(ext_source_2)
            AS avg_external_score

    FROM financial_segment

    GROUP BY
        cti_segment,
        ati_segment,
        score_segment

    HAVING COUNT(*) >= 100
),

financial_risk AS (
    SELECT
        f.cti_segment,
        f.ati_segment,
        f.score_segment,
        f.total_customers,
        f.default_customers,
        f.non_default_customers,

        CAST(
            100.0 * f.default_customers
            / NULLIF(f.total_customers, 0)
            AS DECIMAL(10,4)
        ) AS default_rate_pct,

        CAST(
            100.0 * f.total_customers
            / NULLIF(p.portfolio_customers, 0)
            AS DECIMAL(10,4)
        ) AS customer_pct,

        CAST(
            100.0 * f.default_customers
            / NULLIF(p.portfolio_defaults, 0)
            AS DECIMAL(10,4)
        ) AS default_contribution_pct,

        CAST(
            100.0 * p.portfolio_defaults
            / NULLIF(p.portfolio_customers, 0)
            AS DECIMAL(10,4)
        ) AS portfolio_default_rate_pct,

        CAST(
            (1.0 * f.default_customers
                / NULLIF(f.total_customers, 0))
            /
            NULLIF(
                1.0 * p.portfolio_defaults
                / NULLIF(p.portfolio_customers, 0),
                0
            )
            AS DECIMAL(18,6)
        ) AS risk_lift,

        f.total_credit,

        CAST(
            100.0 * f.total_credit
            / NULLIF(p.portfolio_credit, 0)
            AS DECIMAL(10,4)
        ) AS credit_pct,

        f.avg_credit,
        f.avg_income,
        f.avg_annuity,
        f.avg_credit_income_ratio,
        f.avg_annuity_income_ratio,
        f.avg_external_score

    FROM financial_summary AS f

    CROSS JOIN portfolio_summary AS p
)

SELECT
    *,

    DENSE_RANK() OVER(
        ORDER BY risk_lift DESC
    ) AS risk_rank,

    DENSE_RANK() OVER(
        ORDER BY default_customers DESC
    ) AS contribution_rank

FROM financial_risk

ORDER BY
    risk_rank,
    contribution_rank;