-- PREVIOUS APPLICATION ANALYSIS

-- Q1. Previous Application Coverage

WITH customer_history AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,

        CASE
            WHEN p.sk_id_curr IS NULL
                THEN 'No Previous History'
            ELSE 'Has Previous History'
        END AS history_status,

        COALESCE(p.n_prev, 0) AS n_prev,

        p.approval_rate,
        p.rejection_rate

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr
),

history_summary AS (
    SELECT
        history_status,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        SUM(n_prev)
            AS total_previous_applications,

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        AVG(approval_rate)
            AS avg_approval_rate,

        AVG(rejection_rate)
            AS avg_rejection_rate

    FROM customer_history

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

    total_credit,
    avg_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio,
    total_previous_applications,
    avg_previous_applications,
    avg_approval_rate,
    avg_rejection_rate

FROM history_summary

ORDER BY risk_lift DESC;

-- Q2. Previous Application Frequency

WITH customer_history AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,

        COALESCE(p.n_prev, 0) AS n_prev,

        COALESCE(p.n_approved, 0) AS n_approved,

        COALESCE(p.n_refused, 0) AS n_refused,

        p.approval_rate,
        p.rejection_rate

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr
),

frequency_segment AS (
    SELECT
        *,

        CASE
            WHEN n_prev = 0 THEN 0
            WHEN n_prev = 1 THEN 1
            WHEN n_prev <= 3 THEN 2
            WHEN n_prev <= 5 THEN 3
            WHEN n_prev <= 10 THEN 4
            WHEN n_prev <= 20 THEN 5
            ELSE 6
        END AS frequency_segment_id

    FROM customer_history
),

frequency_summary AS (
    SELECT
        frequency_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END) AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END) AS non_default_customers,

        SUM(n_prev)
            AS total_previous_applications,

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        MAX(n_prev)
            AS max_previous_applications,

        SUM(n_approved) AS total_approved,

        SUM(n_refused) AS total_refused,

        AVG(approval_rate)
            AS avg_approval_rate,

        AVG(rejection_rate)
            AS avg_rejection_rate,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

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
        WHEN 0 THEN 'No Previous History'
        WHEN 1 THEN '1 Application'
        WHEN 2 THEN '2-3 Applications'
        WHEN 3 THEN '4-5 Applications'
        WHEN 4 THEN '6-10 Applications'
        WHEN 5 THEN '11-20 Applications'
        WHEN 6 THEN '21+ Applications'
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

    total_previous_applications,
    avg_previous_applications,
    max_previous_applications,
    total_approved,
    total_refused,
    avg_approval_rate,
    avg_rejection_rate,

    CAST(
        1.0 * total_approved
        / NULLIF(total_previous_applications, 0)
        AS DECIMAL(18,6)
    ) AS weighted_approval_rate,

    CAST(
        1.0 * total_refused
        / NULLIF(total_previous_applications, 0)
        AS DECIMAL(18,6)
    ) AS weighted_rejection_rate,

    total_credit,
    avg_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio

FROM frequency_summary

ORDER BY frequency_segment_id;

-- Q3. Approval and Rejection Rate Analysis

WITH customer_history AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,

        COALESCE(p.n_prev, 0) AS n_prev,

        COALESCE(p.n_approved, 0) AS n_approved,

        COALESCE(p.n_refused, 0) AS n_refused,

        p.approval_rate,
        p.rejection_rate

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr
),

rate_data AS (
    SELECT
        h.*,
        r.rate_type,
        r.rate_value

    FROM customer_history AS h

    CROSS APPLY (
        VALUES
            ('Approval Rate', h.approval_rate),
            ('Rejection Rate', h.rejection_rate)
    ) AS r(rate_type, rate_value)
),

rate_segment AS (
    SELECT
        *,

        CASE
            WHEN n_prev = 0 THEN 0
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

        SUM(n_prev)
            AS total_previous_applications,

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        SUM(n_approved) AS total_approved,

        SUM(n_refused) AS total_refused,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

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
        WHEN 0 THEN 'No Previous History'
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

    total_previous_applications,
    avg_previous_applications,
    total_approved,
    total_refused,

    CAST(
        1.0 * total_approved
        / NULLIF(total_previous_applications, 0)
        AS DECIMAL(18,6)
    ) AS weighted_approval_rate,

    CAST(
        1.0 * total_refused
        / NULLIF(total_previous_applications, 0)
        AS DECIMAL(18,6)
    ) AS weighted_rejection_rate,

    total_credit,
    avg_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio

FROM rate_summary

ORDER BY
    rate_type,
    rate_segment_id;

-- Q4. Cancellation and Unused Offer Analysis


WITH customer_history AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,

        COALESCE(p.n_prev, 0) AS n_prev,

        COALESCE(p.n_canceled, 0) AS n_canceled,

        COALESCE(p.n_unused_offer, 0)
            AS n_unused_offer,

        p.cancellation_rate,
        p.unused_offer_rate

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr
),

rate_data AS (
    SELECT
        h.*,
        r.rate_type,
        r.rate_value

    FROM customer_history AS h

    CROSS APPLY (
        VALUES
            ('Cancellation Rate', h.cancellation_rate),
            ('Unused Offer Rate', h.unused_offer_rate)
    ) AS r(rate_type, rate_value)
),

rate_segment AS (
    SELECT
        *,

        CASE
            WHEN n_prev = 0 THEN 0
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

        SUM(n_prev)
            AS total_previous_applications,

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        SUM(n_canceled) AS total_canceled,

        SUM(n_unused_offer) AS total_unused_offer,

        SUM(amt_credit) AS total_credit,

        AVG(amt_credit) AS avg_credit,

        AVG(amt_income) AS avg_income,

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
        WHEN 0 THEN 'No Previous History'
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

    total_previous_applications,
    avg_previous_applications,
    total_canceled,
    total_unused_offer,

    CAST(
        1.0 * total_canceled
        / NULLIF(total_previous_applications, 0)
        AS DECIMAL(18,6)
    ) AS weighted_cancellation_rate,

    CAST(
        1.0 * total_unused_offer
        / NULLIF(total_previous_applications, 0)
        AS DECIMAL(18,6)
    ) AS weighted_unused_offer_rate,

    total_credit,
    avg_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio

FROM rate_summary

ORDER BY
    rate_type,
    rate_segment_id;

-- Q5. Previous Credit Amount Analysis

WITH customer_history AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,

        COALESCE(p.n_prev, 0) AS n_prev,

        COALESCE(p.n_approved, 0) AS n_approved,

        p.total_approved_credit,
        p.avg_approved_credit,
        p.max_credit,
        p.approval_rate,
        p.rejection_rate,

        CASE
            WHEN p.n_approved > 0
                AND p.avg_approved_credit > 0
                AND a.amt_credit > 0
            THEN CAST(
                1.0 * a.amt_credit
                / NULLIF(p.avg_approved_credit, 0)
                AS DECIMAL(24,6)
            )
            ELSE NULL
        END AS current_previous_ratio

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr
),

credit_segment AS (
    SELECT
        *,

        CASE
            WHEN n_prev = 0 THEN 0
            WHEN n_approved = 0 THEN 1
            WHEN current_previous_ratio IS NULL THEN 8
            WHEN current_previous_ratio < 0.5 THEN 2
            WHEN current_previous_ratio < 1 THEN 3
            WHEN current_previous_ratio < 2 THEN 4
            WHEN current_previous_ratio < 5 THEN 5
            WHEN current_previous_ratio < 10 THEN 6
            ELSE 7
        END AS credit_segment_id

    FROM customer_history
),

credit_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY current_previous_ratio
            )
            OVER(
                PARTITION BY credit_segment_id
            ) AS median_current_previous_ratio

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

        MIN(current_previous_ratio)
            AS min_current_previous_ratio,

        MAX(current_previous_ratio)
            AS max_current_previous_ratio,

        AVG(current_previous_ratio)
            AS avg_current_previous_ratio,

        MAX(median_current_previous_ratio)
            AS median_current_previous_ratio,

        SUM(amt_credit)
            AS total_current_credit,

        AVG(amt_credit)
            AS avg_current_credit,

        SUM(total_approved_credit)
            AS total_previous_approved_credit,

        AVG(avg_approved_credit)
            AS avg_previous_approved_credit,

        AVG(max_credit)
            AS avg_previous_max_credit,

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        AVG(approval_rate)
            AS avg_approval_rate,

        AVG(rejection_rate)
            AS avg_rejection_rate,

        AVG(amt_income)
            AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio

    FROM credit_median

    GROUP BY credit_segment_id
)

SELECT
    credit_segment_id,

    CASE credit_segment_id
        WHEN 0 THEN 'No Previous History'
        WHEN 1 THEN 'No Approved History'
        WHEN 2 THEN 'Under 0.5x'
        WHEN 3 THEN '0.5-1x'
        WHEN 4 THEN '1-2x'
        WHEN 5 THEN '2-5x'
        WHEN 6 THEN '5-10x'
        WHEN 7 THEN '10x and above'
        WHEN 8 THEN 'Unknown / Invalid'
    END AS credit_segment,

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

    min_current_previous_ratio,
    max_current_previous_ratio,
    avg_current_previous_ratio,
    median_current_previous_ratio,

    total_current_credit,

    CAST(
        100.0 * total_current_credit
        / NULLIF(SUM(total_current_credit) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS current_credit_pct,

    avg_current_credit,
    total_previous_approved_credit,
    avg_previous_approved_credit,
    avg_previous_max_credit,
    avg_previous_applications,
    avg_approval_rate,
    avg_rejection_rate,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio

FROM credit_summary

ORDER BY credit_segment_id;

-- Q6. Credit Application Ratio Analysis

WITH customer_history AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,

        COALESCE(p.n_prev, 0) AS n_prev,

        COALESCE(p.n_valid_ratio, 0)
            AS n_valid_ratio,

        COALESCE(p.n_zero_application, 0)
            AS n_zero_application,

        p.avg_credit_application_ratio,
        p.avg_credit_application_diff,
        p.valid_ratio_rate,
        p.zero_application_rate,
        p.approval_rate,
        p.rejection_rate,

        p.total_application
            AS previous_application_amount,

        p.total_credit
            AS previous_credit_amount

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr
),

ratio_segment AS (
    SELECT
        *,

        CASE
            WHEN n_prev = 0 THEN 0

            WHEN n_valid_ratio = 0 THEN 1

            WHEN avg_credit_application_ratio IS NULL
                OR avg_credit_application_ratio < 0
                THEN 9

            WHEN avg_credit_application_ratio < 0.5
                THEN 2

            WHEN avg_credit_application_ratio < 0.9
                THEN 3

            WHEN avg_credit_application_ratio < 1
                THEN 4

            WHEN avg_credit_application_ratio = 1
                THEN 5

            WHEN avg_credit_application_ratio < 1.1
                THEN 6

            WHEN avg_credit_application_ratio < 1.5
                THEN 7

            ELSE 8
        END AS ratio_segment_id

    FROM customer_history
),

ratio_median AS (
    SELECT
        *,

        PERCENTILE_CONT(0.5)
            WITHIN GROUP (
                ORDER BY avg_credit_application_ratio
            )
            OVER(
                PARTITION BY ratio_segment_id
            ) AS median_credit_application_ratio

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

        MIN(avg_credit_application_ratio)
            AS min_credit_application_ratio,

        MAX(avg_credit_application_ratio)
            AS max_credit_application_ratio,

        AVG(avg_credit_application_ratio)
            AS avg_credit_application_ratio,

        MAX(median_credit_application_ratio)
            AS median_credit_application_ratio,

        AVG(avg_credit_application_diff)
            AS avg_credit_application_diff,

        SUM(n_prev)
            AS total_previous_applications,

        SUM(n_valid_ratio)
            AS total_valid_ratio_applications,

        SUM(n_zero_application)
            AS total_zero_applications,

        AVG(valid_ratio_rate)
            AS avg_valid_ratio_rate,

        SUM(previous_application_amount)
            AS total_previous_application_amount,

        SUM(previous_credit_amount)
            AS total_previous_credit_amount,

        AVG(approval_rate)
            AS avg_approval_rate,

        AVG(rejection_rate)
            AS avg_rejection_rate,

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

    FROM ratio_median

    GROUP BY ratio_segment_id
)

SELECT
    ratio_segment_id,

    CASE ratio_segment_id
        WHEN 0 THEN 'No Previous History'
        WHEN 1 THEN 'No Valid Ratio'
        WHEN 2 THEN 'Under 0.5x'
        WHEN 3 THEN '0.5-0.9x'
        WHEN 4 THEN '0.9-1x'
        WHEN 5 THEN 'Exactly 1x'
        WHEN 6 THEN '1-1.1x'
        WHEN 7 THEN '1.1-1.5x'
        WHEN 8 THEN '1.5x and above'
        WHEN 9 THEN 'Unknown / Invalid'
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

    min_credit_application_ratio,
    max_credit_application_ratio,
    avg_credit_application_ratio,
    median_credit_application_ratio,
    avg_credit_application_diff,

    total_previous_applications,
    total_valid_ratio_applications,
    total_zero_applications,
    avg_valid_ratio_rate,

    CAST(
        1.0 * total_valid_ratio_applications
        / NULLIF(total_previous_applications, 0)
        AS DECIMAL(18,6)
    ) AS weighted_valid_ratio_rate,

    CAST(
        1.0 * total_zero_applications
        / NULLIF(total_previous_applications, 0)
        AS DECIMAL(18,6)
    ) AS weighted_zero_application_rate,

    total_previous_application_amount,
    total_previous_credit_amount,
    avg_approval_rate,
    avg_rejection_rate,
    total_current_credit,
    avg_current_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio

FROM ratio_summary

ORDER BY ratio_segment_id;


-- Q7. Application Recency Analysis

	WITH customer_history AS (
		SELECT
			a.sk_id_curr,
			a.target,
			a.amt_credit,
			a.amt_income,
			a.credit_income_ratio,
			a.annuity_income_ratio,

			COALESCE(p.n_prev, 0) AS n_prev,

			p.days_since_first_decision,
			p.days_since_last_decision,

			CASE
				WHEN p.days_since_first_decision
					>= p.days_since_last_decision
					AND p.days_since_last_decision >= 0
				THEN p.days_since_first_decision
					- p.days_since_last_decision
				ELSE NULL
			END AS application_history_span,

			p.approval_rate,
			p.rejection_rate,
			p.cancellation_rate,
			p.avg_approved_credit

		FROM dbo.application_train AS a

		LEFT JOIN dbo.prev_agg AS p
			ON a.sk_id_curr = p.sk_id_curr
	),

	recency_segment AS (
		SELECT
			*,

			CASE
				WHEN n_prev = 0 THEN 0

				WHEN days_since_last_decision IS NULL
					OR days_since_last_decision < 0
					THEN 8

				WHEN days_since_last_decision <= 30
					THEN 1

				WHEN days_since_last_decision <= 90
					THEN 2

				WHEN days_since_last_decision <= 180
					THEN 3

				WHEN days_since_last_decision <= 365
					THEN 4

				WHEN days_since_last_decision <= 730
					THEN 5

				WHEN days_since_last_decision <= 1095
					THEN 6

				ELSE 7
			END AS recency_segment_id

		FROM customer_history
	),

	recency_median AS (
		SELECT
			*,

			PERCENTILE_CONT(0.5)
				WITHIN GROUP (
					ORDER BY days_since_last_decision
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

			MIN(days_since_last_decision)
				AS min_recency_days,

			MAX(days_since_last_decision)
				AS max_recency_days,

			AVG(1.0 * days_since_last_decision)
				AS avg_recency_days,

			MAX(median_recency_days)
				AS median_recency_days,

			AVG(1.0 * application_history_span)
				AS avg_history_span_days,

			SUM(n_prev)
				AS total_previous_applications,

			AVG(1.0 * n_prev)
				AS avg_previous_applications,

			AVG(approval_rate)
				AS avg_approval_rate,

			AVG(rejection_rate)
				AS avg_rejection_rate,

			AVG(cancellation_rate)
				AS avg_cancellation_rate,

			SUM(amt_credit)
				AS total_current_credit,

			AVG(amt_credit)
				AS avg_current_credit,

			AVG(avg_approved_credit)
				AS avg_previous_approved_credit,

			AVG(amt_income)
				AS avg_income,

			AVG(credit_income_ratio)
				AS avg_credit_income_ratio,

			AVG(annuity_income_ratio)
				AS avg_annuity_income_ratio

		FROM recency_median

		GROUP BY recency_segment_id
	)

	SELECT
		recency_segment_id,

		CASE recency_segment_id
			WHEN 0 THEN 'No Previous History'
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
		total_previous_applications,
		avg_previous_applications,
		avg_approval_rate,
		avg_rejection_rate,
		avg_cancellation_rate,
		total_current_credit,
		avg_current_credit,
		avg_previous_approved_credit,
		avg_income,
		avg_credit_income_ratio,
		avg_annuity_income_ratio

	FROM recency_summary

	ORDER BY recency_segment_id;

-- Q8. Combined Previous Application Risk

WITH portfolio_summary AS (
    SELECT
        COUNT(*) AS portfolio_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS portfolio_defaults,

        SUM(amt_credit) AS portfolio_credit

    FROM dbo.application_train
),

customer_history AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        COALESCE(p.n_prev, 0) AS n_prev,

        COALESCE(p.n_approved, 0) AS n_approved,

        COALESCE(p.n_refused, 0) AS n_refused,

        p.approval_rate,
        p.rejection_rate,
        p.days_since_last_decision,
        p.avg_approved_credit

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr
),

risk_segment AS (
    SELECT
        *,

        CASE
            WHEN n_prev = 0
                THEN 'No History'

            WHEN n_prev <= 3
                THEN 'Low Frequency'

            WHEN n_prev <= 10
                THEN 'Medium Frequency'

            ELSE 'High Frequency'
        END AS frequency_segment,

        CASE
            WHEN n_prev = 0
                THEN 'No History'

            WHEN rejection_rate IS NULL
                OR rejection_rate < 0
                OR rejection_rate > 1
                THEN 'Unknown Rejection'

            WHEN rejection_rate = 0
                THEN 'No Rejection'

            WHEN rejection_rate < 0.25
                THEN 'Low Rejection'

            WHEN rejection_rate < 0.50
                THEN 'Medium Rejection'

            ELSE 'High Rejection'
        END AS rejection_segment,

        CASE
            WHEN n_prev = 0
                THEN 'No History'

            WHEN days_since_last_decision IS NULL
                OR days_since_last_decision < 0
                THEN 'Unknown Recency'

            WHEN days_since_last_decision <= 90
                THEN 'Recent'

            WHEN days_since_last_decision <= 365
                THEN 'Medium Recency'

            ELSE 'Old History'
        END AS recency_segment

    FROM customer_history
),

risk_summary AS (
    SELECT
        frequency_segment,
        rejection_segment,
        recency_segment,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END)
            AS non_default_customers,

        SUM(n_prev)
            AS total_previous_applications,

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        SUM(n_approved) AS total_approved,

        SUM(n_refused) AS total_refused,

        AVG(approval_rate)
            AS avg_approval_rate,

        AVG(rejection_rate)
            AS avg_rejection_rate,

        AVG(1.0 * days_since_last_decision)
            AS avg_recency_days,

        AVG(avg_approved_credit)
            AS avg_previous_approved_credit,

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
        frequency_segment,
        rejection_segment,
        recency_segment

    HAVING COUNT(*) >= 100
),

risk_metrics AS (
    SELECT
        r.frequency_segment,
        r.rejection_segment,
        r.recency_segment,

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

        r.total_previous_applications,
        r.avg_previous_applications,
        r.avg_approval_rate,
        r.avg_rejection_rate,

        CAST(
            1.0 * r.total_approved
            / NULLIF(r.total_previous_applications, 0)
            AS DECIMAL(18,6)
        ) AS weighted_approval_rate,

        CAST(
            1.0 * r.total_refused
            / NULLIF(r.total_previous_applications, 0)
            AS DECIMAL(18,6)
        ) AS weighted_rejection_rate,

        r.avg_recency_days,
        r.avg_previous_approved_credit,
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