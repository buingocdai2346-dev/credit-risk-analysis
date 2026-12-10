-- Q1. Credit Risk by Age Group

WITH age_segment AS (
    SELECT
        sk_id_curr,
        target,
        age_years,
        amt_credit,
        amt_income,
        amt_annuity,
        credit_income_ratio,
		  
        CASE
            WHEN age_years IS NULL THEN 'Unknown'
            WHEN age_years < 25 THEN 'Under 25'
            WHEN age_years < 35 THEN '25-34'
            WHEN age_years < 45 THEN '35-44'
            WHEN age_years < 55 THEN '45-54'
            WHEN age_years < 65 THEN '55-64'
            ELSE '65+'
        END AS age_group

    FROM dbo.application_train
),

age_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (ORDER BY amt_credit)
            OVER(PARTITION BY age_group)
            AS median_credit,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (ORDER BY amt_income)
            OVER(PARTITION BY age_group)
            AS median_income

    FROM age_segment
),

age_summary AS (
    SELECT
        age_group,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        MAX(median_credit) AS median_credit,

        AVG(amt_income) AS avg_income,

        MAX(median_income) AS median_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio

    FROM age_median

    GROUP BY age_group
)

SELECT
    age_group,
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

    total_credit,
    avg_credit,
    median_credit,
    avg_income,
    median_income,
    avg_annuity,
    avg_credit_income_ratio

FROM age_summary

ORDER BY risk_lift DESC;

-- Q2. Credit Risk by Gender

WITH gender_summary AS (
    SELECT
        gender,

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
            AS avg_annuity_income_ratio

    FROM dbo.application_train

    GROUP BY gender
)

SELECT
    gender,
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

    total_credit,
    avg_credit,
    avg_income,
    avg_annuity,
    avg_credit_income_ratio,
    avg_annuity_income_ratio

FROM gender_summary

ORDER BY risk_lift DESC;


-- Q3. Credit Risk by Education Level

WITH education_median AS (
    SELECT
        education_type,
        target,
        amt_credit,
        amt_income,
        amt_annuity,
        credit_income_ratio,
        annuity_income_ratio,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (ORDER BY amt_income)
            OVER(PARTITION BY education_type)
            AS median_income

    FROM dbo.application_train
),

education_summary AS (
    SELECT
        education_type,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        MAX(median_income) AS median_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM education_median

    GROUP BY education_type
),

education_risk AS (
    SELECT
        education_type,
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

        total_credit,
        avg_credit,
        avg_income,
        median_income,
        avg_annuity,
        avg_credit_income_ratio,
        avg_annuity_income_ratio

    FROM education_summary
)

SELECT
    *,

    DENSE_RANK() OVER(
        ORDER BY risk_lift DESC
    ) AS risk_rank

FROM education_risk

ORDER BY risk_rank;

-- Q4. Credit Risk by Family Status

WITH family_summary AS (
    SELECT
        family_status,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(1.0 * cnt_children) AS avg_children,

        AVG(1.0 * cnt_fam_members) AS avg_family_members,

        AVG(
            amt_income
            / NULLIF(cnt_fam_members, 0)
        ) AS avg_income_per_member,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM dbo.application_train

    GROUP BY family_status
),

family_risk AS (
    SELECT
        family_status,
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

        total_credit,
        avg_credit,
        avg_income,
        avg_annuity,
        avg_children,
        avg_family_members,
        avg_income_per_member,
        avg_credit_income_ratio,
        avg_annuity_income_ratio

    FROM family_summary
)

SELECT
    *,

    DENSE_RANK() OVER(
        ORDER BY risk_lift DESC
    ) AS risk_rank

FROM family_risk

ORDER BY risk_rank;

-- Q5. Credit Risk by Income Type

WITH income_median AS (
    SELECT
        income_type,
        target,
        amt_credit,
        amt_income,
        amt_annuity,
        years_employed,
        is_employed_anomaly,
        credit_income_ratio,
        annuity_income_ratio,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (ORDER BY amt_income)
            OVER(PARTITION BY income_type)
            AS median_income

    FROM dbo.application_train
),

income_summary AS (
    SELECT
        income_type,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        MAX(median_income) AS median_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(years_employed) AS avg_years_employed,

        COUNT(years_employed)
            AS valid_employment_count,

        SUM(CASE WHEN is_employed_anomaly = 1
            THEN 1 ELSE 0 END)
            AS employment_anomaly_count,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM income_median

    GROUP BY income_type
),

income_risk AS (
    SELECT
        income_type,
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

        total_credit,
        avg_credit,
        avg_income,
        median_income,
        avg_annuity,
        avg_years_employed,
        valid_employment_count,

        CAST(
            100.0 * valid_employment_count
            / NULLIF(total_customers, 0)
            AS DECIMAL(10,4)
        ) AS employment_coverage_pct,

        employment_anomaly_count,
        avg_credit_income_ratio,
        avg_annuity_income_ratio

    FROM income_summary
)

SELECT
    *,

    DENSE_RANK() OVER(
        ORDER BY risk_lift DESC
    ) AS risk_rank

FROM income_risk

ORDER BY risk_rank;

-- Q6. Credit Risk by Occupation

WITH portfolio_summary AS (
    SELECT
        COUNT(*) AS portfolio_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS portfolio_defaults

    FROM dbo.application_train
),

occupation_summary AS (
    SELECT
        COALESCE(occupation_type, 'Unknown')
            AS occupation_type,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(years_employed) AS avg_years_employed,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM dbo.application_train

    GROUP BY COALESCE(occupation_type, 'Unknown')

    HAVING COUNT(*) >= 100
),

occupation_risk AS (
    SELECT
        o.occupation_type,
        o.total_customers,
        o.default_customers,
        o.non_default_customers,

        CAST(
            100.0 * o.default_customers
            / NULLIF(o.total_customers, 0)
            AS DECIMAL(10,4)
        ) AS default_rate_pct,

        CAST(
            100.0 * o.total_customers
            / NULLIF(p.portfolio_customers, 0)
            AS DECIMAL(10,4)
        ) AS customer_pct,

        CAST(
            100.0 * o.default_customers
            / NULLIF(p.portfolio_defaults, 0)
            AS DECIMAL(10,4)
        ) AS default_contribution_pct,

        CAST(
            100.0 * p.portfolio_defaults
            / NULLIF(p.portfolio_customers, 0)
            AS DECIMAL(10,4)
        ) AS portfolio_default_rate_pct,

        CAST(
            (1.0 * o.default_customers
                / NULLIF(o.total_customers, 0))
            /
            NULLIF(
                1.0 * p.portfolio_defaults
                / NULLIF(p.portfolio_customers, 0),
                0
            )
            AS DECIMAL(18,6)
        ) AS risk_lift,

        o.total_credit,
        o.avg_credit,
        o.avg_income,
        o.avg_annuity,
        o.avg_years_employed,
        o.avg_credit_income_ratio,
        o.avg_annuity_income_ratio

    FROM occupation_summary AS o

    CROSS JOIN portfolio_summary AS p
)

SELECT
    *,

    DENSE_RANK() OVER(
        ORDER BY risk_lift DESC
    ) AS risk_rank

FROM occupation_risk

ORDER BY risk_rank;

-- Q7. Credit Risk by Housing and Car Ownership

WITH portfolio_summary AS (
    SELECT
        COUNT(*) AS portfolio_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS portfolio_defaults

    FROM dbo.application_train
),

housing_segment AS (
    SELECT
        COALESCE(housing_type, 'Unknown')
            AS housing_type,

        CASE
            WHEN flag_own_car = 'Y' THEN 'Own Car'
            WHEN flag_own_car = 'N' THEN 'No Car'
            ELSE 'Unknown'
        END AS car_ownership,

        target,
        amt_credit,
        amt_income,
        amt_annuity,

        CASE
            WHEN flag_own_car = 'Y'
            THEN own_car_age
            ELSE NULL
        END AS own_car_age,

        credit_income_ratio,
        annuity_income_ratio

    FROM dbo.application_train
),

housing_summary AS (
    SELECT
        housing_type,
        car_ownership,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(1.0 * own_car_age) AS avg_car_age,

        COUNT(own_car_age) AS valid_car_age_count,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM housing_segment

    GROUP BY
        housing_type,
        car_ownership

    HAVING COUNT(*) >= 100
),

housing_risk AS (
    SELECT
        h.housing_type,
        h.car_ownership,
        h.total_customers,
        h.default_customers,
        h.non_default_customers,

        CAST(
            100.0 * h.default_customers
            / NULLIF(h.total_customers, 0)
            AS DECIMAL(10,4)
        ) AS default_rate_pct,

        CAST(
            100.0 * h.total_customers
            / NULLIF(p.portfolio_customers, 0)
            AS DECIMAL(10,4)
        ) AS customer_pct,

        CAST(
            100.0 * h.default_customers
            / NULLIF(p.portfolio_defaults, 0)
            AS DECIMAL(10,4)
        ) AS default_contribution_pct,

        CAST(
            100.0 * p.portfolio_defaults
            / NULLIF(p.portfolio_customers, 0)
            AS DECIMAL(10,4)
        ) AS portfolio_default_rate_pct,

        CAST(
            (1.0 * h.default_customers
                / NULLIF(h.total_customers, 0))
            /
            NULLIF(
                1.0 * p.portfolio_defaults
                / NULLIF(p.portfolio_customers, 0),
                0
            )
            AS DECIMAL(18,6)
        ) AS risk_lift,

        h.total_credit,
        h.avg_credit,
        h.avg_income,
        h.avg_annuity,
        h.avg_car_age,
        h.valid_car_age_count,
        h.avg_credit_income_ratio,
        h.avg_annuity_income_ratio

    FROM housing_summary AS h

    CROSS JOIN portfolio_summary AS p
)

SELECT
    *,

    DENSE_RANK() OVER(
        PARTITION BY housing_type
        ORDER BY risk_lift DESC
    ) AS housing_risk_rank,

    DENSE_RANK() OVER(
        ORDER BY risk_lift DESC
    ) AS overall_risk_rank

FROM housing_risk

ORDER BY
    housing_type,
    housing_risk_rank;

-- Q8. Multivariate Demographic Analysis

WITH portfolio_summary AS (
    SELECT
        COUNT(*) AS portfolio_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS portfolio_defaults

    FROM dbo.application_train
),

customer_segment AS (
    SELECT
        CASE
            WHEN age_years IS NULL THEN 'Unknown'
            WHEN age_years < 25 THEN 'Under 25'
            WHEN age_years < 35 THEN '25-34'
            WHEN age_years < 45 THEN '35-44'
            WHEN age_years < 55 THEN '45-54'
            WHEN age_years < 65 THEN '55-64'
            ELSE '65+'
        END AS age_group,

        COALESCE(income_type, 'Unknown')
            AS income_type,

        COALESCE(education_type, 'Unknown')
            AS education_type,

        target,
        amt_credit,
        amt_income,
        amt_annuity,
        years_employed,
        credit_income_ratio,
        annuity_income_ratio

    FROM dbo.application_train
),

segment_summary AS (
    SELECT
        age_group,
        income_type,
        education_type,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        AVG(amt_annuity) AS avg_annuity,

        AVG(years_employed) AS avg_years_employed,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM customer_segment

    GROUP BY
        age_group,
        income_type,
        education_type

    HAVING COUNT(*) >= 100
),

segment_risk AS (
    SELECT
        s.age_group,
        s.income_type,
        s.education_type,
        s.total_customers,
        s.default_customers,
        s.non_default_customers,

        CAST(
            100.0 * s.default_customers
            / NULLIF(s.total_customers, 0)
            AS DECIMAL(10,4)
        ) AS default_rate_pct,

        CAST(
            100.0 * s.total_customers
            / NULLIF(p.portfolio_customers, 0)
            AS DECIMAL(10,4)
        ) AS customer_pct,

        CAST(
            100.0 * s.default_customers
            / NULLIF(p.portfolio_defaults, 0)
            AS DECIMAL(10,4)
        ) AS default_contribution_pct,

        CAST(
            100.0 * p.portfolio_defaults
            / NULLIF(p.portfolio_customers, 0)
            AS DECIMAL(10,4)
        ) AS portfolio_default_rate_pct,

        CAST(
            (1.0 * s.default_customers
                / NULLIF(s.total_customers, 0))
            /
            NULLIF(
                1.0 * p.portfolio_defaults
                / NULLIF(p.portfolio_customers, 0),
                0
            )
            AS DECIMAL(18,6)
        ) AS risk_lift,

        s.total_credit,
        s.avg_credit,
        s.avg_income,
        s.avg_annuity,
        s.avg_years_employed,
        s.avg_credit_income_ratio,
        s.avg_annuity_income_ratio

    FROM segment_summary AS s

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

FROM segment_risk

ORDER BY
    risk_rank,
    contribution_rank;