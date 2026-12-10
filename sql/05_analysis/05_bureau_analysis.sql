
-- BUREAU ANALYSIS

-- Q1. Bureau History Coverage

WITH customer_bureau AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,

        CASE
            WHEN b.sk_id_curr IS NULL
                THEN 'No Bureau History'
            ELSE 'Has Bureau History'
        END AS history_status,

        COALESCE(b.n_bureau, 0) AS n_bureau,

        COALESCE(b.n_active, 0) AS n_active,

        COALESCE(b.n_closed, 0) AS n_closed,

        CASE
            WHEN b.sk_id_curr IS NULL THEN 0
            ELSE b.n_overdue
        END AS n_overdue,

        COALESCE(b.n_debt_known, 0)
            AS n_debt_known,

        COALESCE(b.n_overdue_known, 0)
            AS n_overdue_known,

        b.total_credit AS bureau_credit_amount,

        b.total_debt AS bureau_debt_amount,

        b.total_overdue AS bureau_overdue_amount,

        b.matched_total_credit,
        b.matched_total_debt,

        b.debt_credit_ratio

    FROM dbo.application_train AS a

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

bureau_summary AS (
    SELECT
        history_status,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(n_bureau)
            AS total_bureau_credits,

        AVG(1.0 * n_bureau)
            AS avg_bureau_credits,

        SUM(n_active)
            AS total_active_credits,

        SUM(n_closed)
            AS total_closed_credits,

        SUM(n_overdue)
            AS total_overdue_credits,

        SUM(bureau_credit_amount)
            AS total_bureau_credit_amount,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        SUM(bureau_overdue_amount)
            AS total_bureau_overdue,

        AVG(debt_credit_ratio)
            AS avg_debt_credit_ratio,

        SUM(matched_total_credit)
            AS matched_total_credit,

        SUM(matched_total_debt)
            AS matched_total_debt,

        SUM(n_debt_known)
            AS debt_known_credits,

        SUM(n_overdue_known)
            AS overdue_known_credits,

        SUM(amt_credit)
            AS total_current_credit,

        AVG(amt_credit)
            AS avg_current_credit,

        AVG(amt_income)
            AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM customer_bureau

    GROUP BY history_status
)

SELECT
    history_status,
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

    total_bureau_credits,
    avg_bureau_credits,
    total_active_credits,
    total_closed_credits,
    total_overdue_credits,
    total_bureau_credit_amount,
    total_bureau_debt,
    total_bureau_overdue,
    avg_debt_credit_ratio,

    CAST(
        1.0 * matched_total_debt
        / NULLIF(matched_total_credit, 0)
        AS DECIMAL(18,6)
    ) AS weighted_debt_credit_ratio,

    debt_known_credits,

    CAST(
        100.0 * debt_known_credits
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS debt_coverage_pct,

    overdue_known_credits,

    CAST(
        100.0 * overdue_known_credits
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS overdue_coverage_pct,

    total_current_credit,
    avg_current_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio

FROM bureau_summary

ORDER BY risk_lift DESC;

-- Q2. Bureau Credit Frequency Analysis

WITH customer_bureau AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,

        COALESCE(b.n_bureau, 0) AS n_bureau,

        COALESCE(b.n_active, 0) AS n_active,

        COALESCE(b.n_closed, 0) AS n_closed,

        CASE
            WHEN b.sk_id_curr IS NULL THEN 0
            ELSE b.n_overdue
        END AS n_overdue,

        COALESCE(b.n_debt_known, 0)
            AS n_debt_known,

        COALESCE(b.n_overdue_known, 0)
            AS n_overdue_known,

        b.active_credit_rate,
        b.closed_credit_rate,

        b.total_credit AS bureau_credit_amount,

        b.total_debt AS bureau_debt_amount,

        b.debt_credit_ratio,

        b.matched_total_credit,
        b.matched_total_debt

    FROM dbo.application_train AS a

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

frequency_segment AS (
    SELECT
        *,

        CASE
            WHEN n_bureau = 0 THEN 0
            WHEN n_bureau = 1 THEN 1
            WHEN n_bureau <= 3 THEN 2
            WHEN n_bureau <= 5 THEN 3
            WHEN n_bureau <= 10 THEN 4
            WHEN n_bureau <= 20 THEN 5
            ELSE 6
        END AS frequency_segment_id

    FROM customer_bureau
),

frequency_summary AS (
    SELECT
        frequency_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(n_bureau) AS total_bureau_credits,

        AVG(1.0 * n_bureau) AS avg_bureau_credits,

        MAX(n_bureau) AS max_bureau_credits,

        SUM(n_active) AS total_active_credits,

        SUM(n_closed) AS total_closed_credits,

        SUM(n_overdue) AS total_overdue_credits,

        AVG(active_credit_rate)
            AS avg_active_credit_rate,

        AVG(closed_credit_rate)
            AS avg_closed_credit_rate,

        SUM(n_debt_known)
            AS total_debt_known,

        SUM(n_overdue_known)
            AS total_overdue_known,

        SUM(bureau_credit_amount)
            AS total_bureau_credit_amount,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        AVG(bureau_debt_amount)
            AS avg_bureau_debt,

        AVG(debt_credit_ratio)
            AS avg_debt_credit_ratio,

        SUM(matched_total_credit)
            AS matched_total_credit,

        SUM(matched_total_debt)
            AS matched_total_debt,

        SUM(amt_credit)
            AS total_current_credit,

        AVG(amt_credit)
            AS avg_current_credit,

        AVG(amt_income)
            AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM frequency_segment

    GROUP BY frequency_segment_id
)

SELECT
    frequency_segment_id,

    CASE frequency_segment_id
        WHEN 0 THEN 'No Bureau History'
        WHEN 1 THEN '1 Credit'
        WHEN 2 THEN '2-3 Credits'
        WHEN 3 THEN '4-5 Credits'
        WHEN 4 THEN '6-10 Credits'
        WHEN 5 THEN '11-20 Credits'
        WHEN 6 THEN '21+ Credits'
    END AS frequency_segment,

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

    total_bureau_credits,
    avg_bureau_credits,
    max_bureau_credits,

    total_active_credits,
    total_closed_credits,
    total_overdue_credits,

    avg_active_credit_rate,
    avg_closed_credit_rate,

    CAST(
        1.0 * total_active_credits
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(18,6)
    ) AS weighted_active_credit_rate,

    CAST(
        1.0 * total_closed_credits
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(18,6)
    ) AS weighted_closed_credit_rate,

    CAST(
        1.0 * total_overdue_credits
        / NULLIF(total_overdue_known, 0)
        AS DECIMAL(18,6)
    ) AS weighted_overdue_credit_rate,

    total_bureau_credit_amount,
    total_bureau_debt,
    avg_bureau_debt,
    avg_debt_credit_ratio,

    CAST(
        1.0 * matched_total_debt
        / NULLIF(matched_total_credit, 0)
        AS DECIMAL(18,6)
    ) AS weighted_debt_credit_ratio,

    CAST(
        100.0 * total_debt_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS debt_coverage_pct,

    CAST(
        100.0 * total_overdue_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS overdue_coverage_pct,

    total_current_credit,
    avg_current_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio

FROM frequency_summary

ORDER BY frequency_segment_id;

-- Q3. Active and Closed Credit Analysis

WITH customer_bureau AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,

        COALESCE(b.n_bureau, 0) AS n_bureau,

        COALESCE(b.n_active, 0) AS n_active,

        COALESCE(b.n_closed, 0) AS n_closed,

        COALESCE(b.n_sold, 0) AS n_sold,

        COALESCE(b.n_bad_debt, 0) AS n_bad_debt,

        CASE
            WHEN b.sk_id_curr IS NULL THEN 0
            ELSE b.n_overdue
        END AS n_overdue,

        COALESCE(b.n_overdue_known, 0)
            AS n_overdue_known,

        COALESCE(b.n_debt_known, 0)
            AS n_debt_known,

        b.active_credit_rate,
        b.closed_credit_rate,

        b.total_credit AS bureau_credit_amount,

        b.total_debt AS bureau_debt_amount,

        b.debt_credit_ratio,

        b.matched_total_credit,
        b.matched_total_debt

    FROM dbo.application_train AS a

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

rate_data AS (
    SELECT
        b.*,
        r.rate_type,
        r.rate_value

    FROM customer_bureau AS b

    CROSS APPLY (
        VALUES
            ('Active Credit Rate', b.active_credit_rate),
            ('Closed Credit Rate', b.closed_credit_rate)
    ) AS r(rate_type, rate_value)
),

rate_segment AS (
    SELECT
        *,

        CASE
            WHEN n_bureau = 0 THEN 0

            WHEN rate_value IS NULL
                OR rate_value < 0
                OR rate_value > 1 THEN 7

            WHEN rate_value = 0 THEN 1
            WHEN rate_value < 0.25 THEN 2
            WHEN rate_value < 0.50 THEN 3
            WHEN rate_value < 0.75 THEN 4
            WHEN rate_value < 1 THEN 5
            ELSE 6
        END AS rate_segment_id

    FROM rate_data
),

rate_summary AS (
    SELECT
        rate_type,
        rate_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        MIN(rate_value) AS min_rate,

        MAX(rate_value) AS max_rate,

        AVG(rate_value) AS avg_rate,

        SUM(n_bureau) AS total_bureau_credits,

        AVG(1.0 * n_bureau) AS avg_bureau_credits,

        SUM(n_active) AS total_active_credits,

        SUM(n_closed) AS total_closed_credits,

        SUM(n_sold) AS total_sold_credits,

        SUM(n_bad_debt) AS total_bad_debt_credits,

        SUM(n_overdue) AS total_overdue_credits,

        SUM(n_overdue_known) AS total_overdue_known,

        SUM(n_debt_known) AS total_debt_known,

        SUM(bureau_credit_amount)
            AS total_bureau_credit_amount,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        AVG(bureau_debt_amount)
            AS avg_bureau_debt,

        AVG(debt_credit_ratio)
            AS avg_debt_credit_ratio,

        SUM(matched_total_credit)
            AS matched_total_credit,

        SUM(matched_total_debt)
            AS matched_total_debt,

        SUM(amt_credit)
            AS total_current_credit,

        AVG(amt_credit)
            AS avg_current_credit,

        AVG(amt_income)
            AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM rate_segment

    GROUP BY
        rate_type,
        rate_segment_id
)

SELECT
    rate_type,
    rate_segment_id,

    CASE rate_segment_id
        WHEN 0 THEN 'No Bureau History'
        WHEN 1 THEN '0%'
        WHEN 2 THEN '0-25%'
        WHEN 3 THEN '25-50%'
        WHEN 4 THEN '50-75%'
        WHEN 5 THEN '75-100%'
        WHEN 6 THEN '100%'
        WHEN 7 THEN 'Unknown / Invalid'
    END AS rate_segment,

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
                PARTITION BY rate_type
            ), 0
        )
        AS DECIMAL(10,4)
    ) AS customer_pct,

    CAST(
        100.0 * default_customers
        / NULLIF(
            SUM(default_customers) OVER(
                PARTITION BY rate_type
            ), 0
        )
        AS DECIMAL(10,4)
    ) AS default_contribution_pct,

    CAST(
        100.0 * SUM(default_customers) OVER(
            PARTITION BY rate_type
        )
        / NULLIF(
            SUM(total_customers) OVER(
                PARTITION BY rate_type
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
                PARTITION BY rate_type
            )
            / NULLIF(
                SUM(total_customers) OVER(
                    PARTITION BY rate_type
                ), 0
            ),
            0
        )
        AS DECIMAL(18,6)
    ) AS risk_lift,

    min_rate,
    max_rate,
    avg_rate,

    total_bureau_credits,
    avg_bureau_credits,

    total_active_credits,
    total_closed_credits,
    total_sold_credits,
    total_bad_debt_credits,
    total_overdue_credits,

    CAST(
        1.0 * total_active_credits
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(18,6)
    ) AS weighted_active_credit_rate,

    CAST(
        1.0 * total_closed_credits
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(18,6)
    ) AS weighted_closed_credit_rate,

    CAST(
        1.0 * total_overdue_credits
        / NULLIF(total_overdue_known, 0)
        AS DECIMAL(18,6)
    ) AS weighted_overdue_credit_rate,

    total_bureau_credit_amount,
    total_bureau_debt,
    avg_bureau_debt,
    avg_debt_credit_ratio,

    CAST(
        1.0 * matched_total_debt
        / NULLIF(matched_total_credit, 0)
        AS DECIMAL(18,6)
    ) AS weighted_debt_credit_ratio,

    CAST(
        100.0 * total_debt_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS debt_coverage_pct,

    CAST(
        100.0 * total_overdue_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS overdue_coverage_pct,

    total_current_credit,
    avg_current_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio

FROM rate_summary

ORDER BY
    rate_type,
    rate_segment_id;

-- Q4. Overdue Credit Analysis

WITH customer_bureau AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        COALESCE(b.n_bureau, 0) AS n_bureau,

        COALESCE(b.n_active, 0) AS n_active,

        COALESCE(b.n_closed, 0) AS n_closed,

        COALESCE(b.n_bad_debt, 0) AS n_bad_debt,

        CASE
            WHEN b.sk_id_curr IS NULL THEN 0
            ELSE b.n_overdue
        END AS n_overdue,

        COALESCE(b.n_overdue_known, 0)
            AS n_overdue_known,

        COALESCE(b.n_debt_known, 0)
            AS n_debt_known,

        b.overdue_credit_rate,
        b.max_overdue_days,
        b.avg_overdue_days,

        b.total_overdue AS overdue_amount,

        b.total_debt AS bureau_debt_amount,

        b.debt_credit_ratio,
        b.matched_total_credit,
        b.matched_total_debt

    FROM dbo.application_train AS a

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

overdue_segment AS (
    SELECT
        *,

        CASE
            WHEN n_bureau = 0 THEN 0

            WHEN n_overdue IS NULL
                OR n_overdue < 0
                OR n_overdue > n_overdue_known
                THEN 5

            WHEN n_overdue = 0
                AND n_overdue_known < n_bureau
                THEN 5

            WHEN n_overdue = 0 THEN 1

            WHEN n_overdue = 1 THEN 2

            WHEN n_overdue = 2 THEN 3

            ELSE 4
        END AS overdue_segment_id

    FROM customer_bureau
),

overdue_summary AS (
    SELECT
        overdue_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(n_bureau) AS total_bureau_credits,

        AVG(1.0 * n_bureau) AS avg_bureau_credits,

        SUM(n_active) AS total_active_credits,

        SUM(n_closed) AS total_closed_credits,

        SUM(n_overdue) AS total_overdue_credits,

        AVG(1.0 * n_overdue) AS avg_overdue_credits,

        MAX(n_overdue) AS max_overdue_credits,

        AVG(overdue_credit_rate)
            AS avg_overdue_credit_rate,

        SUM(n_overdue_known)
            AS total_overdue_known,

        SUM(n_debt_known)
            AS total_debt_known,

        MAX(max_overdue_days)
            AS max_overdue_days,

        AVG(1.0 * max_overdue_days)
            AS avg_max_overdue_days,

        AVG(1.0 * avg_overdue_days)
            AS avg_overdue_days,

        SUM(overdue_amount)
            AS total_overdue_amount,

        AVG(overdue_amount)
            AS avg_overdue_amount,

        SUM(n_bad_debt)
            AS total_bad_debt_credits,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        AVG(bureau_debt_amount)
            AS avg_bureau_debt,

        AVG(debt_credit_ratio)
            AS avg_debt_credit_ratio,

        SUM(matched_total_credit)
            AS matched_total_credit,

        SUM(matched_total_debt)
            AS matched_total_debt,

        SUM(amt_credit)
            AS total_current_credit,

        AVG(amt_credit)
            AS avg_current_credit,

        AVG(amt_income)
            AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        AVG(ext_source_2)
            AS avg_external_score

    FROM overdue_segment

    GROUP BY overdue_segment_id
)

SELECT
    overdue_segment_id,

    CASE overdue_segment_id
        WHEN 0 THEN 'No Bureau History'
        WHEN 1 THEN 'No Overdue'
        WHEN 2 THEN '1 Overdue Credit'
        WHEN 3 THEN '2 Overdue Credits'
        WHEN 4 THEN '3+ Overdue Credits'
        WHEN 5 THEN 'Unknown / Incomplete'
    END AS overdue_segment,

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

    total_bureau_credits,
    avg_bureau_credits,
    total_active_credits,
    total_closed_credits,

    total_overdue_credits,
    avg_overdue_credits,
    max_overdue_credits,
    avg_overdue_credit_rate,

    CAST(
        1.0 * total_overdue_credits
        / NULLIF(total_overdue_known, 0)
        AS DECIMAL(18,6)
    ) AS weighted_overdue_credit_rate,

    max_overdue_days,
    avg_max_overdue_days,
    avg_overdue_days,

    total_overdue_amount,
    avg_overdue_amount,
    total_bad_debt_credits,

    total_bureau_debt,
    avg_bureau_debt,
    avg_debt_credit_ratio,

    CAST(
        1.0 * matched_total_debt
        / NULLIF(matched_total_credit, 0)
        AS DECIMAL(18,6)
    ) AS weighted_debt_credit_ratio,

    CAST(
        100.0 * total_debt_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS debt_coverage_pct,

    CAST(
        100.0 * total_overdue_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS overdue_coverage_pct,

    total_current_credit,
    avg_current_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio,
    avg_external_score

FROM overdue_summary

ORDER BY overdue_segment_id;

-- Q5. Debt Amount Analysis

WITH customer_bureau AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        COALESCE(b.n_bureau, 0) AS n_bureau,

        COALESCE(b.n_active, 0) AS n_active,

        CASE
            WHEN b.sk_id_curr IS NULL THEN 0
            ELSE b.n_overdue
        END AS n_overdue,

        COALESCE(b.n_debt_known, 0)
            AS n_debt_known,

        COALESCE(b.n_overdue_known, 0)
            AS n_overdue_known,

        b.total_credit AS bureau_credit_amount,

        b.total_debt AS bureau_debt_amount,

        b.total_overdue AS overdue_amount,

        b.debt_credit_ratio,
        b.matched_total_credit,
        b.matched_total_debt,

        CASE
            WHEN b.total_debt >= 0
                AND a.amt_income > 0
            THEN CAST(
                1.0 * b.total_debt
                / NULLIF(a.amt_income, 0)
                AS DECIMAL(24,6)
            )
            ELSE NULL
        END AS debt_income_ratio

    FROM dbo.application_train AS a

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

debt_percentile AS (
    SELECT
        PERCENTILE_CONT(0.25)
            WITHIN GROUP (
                ORDER BY bureau_debt_amount
            ) OVER() AS p25,

        PERCENTILE_CONT(0.50)
            WITHIN GROUP (
                ORDER BY bureau_debt_amount
            ) OVER() AS p50,

        PERCENTILE_CONT(0.75)
            WITHIN GROUP (
                ORDER BY bureau_debt_amount
            ) OVER() AS p75,

        PERCENTILE_CONT(0.95)
            WITHIN GROUP (
                ORDER BY bureau_debt_amount
            ) OVER() AS p95

    FROM customer_bureau

    WHERE bureau_debt_amount > 0
),

debt_threshold AS (
    SELECT
        MAX(p25) AS p25,
        MAX(p50) AS p50,
        MAX(p75) AS p75,
        MAX(p95) AS p95

    FROM debt_percentile
),

debt_segment AS (
    SELECT
        b.*,

        CASE
            WHEN b.n_bureau = 0 THEN 0

            WHEN b.bureau_debt_amount IS NULL
                OR b.bureau_debt_amount < 0 THEN 7

            WHEN b.bureau_debt_amount = 0 THEN 1

            WHEN b.bureau_debt_amount <= t.p25 THEN 2

            WHEN b.bureau_debt_amount <= t.p50 THEN 3

            WHEN b.bureau_debt_amount <= t.p75 THEN 4

            WHEN b.bureau_debt_amount <= t.p95 THEN 5

            ELSE 6
        END AS debt_segment_id

    FROM customer_bureau AS b

    CROSS JOIN debt_threshold AS t
),

debt_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY bureau_debt_amount
            )
            OVER(
                PARTITION BY debt_segment_id
            ) AS median_debt

    FROM debt_segment
),

debt_summary AS (
    SELECT
        debt_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        MIN(bureau_debt_amount) AS min_debt,

        MAX(bureau_debt_amount) AS max_debt,

        AVG(bureau_debt_amount) AS avg_debt,

        MAX(median_debt) AS median_debt,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        SUM(bureau_credit_amount)
            AS total_bureau_credit_amount,

        AVG(debt_credit_ratio)
            AS avg_debt_credit_ratio,

        SUM(matched_total_credit)
            AS matched_total_credit,

        SUM(matched_total_debt)
            AS matched_total_debt,

        AVG(debt_income_ratio)
            AS avg_debt_income_ratio,

        SUM(n_bureau)
            AS total_bureau_credits,

        AVG(1.0 * n_bureau)
            AS avg_bureau_credits,

        AVG(1.0 * n_active)
            AS avg_active_credits,

        SUM(n_overdue)
            AS total_overdue_credits,

        SUM(n_debt_known)
            AS total_debt_known,

        SUM(n_overdue_known)
            AS total_overdue_known,

        SUM(overdue_amount)
            AS total_overdue_amount,

        SUM(amt_credit)
            AS total_current_credit,

        AVG(amt_credit)
            AS avg_current_credit,

        AVG(amt_income)
            AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        AVG(ext_source_2)
            AS avg_external_score

    FROM debt_median

    GROUP BY debt_segment_id
)

SELECT
    debt_segment_id,

    CASE debt_segment_id
        WHEN 0 THEN 'No Bureau History'
        WHEN 1 THEN 'Zero Debt'
        WHEN 2 THEN 'Very Low Debt'
        WHEN 3 THEN 'Low Debt'
        WHEN 4 THEN 'Medium Debt'
        WHEN 5 THEN 'High Debt'
        WHEN 6 THEN 'Very High Debt'
        WHEN 7 THEN 'Unknown / Invalid'
    END AS debt_segment,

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

    min_debt,
    max_debt,
    avg_debt,
    median_debt,
    total_bureau_debt,

    CAST(
        100.0 * total_bureau_debt
        / NULLIF(SUM(total_bureau_debt) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS debt_pct,

    total_bureau_credit_amount,
    avg_debt_credit_ratio,

    CAST(
        1.0 * matched_total_debt
        / NULLIF(matched_total_credit, 0)
        AS DECIMAL(18,6)
    ) AS weighted_debt_credit_ratio,

    avg_debt_income_ratio,
    total_bureau_credits,
    avg_bureau_credits,
    avg_active_credits,
    total_overdue_credits,

    CAST(
        1.0 * total_overdue_credits
        / NULLIF(total_overdue_known, 0)
        AS DECIMAL(18,6)
    ) AS weighted_overdue_credit_rate,

    total_overdue_amount,

    CAST(
        100.0 * total_debt_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS debt_coverage_pct,

    CAST(
        100.0 * total_overdue_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS overdue_coverage_pct,

    total_current_credit,
    avg_current_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio,
    avg_external_score

FROM debt_summary

ORDER BY debt_segment_id;

-- Q6. Debt-to-Credit Ratio Analysis

WITH customer_bureau AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        COALESCE(b.n_bureau, 0) AS n_bureau,

        CASE
            WHEN b.sk_id_curr IS NULL THEN 0
            ELSE b.n_overdue
        END AS n_overdue,

        COALESCE(b.n_overdue_known, 0)
            AS n_overdue_known,

        COALESCE(b.n_debt_known, 0)
            AS n_debt_known,

        COALESCE(b.n_matched_credit_debt, 0)
            AS n_matched_credit_debt,

        b.active_credit_rate,
        b.closed_credit_rate,
        b.debt_credit_ratio,

        b.total_credit AS bureau_credit_amount,

        b.total_debt AS bureau_debt_amount,

        b.total_overdue AS overdue_amount,

        b.matched_total_credit,
        b.matched_total_debt

    FROM dbo.application_train AS a

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

ratio_segment AS (
    SELECT
        *,

        CASE
            WHEN n_bureau = 0 THEN 0

            WHEN debt_credit_ratio IS NULL
                OR debt_credit_ratio < 0 THEN 8

            WHEN debt_credit_ratio = 0 THEN 1

            WHEN debt_credit_ratio < 0.25 THEN 2

            WHEN debt_credit_ratio < 0.50 THEN 3

            WHEN debt_credit_ratio < 0.75 THEN 4

            WHEN debt_credit_ratio < 1 THEN 5

            WHEN debt_credit_ratio = 1 THEN 6

            ELSE 7
        END AS ratio_segment_id

    FROM customer_bureau
),

ratio_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY debt_credit_ratio
            )
            OVER(
                PARTITION BY ratio_segment_id
            ) AS median_ratio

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

        MIN(debt_credit_ratio) AS min_ratio,

        MAX(debt_credit_ratio) AS max_ratio,

        AVG(debt_credit_ratio) AS avg_ratio,

        MAX(median_ratio) AS median_ratio,

        SUM(bureau_credit_amount)
            AS total_bureau_credit_amount,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        AVG(bureau_debt_amount)
            AS avg_bureau_debt,

        SUM(matched_total_credit)
            AS matched_total_credit,

        SUM(matched_total_debt)
            AS matched_total_debt,

        SUM(n_matched_credit_debt)
            AS matched_credit_count,

        SUM(n_bureau)
            AS total_bureau_credits,

        AVG(1.0 * n_bureau)
            AS avg_bureau_credits,

        AVG(active_credit_rate)
            AS avg_active_credit_rate,

        AVG(closed_credit_rate)
            AS avg_closed_credit_rate,

        SUM(n_overdue)
            AS total_overdue_credits,

        SUM(n_overdue_known)
            AS total_overdue_known,

        SUM(n_debt_known)
            AS total_debt_known,

        SUM(overdue_amount)
            AS total_overdue_amount,

        SUM(amt_credit)
            AS total_current_credit,

        AVG(amt_credit)
            AS avg_current_credit,

        AVG(amt_income)
            AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        AVG(ext_source_2)
            AS avg_external_score

    FROM ratio_median

    GROUP BY ratio_segment_id
)

SELECT
    ratio_segment_id,

    CASE ratio_segment_id
        WHEN 0 THEN 'No Bureau History'
        WHEN 1 THEN 'Zero Ratio'
        WHEN 2 THEN '0-25%'
        WHEN 3 THEN '25-50%'
        WHEN 4 THEN '50-75%'
        WHEN 5 THEN '75-100%'
        WHEN 6 THEN 'Exactly 100%'
        WHEN 7 THEN 'Above 100%'
        WHEN 8 THEN 'Unknown / Invalid'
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

    min_ratio,
    max_ratio,
    avg_ratio,
    median_ratio,

    CAST(
        1.0 * matched_total_debt
        / NULLIF(matched_total_credit, 0)
        AS DECIMAL(18,6)
    ) AS weighted_debt_credit_ratio,

    total_bureau_credit_amount,
    total_bureau_debt,
    avg_bureau_debt,

    CAST(
        100.0 * total_bureau_debt
        / NULLIF(SUM(total_bureau_debt) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS debt_pct,

    matched_total_credit,
    matched_total_debt,
    matched_credit_count,

    CAST(
        100.0 * matched_credit_count
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS matched_credit_coverage_pct,

    total_bureau_credits,
    avg_bureau_credits,
    avg_active_credit_rate,
    avg_closed_credit_rate,

    total_overdue_credits,

    CAST(
        1.0 * total_overdue_credits
        / NULLIF(total_overdue_known, 0)
        AS DECIMAL(18,6)
    ) AS weighted_overdue_credit_rate,

    total_overdue_amount,

    CAST(
        100.0 * total_debt_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS debt_coverage_pct,

    CAST(
        100.0 * total_overdue_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS overdue_coverage_pct,

    total_current_credit,
    avg_current_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio,
    avg_external_score

FROM ratio_summary

ORDER BY ratio_segment_id;

-- Q7. Bureau Credit Recency Analysis

WITH customer_bureau AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        COALESCE(b.n_bureau, 0) AS n_bureau,
        COALESCE(b.n_active, 0) AS n_active,
        COALESCE(b.n_closed, 0) AS n_closed,

        CASE
            WHEN b.sk_id_curr IS NULL THEN 0
            ELSE b.n_overdue
        END AS n_overdue,

        COALESCE(b.n_overdue_known, 0)
            AS n_overdue_known,

        COALESCE(b.n_debt_known, 0)
            AS n_debt_known,

        b.days_since_first_credit,
        b.days_since_last_credit,

        CASE
            WHEN b.days_since_first_credit
                >= b.days_since_last_credit
                AND b.days_since_last_credit >= 0

            THEN b.days_since_first_credit
                - b.days_since_last_credit

            ELSE NULL
        END AS credit_history_span,

        b.active_credit_rate,
        b.closed_credit_rate,

        b.total_debt AS bureau_debt_amount,
        b.total_overdue AS overdue_amount,

        b.debt_credit_ratio,
        b.matched_total_credit,
        b.matched_total_debt

    FROM dbo.application_train AS a

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

recency_segment AS (
    SELECT
        *,

        CASE
            WHEN n_bureau = 0 THEN 0

            WHEN days_since_last_credit IS NULL
                OR days_since_last_credit < 0
                THEN 8

            WHEN days_since_last_credit <= 30
                THEN 1

            WHEN days_since_last_credit <= 90
                THEN 2

            WHEN days_since_last_credit <= 180
                THEN 3

            WHEN days_since_last_credit <= 365
                THEN 4

            WHEN days_since_last_credit <= 730
                THEN 5

            WHEN days_since_last_credit <= 1095
                THEN 6

            ELSE 7
        END AS recency_segment_id

    FROM customer_bureau
),

recency_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY days_since_last_credit
            )
            OVER(
                PARTITION BY recency_segment_id
            ) AS median_recency_days

    FROM recency_segment
),

recency_summary AS (
    SELECT
        recency_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        MIN(days_since_last_credit)
            AS min_recency_days,

        MAX(days_since_last_credit)
            AS max_recency_days,

        AVG(1.0 * days_since_last_credit)
            AS avg_recency_days,

        MAX(median_recency_days)
            AS median_recency_days,

        AVG(1.0 * credit_history_span)
            AS avg_history_span_days,

        SUM(n_bureau) AS total_bureau_credits,

        AVG(1.0 * n_bureau) AS avg_bureau_credits,

        SUM(n_active) AS total_active_credits,

        SUM(n_closed) AS total_closed_credits,

        AVG(active_credit_rate)
            AS avg_active_credit_rate,

        AVG(closed_credit_rate)
            AS avg_closed_credit_rate,

        SUM(n_overdue) AS total_overdue_credits,

        SUM(n_overdue_known)
            AS total_overdue_known,

        SUM(n_debt_known)
            AS total_debt_known,

        SUM(overdue_amount)
            AS total_overdue_amount,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        AVG(bureau_debt_amount)
            AS avg_bureau_debt,

        AVG(debt_credit_ratio)
            AS avg_debt_credit_ratio,

        SUM(matched_total_credit)
            AS matched_total_credit,

        SUM(matched_total_debt)
            AS matched_total_debt,

        SUM(amt_credit)
            AS total_current_credit,

        AVG(amt_credit)
            AS avg_current_credit,

        AVG(amt_income)
            AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        AVG(ext_source_2)
            AS avg_external_score

    FROM recency_median

    GROUP BY recency_segment_id
)

SELECT
    recency_segment_id,

    CASE recency_segment_id
        WHEN 0 THEN 'No Bureau History'
        WHEN 1 THEN 'Within 30 Days'
        WHEN 2 THEN '31-90 Days'
        WHEN 3 THEN '91-180 Days'
        WHEN 4 THEN '181-365 Days'
        WHEN 5 THEN '1-2 Years'
        WHEN 6 THEN '2-3 Years'
        WHEN 7 THEN 'Over 3 Years'
        WHEN 8 THEN 'Unknown / Invalid'
    END AS recency_segment,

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

    min_recency_days,
    max_recency_days,
    avg_recency_days,
    median_recency_days,
    avg_history_span_days,

    total_bureau_credits,
    avg_bureau_credits,
    total_active_credits,
    total_closed_credits,

    avg_active_credit_rate,
    avg_closed_credit_rate,

    total_overdue_credits,

    CAST(
        1.0 * total_overdue_credits
        / NULLIF(total_overdue_known, 0)
        AS DECIMAL(18,6)
    ) AS weighted_overdue_credit_rate,

    total_overdue_amount,
    total_bureau_debt,

    CAST(
        100.0 * total_bureau_debt
        / NULLIF(SUM(total_bureau_debt) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS debt_pct,

    avg_bureau_debt,
    avg_debt_credit_ratio,

    CAST(
        1.0 * matched_total_debt
        / NULLIF(matched_total_credit, 0)
        AS DECIMAL(18,6)
    ) AS weighted_debt_credit_ratio,

    CAST(
        100.0 * total_debt_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS debt_coverage_pct,

    CAST(
        100.0 * total_overdue_known
        / NULLIF(total_bureau_credits, 0)
        AS DECIMAL(10,4)
    ) AS overdue_coverage_pct,

    total_current_credit,
    avg_current_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio,
    avg_external_score

FROM recency_summary

ORDER BY recency_segment_id;

-- Q8. Combined Bureau Risk

WITH portfolio_summary AS (
    SELECT
        COUNT(*) AS portfolio_customers,

        SUM(CASE WHEN a.target = 1
            THEN 1 ELSE 0 END)
            AS portfolio_defaults,

        SUM(a.amt_credit) AS portfolio_credit,

        SUM(b.total_debt) AS portfolio_debt

    FROM dbo.application_train AS a

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

customer_bureau AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        COALESCE(b.n_bureau, 0) AS n_bureau,

        CASE
            WHEN b.sk_id_curr IS NULL THEN 0
            ELSE b.n_overdue
        END AS n_overdue,

        COALESCE(b.n_overdue_known, 0)
            AS n_overdue_known,

        COALESCE(b.n_debt_known, 0)
            AS n_debt_known,

        COALESCE(b.n_matched_credit_debt, 0)
            AS n_matched_credit_debt,

        b.active_credit_rate,
        b.closed_credit_rate,
        b.debt_credit_ratio,

        b.max_overdue_days,
        b.days_since_last_credit,

        b.total_debt AS bureau_debt_amount,
        b.total_overdue AS overdue_amount,

        b.matched_total_credit,
        b.matched_total_debt

    FROM dbo.application_train AS a

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

risk_segment AS (
    SELECT
        *,

        CASE
            WHEN n_bureau = 0
                THEN 'No History'

            WHEN n_overdue IS NULL
                OR n_overdue < 0
                OR n_overdue > n_overdue_known
                THEN 'Unknown Overdue'

            WHEN n_overdue > 0
                THEN 'Has Overdue'

            WHEN n_overdue_known < n_bureau
                THEN 'Unknown Overdue'

            ELSE 'No Overdue'
        END AS overdue_segment,

        CASE
            WHEN n_bureau = 0
                THEN 'No History'

            WHEN debt_credit_ratio IS NULL
                OR debt_credit_ratio < 0
                THEN 'Unknown Debt Ratio'

            WHEN debt_credit_ratio < 0.25
                THEN 'Low Debt Ratio'

            WHEN debt_credit_ratio < 0.50
                THEN 'Medium Debt Ratio'

            WHEN debt_credit_ratio <= 1
                THEN 'High Debt Ratio'

            ELSE 'Excess Debt Ratio'
        END AS debt_ratio_segment,

        CASE
            WHEN n_bureau = 0
                THEN 'No History'

            WHEN active_credit_rate IS NULL
                OR active_credit_rate < 0
                OR active_credit_rate > 1
                THEN 'Unknown Active Rate'

            WHEN active_credit_rate < 0.25
                THEN 'Low Active Rate'

            WHEN active_credit_rate < 0.50
                THEN 'Medium Active Rate'

            ELSE 'High Active Rate'
        END AS active_rate_segment

    FROM customer_bureau
),

risk_summary AS (
    SELECT
        overdue_segment,
        debt_ratio_segment,
        active_rate_segment,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END)
            AS non_default_customers,

        SUM(n_bureau) AS total_bureau_credits,

        AVG(1.0 * n_bureau)
            AS avg_bureau_credits,

        AVG(active_credit_rate)
            AS avg_active_credit_rate,

        AVG(closed_credit_rate)
            AS avg_closed_credit_rate,

        SUM(n_overdue)
            AS total_overdue_credits,

        SUM(n_overdue_known)
            AS total_overdue_known,

        SUM(n_debt_known)
            AS total_debt_known,

        SUM(n_matched_credit_debt)
            AS matched_credit_count,

        AVG(1.0 * max_overdue_days)
            AS avg_max_overdue_days,

        SUM(overdue_amount)
            AS total_overdue_amount,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        AVG(bureau_debt_amount)
            AS avg_bureau_debt,

        AVG(debt_credit_ratio)
            AS avg_debt_credit_ratio,

        SUM(matched_total_credit)
            AS matched_total_credit,

        SUM(matched_total_debt)
            AS matched_total_debt,

        AVG(1.0 * days_since_last_credit)
            AS avg_recency_days,

        SUM(amt_credit)
            AS total_current_credit,

        AVG(amt_credit)
            AS avg_current_credit,

        AVG(amt_income)
            AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        AVG(ext_source_2)
            AS avg_external_score

    FROM risk_segment

    GROUP BY
        overdue_segment,
        debt_ratio_segment,
        active_rate_segment

    HAVING COUNT(*) >= 100
),

risk_metrics AS (
    SELECT
        r.overdue_segment,
        r.debt_ratio_segment,
        r.active_rate_segment,

        r.total_customers,
        r.default_customers,
        r.non_default_customers,

        CAST(
            100.0 * r.default_customers
            / NULLIF(r.total_customers, 0)
            AS DECIMAL(10,4)
        ) AS default_rate_pct,

        CAST(
            100.0 * r.total_customers
            / NULLIF(p.portfolio_customers, 0)
            AS DECIMAL(10,4)
        ) AS customer_pct,

        CAST(
            100.0 * r.default_customers
            / NULLIF(p.portfolio_defaults, 0)
            AS DECIMAL(10,4)
        ) AS default_contribution_pct,

        CAST(
            100.0 * p.portfolio_defaults
            / NULLIF(p.portfolio_customers, 0)
            AS DECIMAL(10,4)
        ) AS portfolio_default_rate_pct,

        CAST(
            (1.0 * r.default_customers
                / NULLIF(r.total_customers, 0))
            /
            NULLIF(
                1.0 * p.portfolio_defaults
                / NULLIF(p.portfolio_customers, 0),
                0
            )
            AS DECIMAL(18,6)
        ) AS risk_lift,

        r.total_bureau_credits,
        r.avg_bureau_credits,
        r.avg_active_credit_rate,
        r.avg_closed_credit_rate,

        r.total_overdue_credits,

        CAST(
            1.0 * r.total_overdue_credits
            / NULLIF(r.total_overdue_known, 0)
            AS DECIMAL(18,6)
        ) AS weighted_overdue_credit_rate,

        r.avg_max_overdue_days,
        r.total_overdue_amount,

        r.total_bureau_debt,

        CAST(
            100.0 * r.total_bureau_debt
            / NULLIF(p.portfolio_debt, 0)
            AS DECIMAL(10,4)
        ) AS debt_pct,

        r.avg_bureau_debt,
        r.avg_debt_credit_ratio,

        CAST(
            1.0 * r.matched_total_debt
            / NULLIF(r.matched_total_credit, 0)
            AS DECIMAL(18,6)
        ) AS weighted_debt_credit_ratio,

        r.avg_recency_days,

        CAST(
            100.0 * r.total_debt_known
            / NULLIF(r.total_bureau_credits, 0)
            AS DECIMAL(10,4)
        ) AS debt_coverage_pct,

        CAST(
            100.0 * r.total_overdue_known
            / NULLIF(r.total_bureau_credits, 0)
            AS DECIMAL(10,4)
        ) AS overdue_coverage_pct,

        CAST(
            100.0 * r.matched_credit_count
            / NULLIF(r.total_bureau_credits, 0)
            AS DECIMAL(10,4)
        ) AS matched_credit_coverage_pct,

        r.total_current_credit,

        CAST(
            100.0 * r.total_current_credit
            / NULLIF(p.portfolio_credit, 0)
            AS DECIMAL(10,4)
        ) AS current_credit_pct,

        r.avg_current_credit,
        r.avg_income,
        r.avg_credit_income_ratio,
        r.avg_annuity_income_ratio,
        r.avg_external_score

    FROM risk_summary AS r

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

FROM risk_metrics

ORDER BY
    risk_rank,
    contribution_rank;