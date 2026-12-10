USE CreditRisk;
GO

-- RISK SEGMENTATION

-- Q1. Integrated History Coverage

WITH integrated_customer AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,

        a.ext_source_1,
        a.ext_source_2,
        a.ext_source_3,

        CASE
            WHEN p.sk_id_curr IS NOT NULL
                AND b.sk_id_curr IS NOT NULL
                THEN 1

            WHEN p.sk_id_curr IS NOT NULL
                AND b.sk_id_curr IS NULL
                THEN 2

            WHEN p.sk_id_curr IS NULL
                AND b.sk_id_curr IS NOT NULL
                THEN 3

            ELSE 4
        END AS history_segment_id,

        -- Previous Application

        COALESCE(p.n_prev, 0) AS n_prev,

        COALESCE(p.n_approved, 0) AS n_approved,

        COALESCE(p.n_refused, 0) AS n_refused,

        p.approval_rate,
        p.rejection_rate,

        -- Bureau History

        COALESCE(b.n_bureau, 0) AS n_bureau,

        CASE
            WHEN b.sk_id_curr IS NULL THEN 0
            ELSE b.n_overdue
        END AS n_overdue,

        COALESCE(b.n_overdue_known, 0)
            AS n_overdue_known,

        COALESCE(b.n_debt_known, 0)
            AS n_debt_known,

        b.active_credit_rate,

        b.total_debt AS bureau_debt_amount,

        b.debt_credit_ratio,
        b.matched_total_credit,
        b.matched_total_debt

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

history_summary AS (
    SELECT
        history_segment_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END)
            AS non_default_customers,

        -- Current Financial Information

        SUM(amt_credit) AS total_current_credit,

        AVG(amt_credit) AS avg_current_credit,

        AVG(amt_income) AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        AVG(ext_source_1) AS avg_ext_source_1,

        AVG(ext_source_2) AS avg_ext_source_2,

        AVG(ext_source_3) AS avg_ext_source_3,

        -- Previous Application

        SUM(n_prev) AS total_previous_applications,

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        SUM(n_approved) AS total_approved,

        SUM(n_refused) AS total_refused,

        AVG(approval_rate)
            AS avg_approval_rate,

        AVG(rejection_rate)
            AS avg_rejection_rate,

        -- Bureau History

        SUM(n_bureau) AS total_bureau_credits,

        AVG(1.0 * n_bureau)
            AS avg_bureau_credits,

        AVG(active_credit_rate)
            AS avg_active_credit_rate,

        SUM(n_overdue)
            AS total_overdue_credits,

        SUM(n_overdue_known)
            AS total_overdue_known,

        SUM(n_debt_known)
            AS total_debt_known,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        AVG(bureau_debt_amount)
            AS avg_bureau_debt,

        AVG(debt_credit_ratio)
            AS avg_debt_credit_ratio,

        SUM(matched_total_credit)
            AS matched_total_credit,

        SUM(matched_total_debt)
            AS matched_total_debt

    FROM integrated_customer

    GROUP BY history_segment_id
)

SELECT
    history_segment_id,

    CASE history_segment_id
        WHEN 1 THEN 'Both Histories'
        WHEN 2 THEN 'Only Previous History'
        WHEN 3 THEN 'Only Bureau History'
        WHEN 4 THEN 'No History'
    END AS history_segment,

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

    -- Current Financial Information

    total_current_credit,

    CAST(
        100.0 * total_current_credit
        / NULLIF(SUM(total_current_credit) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS current_credit_pct,

    avg_current_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio,

    avg_ext_source_1,
    avg_ext_source_2,
    avg_ext_source_3,

    -- Previous Application

    total_previous_applications,
    avg_previous_applications,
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

    -- Bureau History

    total_bureau_credits,
    avg_bureau_credits,
    avg_active_credit_rate,
    total_overdue_credits,

    CAST(
        1.0 * total_overdue_credits
        / NULLIF(total_overdue_known, 0)
        AS DECIMAL(18,6)
    ) AS weighted_overdue_credit_rate,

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
    ) AS overdue_coverage_pct

FROM history_summary

ORDER BY history_segment_id;

-- Q2. Combined Financial and Previous Application Risk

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
        a.amt_annuity,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        COALESCE(p.n_prev, 0) AS n_prev,

        COALESCE(p.n_approved, 0) AS n_approved,

        COALESCE(p.n_refused, 0) AS n_refused,

        p.approval_rate,
        p.rejection_rate,
        p.days_since_last_decision,
        p.avg_approved_credit,
        p.avg_credit_application_ratio

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr
),

risk_segment AS (
    SELECT
        *,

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
        END AS score_segment,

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
        END AS rejection_segment

    FROM customer_history
),

risk_summary AS (
    SELECT
        score_segment,
        ati_segment,
        rejection_segment,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END)
            AS non_default_customers,

        AVG(ext_source_2)
            AS avg_external_score,

        AVG(amt_income)
            AS avg_income,

        AVG(amt_annuity)
            AS avg_annuity,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        SUM(amt_credit)
            AS total_current_credit,

        AVG(amt_credit)
            AS avg_current_credit,

        SUM(n_prev)
            AS total_previous_applications,

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        SUM(n_approved)
            AS total_approved,

        SUM(n_refused)
            AS total_refused,

        AVG(approval_rate)
            AS avg_approval_rate,

        AVG(rejection_rate)
            AS avg_rejection_rate,

        AVG(1.0 * days_since_last_decision)
            AS avg_recency_days,

        AVG(avg_approved_credit)
            AS avg_previous_approved_credit,

        AVG(avg_credit_application_ratio)
            AS avg_credit_application_ratio

    FROM risk_segment

    GROUP BY
        score_segment,
        ati_segment,
        rejection_segment

    HAVING COUNT(*) >= 100
),

risk_metrics AS (
    SELECT
        r.score_segment,
        r.ati_segment,
        r.rejection_segment,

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

        r.avg_external_score,
        r.avg_income,
        r.avg_annuity,
        r.avg_credit_income_ratio,
        r.avg_annuity_income_ratio,

        r.total_current_credit,

        CAST(
            100.0 * r.total_current_credit
            / NULLIF(p.portfolio_credit, 0)
            AS DECIMAL(10,4)
        ) AS current_credit_pct,

        r.avg_current_credit,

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
        r.avg_credit_application_ratio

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


-- Q3. Combined Financial and Bureau Risk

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
            WHEN ext_source_2 IS NULL
                OR ext_source_2 < 0
                OR ext_source_2 > 1
                THEN 'Unknown Score'

            WHEN ext_source_2 < 0.4
                THEN 'Low Score'

            WHEN ext_source_2 < 0.6
                THEN 'Medium Score'

            ELSE 'High Score'
        END AS score_segment,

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
        END AS debt_ratio_segment

    FROM customer_bureau
),

risk_summary AS (
    SELECT
        score_segment,
        overdue_segment,
        debt_ratio_segment,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END)
            AS non_default_customers,

        AVG(ext_source_2)
            AS avg_external_score,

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
            AS avg_annuity_income_ratio

    FROM risk_segment

    GROUP BY
        score_segment,
        overdue_segment,
        debt_ratio_segment

    HAVING COUNT(*) >= 100
),

risk_metrics AS (
    SELECT
        r.score_segment,
        r.overdue_segment,
        r.debt_ratio_segment,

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

        r.avg_external_score,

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
        r.avg_annuity_income_ratio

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

-- Q4. Combined Previous Application and Bureau Risk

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

integrated_customer AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        -- Previous Application

        COALESCE(p.n_prev, 0) AS n_prev,

        COALESCE(p.n_approved, 0) AS n_approved,

        COALESCE(p.n_refused, 0) AS n_refused,

        p.approval_rate,
        p.rejection_rate,

        p.days_since_last_decision,

        -- Bureau History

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

        b.days_since_last_credit,

        b.total_debt AS bureau_debt_amount,

        b.total_overdue AS overdue_amount,

        b.matched_total_credit,
        b.matched_total_debt

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

risk_segment AS (
    SELECT
        *,

        -- Rejection Segmentation

        CASE
            WHEN n_prev = 0
                THEN 'No Previous History'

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

        -- Overdue Segmentation

        CASE
            WHEN n_bureau = 0
                THEN 'No Bureau History'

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

        -- Debt Ratio Segmentation

        CASE
            WHEN n_bureau = 0
                THEN 'No Bureau History'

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
        END AS debt_ratio_segment

    FROM integrated_customer
),

risk_summary AS (
    SELECT
        rejection_segment,
        overdue_segment,
        debt_ratio_segment,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END)
            AS non_default_customers,

        -- Previous Application

        SUM(n_prev)
            AS total_previous_applications,

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        SUM(n_approved)
            AS total_approved,

        SUM(n_refused)
            AS total_refused,

        AVG(approval_rate)
            AS avg_approval_rate,

        AVG(rejection_rate)
            AS avg_rejection_rate,

        AVG(1.0 * days_since_last_decision)
            AS avg_application_recency_days,

        -- Bureau History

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

        SUM(n_matched_credit_debt)
            AS matched_credit_count,

        SUM(overdue_amount)
            AS total_overdue_amount,

        -- Debt Information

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
            AS avg_bureau_recency_days,

        -- Current Financial Information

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
        rejection_segment,
        overdue_segment,
        debt_ratio_segment

    HAVING COUNT(*) >= 100
),

risk_metrics AS (
    SELECT
        r.rejection_segment,
        r.overdue_segment,
        r.debt_ratio_segment,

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

        -- Previous Application Metrics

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

        r.avg_application_recency_days,

        -- Bureau Metrics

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

        r.total_overdue_amount,

        -- Debt Metrics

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

        r.avg_bureau_recency_days,

        -- Data Coverage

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

        -- Current Financial Metrics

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


-- Q5. Integrated Risk Factor Analysis


WITH integrated_customer AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        COALESCE(p.n_prev, 0) AS n_prev,
        p.rejection_rate,

        COALESCE(b.n_bureau, 0) AS n_bureau,

        b.n_overdue,
        b.n_overdue_known,
        b.debt_credit_ratio,

        b.total_debt AS bureau_debt_amount

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

risk_flags AS (
    SELECT
        *,

        -- Risk Factor 1: Low External Score

        CASE
            WHEN ext_source_2 IS NULL
                OR ext_source_2 < 0
                OR ext_source_2 > 1
                THEN NULL

            WHEN ext_source_2 < 0.4 THEN 1

            ELSE 0
        END AS flag_low_score,

        -- Risk Factor 2: High ATI

        CASE
            WHEN annuity_income_ratio IS NULL
                OR annuity_income_ratio < 0
                THEN NULL

            WHEN annuity_income_ratio >= 0.30
                THEN 1

            ELSE 0
        END AS flag_high_ati,

        -- Risk Factor 3: High Rejection

        CASE
            WHEN n_prev = 0
                OR rejection_rate IS NULL
                OR rejection_rate < 0
                OR rejection_rate > 1
                THEN NULL

            WHEN rejection_rate >= 0.50 THEN 1

            ELSE 0
        END AS flag_high_rejection,

        -- Risk Factor 4: Has Overdue

        CASE
            WHEN n_bureau = 0
                OR n_overdue IS NULL
                OR n_overdue_known IS NULL
                OR n_overdue < 0
                OR n_overdue > n_overdue_known
                OR n_overdue_known > n_bureau
                THEN NULL

            WHEN n_overdue > 0 THEN 1

            WHEN n_overdue_known < n_bureau
                THEN NULL

            ELSE 0
        END AS flag_overdue,

        -- Risk Factor 5: High Debt Ratio

        CASE
            WHEN n_bureau = 0
                OR debt_credit_ratio IS NULL
                OR debt_credit_ratio < 0
                THEN NULL

            WHEN debt_credit_ratio >= 0.50
                THEN 1

            ELSE 0
        END AS flag_high_debt_ratio

    FROM integrated_customer
),

risk_factor_data AS (
    SELECT
        f.*,

        r.risk_factor_count,
        r.known_factor_count,

        5 - r.known_factor_count
            AS unknown_factor_count

    FROM risk_flags AS f

    CROSS APPLY (
        SELECT
            COALESCE(SUM(v.flag_value), 0)
                AS risk_factor_count,

            COUNT(v.flag_value)
                AS known_factor_count

        FROM (
            VALUES
                (f.flag_low_score),
                (f.flag_high_ati),
                (f.flag_high_rejection),
                (f.flag_overdue),
                (f.flag_high_debt_ratio)
        ) AS v(flag_value)

    ) AS r
),

risk_summary AS (
    SELECT
        risk_factor_count,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END)
            AS non_default_customers,

        -- Data Completeness

        AVG(1.0 * known_factor_count)
            AS avg_known_factors,

        AVG(1.0 * unknown_factor_count)
            AS avg_unknown_factors,

        SUM(known_factor_count)
            AS total_known_factors,

        SUM(CASE WHEN known_factor_count = 5
            THEN 1 ELSE 0 END)
            AS complete_data_customers,

        SUM(CASE WHEN known_factor_count < 5
            THEN 1 ELSE 0 END)
            AS incomplete_data_customers,

        -- Individual Risk Factors

        SUM(flag_low_score)
            AS low_score_customers,

        SUM(flag_high_ati)
            AS high_ati_customers,

        SUM(flag_high_rejection)
            AS high_rejection_customers,

        SUM(flag_overdue)
            AS overdue_customers,

        SUM(flag_high_debt_ratio)
            AS high_debt_ratio_customers,

        -- Current Financial Information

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
            AS avg_external_score,

        -- Previous Application

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        AVG(rejection_rate)
            AS avg_rejection_rate,

        -- Bureau

        AVG(1.0 * n_bureau)
            AS avg_bureau_credits,

        AVG(1.0 * n_overdue)
            AS avg_overdue_credits,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        AVG(bureau_debt_amount)
            AS avg_bureau_debt,

        AVG(debt_credit_ratio)
            AS avg_debt_credit_ratio

    FROM risk_factor_data

    GROUP BY risk_factor_count
)

SELECT
    risk_factor_count,

    CONCAT(
        risk_factor_count,
        CASE WHEN risk_factor_count = 1
            THEN ' Risk Factor'
            ELSE ' Risk Factors'
        END
    ) AS risk_factor_segment,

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

    -- Data Completeness

    avg_known_factors,
    avg_unknown_factors,

    CAST(
        100.0 * total_known_factors
        / NULLIF(5.0 * total_customers, 0)
        AS DECIMAL(10,4)
    ) AS factor_coverage_pct,

    complete_data_customers,
    incomplete_data_customers,

    CAST(
        100.0 * complete_data_customers
        / NULLIF(total_customers, 0)
        AS DECIMAL(10,4)
    ) AS complete_data_pct,

    -- Individual Risk Factors

    low_score_customers,
    high_ati_customers,
    high_rejection_customers,
    overdue_customers,
    high_debt_ratio_customers,

    -- Current Financial Information

    total_current_credit,

    CAST(
        100.0 * total_current_credit
        / NULLIF(SUM(total_current_credit) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS current_credit_pct,

    avg_current_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio,
    avg_external_score,

    -- Previous Application

    avg_previous_applications,
    avg_rejection_rate,

    -- Bureau

    avg_bureau_credits,
    avg_overdue_credits,
    total_bureau_debt,

    CAST(
        100.0 * total_bureau_debt
        / NULLIF(SUM(total_bureau_debt) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS debt_pct,

    avg_bureau_debt,
    avg_debt_credit_ratio

FROM risk_summary

ORDER BY risk_factor_count;

-- Q6. Rule-based Risk Scoring

WITH integrated_customer AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        COALESCE(p.n_prev, 0) AS n_prev,
        p.rejection_rate,

        COALESCE(b.n_bureau, 0) AS n_bureau,

        b.n_overdue,
        b.n_overdue_known,
        b.debt_credit_ratio,
        b.total_debt AS bureau_debt_amount

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

risk_points AS (
    SELECT
        *,

        -- Factor 1: External Score
        -- Maximum: 30 points

        CASE
            WHEN ext_source_2 IS NULL
                OR ext_source_2 < 0
                OR ext_source_2 > 1
                THEN NULL

            WHEN ext_source_2 < 0.20 THEN 30
            WHEN ext_source_2 < 0.40 THEN 20
            WHEN ext_source_2 < 0.60 THEN 10

            ELSE 0
        END AS score_external,

        -- Factor 2: Overdue
        -- Maximum: 30 points

        CASE
            WHEN n_bureau = 0
                OR n_overdue IS NULL
                OR n_overdue_known IS NULL
                OR n_overdue < 0
                OR n_overdue > n_overdue_known
                OR n_overdue_known <> n_bureau
                THEN NULL

            WHEN n_overdue >= 3 THEN 30
            WHEN n_overdue = 2 THEN 25
            WHEN n_overdue = 1 THEN 15

            ELSE 0
        END AS score_overdue,

        -- Factor 3: Rejection Rate
        -- Maximum: 20 points

        CASE
            WHEN n_prev = 0
                OR rejection_rate IS NULL
                OR rejection_rate < 0
                OR rejection_rate > 1
                THEN NULL

            WHEN rejection_rate >= 0.50 THEN 20
            WHEN rejection_rate >= 0.25 THEN 10
            WHEN rejection_rate > 0 THEN 5

            ELSE 0
        END AS score_rejection,

        -- Factor 4: Debt-to-Credit Ratio
        -- Maximum: 15 points

        CASE
            WHEN n_bureau = 0
                OR debt_credit_ratio IS NULL
                OR debt_credit_ratio < 0
                THEN NULL

            WHEN debt_credit_ratio > 1 THEN 15
            WHEN debt_credit_ratio >= 0.50 THEN 10
            WHEN debt_credit_ratio >= 0.25 THEN 5

            ELSE 0
        END AS score_debt_ratio,

        -- Factor 5: Annuity-to-Income Ratio
        -- Maximum: 5 points

        CASE
            WHEN annuity_income_ratio IS NULL
                OR annuity_income_ratio < 0
                THEN NULL

            WHEN annuity_income_ratio >= 0.30 THEN 5
            WHEN annuity_income_ratio >= 0.10 THEN 2

            ELSE 0
        END AS score_ati

    FROM integrated_customer
),

risk_score_calculation AS (
    SELECT
        p.*,

        s.raw_risk_score,
        s.available_max_score,
        s.known_factor_count,

        5 - s.known_factor_count
            AS unknown_factor_count

    FROM risk_points AS p

    CROSS APPLY (
        SELECT
            SUM(v.risk_points)
                AS raw_risk_score,

            COALESCE(
                SUM(
                    CASE
                        WHEN v.risk_points IS NOT NULL
                        THEN v.max_points
                        ELSE 0
                    END
                ),
                0
            ) AS available_max_score,

            COUNT(v.risk_points)
                AS known_factor_count

        FROM (
            VALUES
                (p.score_external, 30),
                (p.score_overdue, 30),
                (p.score_rejection, 20),
                (p.score_debt_ratio, 15),
                (p.score_ati, 5)
        ) AS v(risk_points, max_points)

    ) AS s
),

risk_score_final AS (
    SELECT
        *,

        CAST(
            100.0 * raw_risk_score
            / NULLIF(available_max_score, 0)
            AS DECIMAL(10,4)
        ) AS normalized_risk_score,

        CAST(
            100.0 * available_max_score / 100
            AS DECIMAL(10,4)
        ) AS score_coverage_pct,

        CAST(
            100.0 * known_factor_count / 5
            AS DECIMAL(10,4)
        ) AS factor_coverage_pct,

        CASE
            WHEN available_max_score = 0
                THEN 'No Information'

            WHEN available_max_score = 100
                THEN 'Complete Information'

            WHEN available_max_score >= 70
                THEN 'High Coverage'

            WHEN available_max_score >= 40
                THEN 'Medium Coverage'

            ELSE 'Low Coverage'
        END AS score_coverage_segment

    FROM risk_score_calculation
)

SELECT
    sk_id_curr,
    target,

    -- Original Financial Features

    amt_credit,
    amt_income,
    credit_income_ratio,
    annuity_income_ratio,
    ext_source_2,

    -- Previous Application Features

    n_prev,
    rejection_rate,

    -- Bureau Features

    n_bureau,
    n_overdue,
    debt_credit_ratio,
    bureau_debt_amount,

    -- Individual Risk Scores

    score_external,
    score_overdue,
    score_rejection,
    score_debt_ratio,
    score_ati,

    -- Total Risk Score

    raw_risk_score,
    available_max_score,
    normalized_risk_score,

    -- Data Coverage

    known_factor_count,
    unknown_factor_count,
    factor_coverage_pct,
    score_coverage_pct,
    score_coverage_segment

FROM risk_score_final

ORDER BY sk_id_curr;

-- Q7. Risk Tier Segmentation

WITH integrated_customer AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        COALESCE(p.n_prev, 0) AS n_prev,
        p.rejection_rate,

        COALESCE(b.n_bureau, 0) AS n_bureau,
        b.n_overdue,
        b.n_overdue_known,
        b.debt_credit_ratio,

        b.total_debt AS bureau_debt_amount

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

risk_points AS (
    SELECT
        *,

        -- External Score: Maximum 30

        CASE
            WHEN ext_source_2 IS NULL
                OR ext_source_2 < 0
                OR ext_source_2 > 1
                THEN NULL

            WHEN ext_source_2 < 0.20 THEN 30
            WHEN ext_source_2 < 0.40 THEN 20
            WHEN ext_source_2 < 0.60 THEN 10

            ELSE 0
        END AS score_external,

        -- Overdue: Maximum 30

        CASE
            WHEN n_bureau = 0
                OR n_overdue IS NULL
                OR n_overdue_known IS NULL
                OR n_overdue < 0
                OR n_overdue > n_overdue_known
                OR n_overdue_known <> n_bureau
                THEN NULL

            WHEN n_overdue >= 3 THEN 30
            WHEN n_overdue = 2 THEN 25
            WHEN n_overdue = 1 THEN 15

            ELSE 0
        END AS score_overdue,

        -- Rejection Rate: Maximum 20

        CASE
            WHEN n_prev = 0
                OR rejection_rate IS NULL
                OR rejection_rate < 0
                OR rejection_rate > 1
                THEN NULL

            WHEN rejection_rate >= 0.50 THEN 20
            WHEN rejection_rate >= 0.25 THEN 10
            WHEN rejection_rate > 0 THEN 5

            ELSE 0
        END AS score_rejection,

        -- Debt-to-Credit Ratio: Maximum 15

        CASE
            WHEN n_bureau = 0
                OR debt_credit_ratio IS NULL
                OR debt_credit_ratio < 0
                THEN NULL

            WHEN debt_credit_ratio > 1 THEN 15
            WHEN debt_credit_ratio >= 0.50 THEN 10
            WHEN debt_credit_ratio >= 0.25 THEN 5

            ELSE 0
        END AS score_debt_ratio,

        -- Annuity-to-Income Ratio: Maximum 5

        CASE
            WHEN annuity_income_ratio IS NULL
                OR annuity_income_ratio < 0
                THEN NULL

            WHEN annuity_income_ratio >= 0.30 THEN 5
            WHEN annuity_income_ratio >= 0.10 THEN 2

            ELSE 0
        END AS score_ati

    FROM integrated_customer
),

risk_score_calculation AS (
    SELECT
        p.*,

        s.raw_risk_score,
        s.available_max_score,
        s.known_factor_count,

        5 - s.known_factor_count
            AS unknown_factor_count

    FROM risk_points AS p

    CROSS APPLY (
        SELECT
            SUM(v.risk_points)
                AS raw_risk_score,

            SUM(
                CASE
                    WHEN v.risk_points IS NOT NULL
                    THEN v.max_points
                    ELSE 0
                END
            ) AS available_max_score,

            COUNT(v.risk_points)
                AS known_factor_count

        FROM (
            VALUES
                (p.score_external, 30),
                (p.score_overdue, 30),
                (p.score_rejection, 20),
                (p.score_debt_ratio, 15),
                (p.score_ati, 5)
        ) AS v(risk_points, max_points)

    ) AS s
),

risk_score_final AS (
    SELECT
        *,

        CAST(
            100.0 * raw_risk_score
            / NULLIF(available_max_score, 0)
            AS DECIMAL(10,4)
        ) AS normalized_risk_score,

        CAST(
            available_max_score
            AS DECIMAL(10,4)
        ) AS score_coverage_pct

    FROM risk_score_calculation
),

risk_tier AS (
    SELECT
        *,

        CASE
            WHEN normalized_risk_score IS NULL
                OR score_coverage_pct < 70
                THEN 6

            WHEN normalized_risk_score < 20 THEN 1

            WHEN normalized_risk_score < 40 THEN 2

            WHEN normalized_risk_score < 60 THEN 3

            WHEN normalized_risk_score < 80 THEN 4

            ELSE 5
        END AS risk_tier_id

    FROM risk_score_final
),

risk_tier_summary AS (
    SELECT
        risk_tier_id,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END)
            AS non_default_customers,

        -- Risk Score Statistics

        MIN(normalized_risk_score)
            AS min_risk_score,

        MAX(normalized_risk_score)
            AS max_risk_score,

        AVG(normalized_risk_score)
            AS avg_risk_score,

        AVG(1.0 * raw_risk_score)
            AS avg_raw_risk_score,

        -- Data Coverage

        AVG(score_coverage_pct)
            AS avg_score_coverage_pct,

        AVG(1.0 * known_factor_count)
            AS avg_known_factors,

        AVG(1.0 * unknown_factor_count)
            AS avg_unknown_factors,

        SUM(CASE WHEN available_max_score = 100
            THEN 1 ELSE 0 END)
            AS complete_data_customers,

        SUM(CASE WHEN available_max_score < 100
            THEN 1 ELSE 0 END)
            AS incomplete_data_customers,

        -- Average Component Scores

        AVG(1.0 * score_external)
            AS avg_score_external,

        AVG(1.0 * score_overdue)
            AS avg_score_overdue,

        AVG(1.0 * score_rejection)
            AS avg_score_rejection,

        AVG(1.0 * score_debt_ratio)
            AS avg_score_debt_ratio,

        AVG(1.0 * score_ati)
            AS avg_score_ati,

        -- Current Financial Information

        SUM(amt_credit)
            AS total_current_credit,

        SUM(CASE WHEN target = 1
            THEN amt_credit ELSE 0 END)
            AS default_customer_credit,

        AVG(amt_credit)
            AS avg_current_credit,

        AVG(amt_income)
            AS avg_income,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        AVG(ext_source_2)
            AS avg_external_score,

        -- Previous Application

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        AVG(rejection_rate)
            AS avg_rejection_rate,

        -- Bureau

        AVG(1.0 * n_bureau)
            AS avg_bureau_credits,

        SUM(CASE WHEN n_overdue > 0
            THEN 1 ELSE 0 END)
            AS overdue_customers,

        AVG(1.0 * n_overdue)
            AS avg_overdue_credits,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        AVG(bureau_debt_amount)
            AS avg_bureau_debt,

        AVG(debt_credit_ratio)
            AS avg_debt_credit_ratio

    FROM risk_tier

    GROUP BY risk_tier_id
)

SELECT
    risk_tier_id,

    CASE risk_tier_id
        WHEN 1 THEN 'Very Low Risk'
        WHEN 2 THEN 'Low Risk'
        WHEN 3 THEN 'Medium Risk'
        WHEN 4 THEN 'High Risk'
        WHEN 5 THEN 'Very High Risk'
        WHEN 6 THEN 'Insufficient Information'
    END AS risk_tier,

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

    -- Risk Score Statistics

    min_risk_score,
    max_risk_score,
    avg_risk_score,
    avg_raw_risk_score,

    -- Coverage

    avg_score_coverage_pct,
    avg_known_factors,
    avg_unknown_factors,
    complete_data_customers,
    incomplete_data_customers,

    CAST(
        100.0 * complete_data_customers
        / NULLIF(total_customers, 0)
        AS DECIMAL(10,4)
    ) AS complete_data_pct,

    -- Average Component Scores

    avg_score_external,
    avg_score_overdue,
    avg_score_rejection,
    avg_score_debt_ratio,
    avg_score_ati,

    -- Current Financial Information

    total_current_credit,

    CAST(
        100.0 * total_current_credit
        / NULLIF(SUM(total_current_credit) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS current_credit_pct,

    default_customer_credit,

    CAST(
        100.0 * default_customer_credit
        / NULLIF(total_current_credit, 0)
        AS DECIMAL(10,4)
    ) AS default_customer_credit_pct,

    avg_current_credit,
    avg_income,
    avg_credit_income_ratio,
    avg_annuity_income_ratio,
    avg_external_score,

    -- Previous Application

    avg_previous_applications,
    avg_rejection_rate,

    -- Bureau

    avg_bureau_credits,
    overdue_customers,
    avg_overdue_credits,
    total_bureau_debt,

    CAST(
        100.0 * total_bureau_debt
        / NULLIF(SUM(total_bureau_debt) OVER(), 0)
        AS DECIMAL(10,4)
    ) AS debt_pct,

    avg_bureau_debt,
    avg_debt_credit_ratio

FROM risk_tier_summary

ORDER BY risk_tier_id;

-- Q8. Risk Concentration and Customer Profiling

WITH integrated_customer AS (
    SELECT
        a.sk_id_curr,
        a.target,
        a.amt_credit,
        a.amt_income,
        a.credit_income_ratio,
        a.annuity_income_ratio,
        a.ext_source_2,

        COALESCE(p.n_prev, 0) AS n_prev,
        p.rejection_rate,

        COALESCE(b.n_bureau, 0) AS n_bureau,
        b.n_overdue,
        b.n_overdue_known,
        b.debt_credit_ratio,
        b.active_credit_rate,
        b.days_since_last_credit,

        b.total_debt AS bureau_debt_amount

    FROM dbo.application_train AS a

    LEFT JOIN dbo.prev_agg AS p
        ON a.sk_id_curr = p.sk_id_curr

    LEFT JOIN dbo.bureau_agg AS b
        ON a.sk_id_curr = b.sk_id_curr
),

risk_points AS (
    SELECT
        *,

        -- External Score: Maximum 30

        CASE
            WHEN ext_source_2 IS NULL
                OR ext_source_2 < 0
                OR ext_source_2 > 1
                THEN NULL

            WHEN ext_source_2 < 0.20 THEN 30
            WHEN ext_source_2 < 0.40 THEN 20
            WHEN ext_source_2 < 0.60 THEN 10

            ELSE 0
        END AS score_external,

        -- Overdue: Maximum 30

        CASE
            WHEN n_bureau = 0
                OR n_overdue IS NULL
                OR n_overdue_known IS NULL
                OR n_overdue < 0
                OR n_overdue > n_overdue_known
                OR n_overdue_known <> n_bureau
                THEN NULL

            WHEN n_overdue >= 3 THEN 30
            WHEN n_overdue = 2 THEN 25
            WHEN n_overdue = 1 THEN 15

            ELSE 0
        END AS score_overdue,

        -- Rejection Rate: Maximum 20

        CASE
            WHEN n_prev = 0
                OR rejection_rate IS NULL
                OR rejection_rate < 0
                OR rejection_rate > 1
                THEN NULL

            WHEN rejection_rate >= 0.50 THEN 20
            WHEN rejection_rate >= 0.25 THEN 10
            WHEN rejection_rate > 0 THEN 5

            ELSE 0
        END AS score_rejection,

        -- Debt Ratio: Maximum 15

        CASE
            WHEN n_bureau = 0
                OR debt_credit_ratio IS NULL
                OR debt_credit_ratio < 0
                THEN NULL

            WHEN debt_credit_ratio > 1 THEN 15
            WHEN debt_credit_ratio >= 0.50 THEN 10
            WHEN debt_credit_ratio >= 0.25 THEN 5

            ELSE 0
        END AS score_debt_ratio,

        -- ATI: Maximum 5

        CASE
            WHEN annuity_income_ratio IS NULL
                OR annuity_income_ratio < 0
                THEN NULL

            WHEN annuity_income_ratio >= 0.30 THEN 5
            WHEN annuity_income_ratio >= 0.10 THEN 2

            ELSE 0
        END AS score_ati

    FROM integrated_customer
),

risk_score_calculation AS (
    SELECT
        p.*,

        s.raw_risk_score,
        s.available_max_score,
        s.known_factor_count

    FROM risk_points AS p

    CROSS APPLY (
        SELECT
            SUM(v.risk_points)
                AS raw_risk_score,

            SUM(
                CASE
                    WHEN v.risk_points IS NOT NULL
                    THEN v.max_points
                    ELSE 0
                END
            ) AS available_max_score,

            COUNT(v.risk_points)
                AS known_factor_count

        FROM (
            VALUES
                (p.score_external, 30),
                (p.score_overdue, 30),
                (p.score_rejection, 20),
                (p.score_debt_ratio, 15),
                (p.score_ati, 5)
        ) AS v(risk_points, max_points)

    ) AS s
),

risk_score_final AS (
    SELECT
        *,

        CAST(
            100.0 * raw_risk_score
            / NULLIF(available_max_score, 0)
            AS DECIMAL(10,4)
        ) AS normalized_risk_score

    FROM risk_score_calculation
),

risk_tier AS (
    SELECT
        *,

        CASE
            WHEN normalized_risk_score IS NULL
                OR available_max_score < 70
                THEN 6

            WHEN normalized_risk_score < 20 THEN 1
            WHEN normalized_risk_score < 40 THEN 2
            WHEN normalized_risk_score < 60 THEN 3
            WHEN normalized_risk_score < 80 THEN 4

            ELSE 5
        END AS risk_tier_id

    FROM risk_score_final
),

portfolio_summary AS (
    SELECT
        COUNT(*) AS portfolio_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS portfolio_defaults,

        SUM(amt_credit) AS portfolio_credit,

        SUM(bureau_debt_amount) AS portfolio_debt

    FROM risk_tier
),

tier_summary AS (
    SELECT
        risk_tier_id,

        CASE risk_tier_id
            WHEN 5 THEN 1
            WHEN 4 THEN 2
            WHEN 3 THEN 3
            WHEN 2 THEN 4
            WHEN 1 THEN 5
            WHEN 6 THEN 6
        END AS review_order,

        COUNT(*) AS total_customers,

        SUM(CASE WHEN target = 1
            THEN 1 ELSE 0 END)
            AS default_customers,

        SUM(CASE WHEN target = 0
            THEN 1 ELSE 0 END)
            AS non_default_customers,

        -- Credit Concentration

        SUM(amt_credit)
            AS total_current_credit,

        SUM(CASE WHEN target = 1
            THEN amt_credit ELSE 0 END)
            AS default_customer_credit,

        SUM(bureau_debt_amount)
            AS total_bureau_debt,

        -- Score Profiling

        AVG(normalized_risk_score)
            AS avg_risk_score,

        AVG(1.0 * available_max_score)
            AS avg_score_coverage_pct,

        -- Financial Profiling

        AVG(amt_income)
            AS avg_income,

        AVG(amt_credit)
            AS avg_current_credit,

        AVG(credit_income_ratio)
            AS avg_credit_income_ratio,

        AVG(annuity_income_ratio)
            AS avg_annuity_income_ratio,

        AVG(ext_source_2)
            AS avg_external_score,

        -- Previous Application Profiling

        AVG(1.0 * n_prev)
            AS avg_previous_applications,

        AVG(rejection_rate)
            AS avg_rejection_rate,

        -- Bureau Profiling

        AVG(1.0 * n_bureau)
            AS avg_bureau_credits,

        AVG(active_credit_rate)
            AS avg_active_credit_rate,

        AVG(debt_credit_ratio)
            AS avg_debt_credit_ratio,

        AVG(1.0 * days_since_last_credit)
            AS avg_bureau_recency_days,

        SUM(CASE WHEN n_overdue > 0
            THEN 1 ELSE 0 END)
            AS overdue_customers,

        -- Risk Factor Profiling

        SUM(CASE WHEN score_external >= 20
            THEN 1 ELSE 0 END)
            AS low_score_customers,

        SUM(CASE WHEN score_rejection = 20
            THEN 1 ELSE 0 END)
            AS high_rejection_customers,

        SUM(CASE WHEN score_debt_ratio >= 10
            THEN 1 ELSE 0 END)
            AS high_debt_ratio_customers,

        SUM(CASE WHEN score_ati = 5
            THEN 1 ELSE 0 END)
            AS high_ati_customers,

        SUM(CASE WHEN available_max_score = 100
            THEN 1 ELSE 0 END)
            AS complete_data_customers

    FROM risk_tier

    GROUP BY risk_tier_id
),

cumulative_summary AS (
    SELECT
        *,

        CASE WHEN risk_tier_id <> 6 THEN
            SUM(total_customers) OVER (
                ORDER BY review_order
                ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
            )
        END AS cumulative_customers,

        CASE WHEN risk_tier_id <> 6 THEN
            SUM(default_customers) OVER (
                ORDER BY review_order
                ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
            )
        END AS cumulative_defaults,

        CASE WHEN risk_tier_id <> 6 THEN
            SUM(total_current_credit) OVER (
                ORDER BY review_order
                ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
            )
        END AS cumulative_current_credit,

        CASE WHEN risk_tier_id <> 6 THEN
            SUM(total_bureau_debt) OVER (
                ORDER BY review_order
                ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
            )
        END AS cumulative_bureau_debt

    FROM tier_summary
)

SELECT
    r.review_order,
    r.risk_tier_id,

    CASE r.risk_tier_id
        WHEN 1 THEN 'Very Low Risk'
        WHEN 2 THEN 'Low Risk'
        WHEN 3 THEN 'Medium Risk'
        WHEN 4 THEN 'High Risk'
        WHEN 5 THEN 'Very High Risk'
        WHEN 6 THEN 'Insufficient Information'
    END AS risk_tier,

    r.total_customers,
    r.default_customers,
    r.non_default_customers,

    -- Segment Risk Metrics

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

    -- Cumulative Risk Concentration

    r.cumulative_customers,
    r.cumulative_defaults,

    CAST(
        100.0 * r.cumulative_customers
        / NULLIF(p.portfolio_customers, 0)
        AS DECIMAL(10,4)
    ) AS cumulative_customer_pct,

    CAST(
        100.0 * r.cumulative_defaults
        / NULLIF(p.portfolio_defaults, 0)
        AS DECIMAL(10,4)
    ) AS cumulative_default_capture_pct,

    CAST(
        100.0 * r.cumulative_defaults
        / NULLIF(r.cumulative_customers, 0)
        AS DECIMAL(10,4)
    ) AS cumulative_default_rate_pct,

    CAST(
        (1.0 * r.cumulative_defaults
            / NULLIF(r.cumulative_customers, 0))
        /
        NULLIF(
            1.0 * p.portfolio_defaults
            / NULLIF(p.portfolio_customers, 0),
            0
        )
        AS DECIMAL(18,6)
    ) AS cumulative_lift,

    -- Credit Concentration

    r.total_current_credit,

    CAST(
        100.0 * r.total_current_credit
        / NULLIF(p.portfolio_credit, 0)
        AS DECIMAL(10,4)
    ) AS current_credit_pct,

    r.default_customer_credit,

    CAST(
        100.0 * r.default_customer_credit
        / NULLIF(r.total_current_credit, 0)
        AS DECIMAL(10,4)
    ) AS default_customer_credit_pct,

    r.cumulative_current_credit,

    CAST(
        100.0 * r.cumulative_current_credit
        / NULLIF(p.portfolio_credit, 0)
        AS DECIMAL(10,4)
    ) AS cumulative_current_credit_pct,

    r.total_bureau_debt,

    CAST(
        100.0 * r.total_bureau_debt
        / NULLIF(p.portfolio_debt, 0)
        AS DECIMAL(10,4)
    ) AS debt_pct,

    r.cumulative_bureau_debt,

    CAST(
        100.0 * r.cumulative_bureau_debt
        / NULLIF(p.portfolio_debt, 0)
        AS DECIMAL(10,4)
    ) AS cumulative_debt_pct,

    -- Customer Profiling

    r.avg_risk_score,
    r.avg_score_coverage_pct,
    r.avg_income,
    r.avg_current_credit,
    r.avg_credit_income_ratio,
    r.avg_annuity_income_ratio,
    r.avg_external_score,

    r.avg_previous_applications,
    r.avg_rejection_rate,

    r.avg_bureau_credits,
    r.avg_active_credit_rate,
    r.avg_debt_credit_ratio,
    r.avg_bureau_recency_days,

    -- Risk Factor Profiling

    r.overdue_customers,
    r.low_score_customers,
    r.high_rejection_customers,
    r.high_debt_ratio_customers,
    r.high_ati_customers,
    r.complete_data_customers,

    CAST(
        100.0 * r.complete_data_customers
        / NULLIF(r.total_customers, 0)
        AS DECIMAL(10,4)
    ) AS complete_data_pct

FROM cumulative_summary AS r

CROSS JOIN portfolio_summary AS p

ORDER BY r.review_order;