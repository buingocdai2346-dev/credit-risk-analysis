WITH aggregated AS (
    SELECT
        sk_id_curr,

        -- 1. Credit counts

        COUNT(*) AS n_bureau,

        SUM(CASE WHEN credit_active = 'Active'
            THEN 1 ELSE 0 END) AS n_active,

        SUM(CASE WHEN credit_active = 'Closed'
            THEN 1 ELSE 0 END) AS n_closed,

        SUM(CASE WHEN credit_active = 'Sold'
            THEN 1 ELSE 0 END) AS n_sold,

        SUM(CASE WHEN credit_active = 'Bad debt'
            THEN 1 ELSE 0 END) AS n_bad_debt,

        -- 2. Risk indicators

        SUM(has_overdue)
            AS n_overdue,

        SUM(is_negative_debt)
            AS n_negative_debt,

        SUM(is_non_main_currency)
            AS n_non_main_currency,

        COUNT(has_overdue)
            AS n_overdue_known,

        COUNT(is_negative_debt)
            AS n_debt_known,

        COUNT(is_non_main_currency)
            AS n_currency_known,

        -- 3. Financial metrics (currency 1 only)

        SUM(CASE WHEN credit_currency = 'currency 1'
            THEN amt_credit_sum
            END) AS total_credit,

        SUM(CASE WHEN credit_currency = 'currency 1'
            THEN amt_debt_nonneg
            END) AS total_debt,

        SUM(CASE WHEN credit_currency = 'currency 1'
            THEN amt_credit_sum_overdue
            END) AS total_overdue,

        AVG(CASE WHEN credit_currency = 'currency 1'
            THEN amt_credit_sum
            END) AS avg_credit,

        MAX(CASE WHEN credit_currency = 'currency 1'
            THEN amt_credit_sum
            END) AS max_credit,

        -- 4. Time metrics

        MAX(credit_day_overdue)
            AS max_overdue_days,

        AVG(CAST(credit_day_overdue AS DECIMAL(18,3)))
            AS avg_overdue_days,

        -MIN(days_credit)
            AS days_since_first_credit,

        -MAX(days_credit)
            AS days_since_last_credit,

        -- 5. Matched financial records

        SUM(CASE
            WHEN credit_currency = 'currency 1'
                AND amt_credit_sum > 0
                AND amt_debt_nonneg IS NOT NULL
            THEN amt_credit_sum
            END) AS matched_total_credit,

        SUM(CASE
            WHEN credit_currency = 'currency 1'
                AND amt_credit_sum > 0
                AND amt_debt_nonneg IS NOT NULL
            THEN amt_debt_nonneg
            END) AS matched_total_debt,

        COUNT(CASE
            WHEN credit_currency = 'currency 1'
                AND amt_credit_sum > 0
                AND amt_debt_nonneg IS NOT NULL
            THEN 1
            END) AS n_matched_credit_debt

    FROM dbo.bureau
    GROUP BY sk_id_curr
)

-- 6. Calculate ratios and create physical table

SELECT
    *,

    CAST(
        1.0 * n_active / NULLIF(n_bureau, 0)
        AS DECIMAL(18,6)
    ) AS active_credit_rate,

    CAST(
        1.0 * n_closed / NULLIF(n_bureau, 0)
        AS DECIMAL(18,6)
    ) AS closed_credit_rate,

    CAST(
        1.0 * n_overdue / NULLIF(n_overdue_known, 0)
        AS DECIMAL(18,6)
    ) AS overdue_credit_rate,

    CAST(
        matched_total_debt /
        NULLIF(matched_total_credit, 0)
        AS DECIMAL(18,6)
    ) AS debt_credit_ratio

INTO dbo.bureau_agg
FROM aggregated;

ALTER TABLE dbo.bureau_agg
ALTER COLUMN sk_id_curr INT NOT NULL;

ALTER TABLE dbo.bureau_agg
ADD CONSTRAINT PK_bureau_agg
PRIMARY KEY CLUSTERED (sk_id_curr);

-- ==================================================
-- 2. PREVIOUS APPLICATION AGGREGATION
-- ==================================================

;WITH aggregated AS (
    SELECT
        sk_id_curr,

        -- 1. Application counts

        COUNT(*) AS n_prev,

        SUM(is_approved) AS n_approved,

        SUM(is_refused) AS n_refused,

        SUM(is_canceled) AS n_canceled,

        SUM(is_unused_offer) AS n_unused_offer,

        SUM(is_payment_type_unknown)
            AS n_unknown_payment,

        -- 2. Contract types

        SUM(CASE WHEN contract_type = 'Cash loans'
            THEN 1 ELSE 0 END) AS n_cash_loans,

        SUM(CASE WHEN contract_type = 'Consumer loans'
            THEN 1 ELSE 0 END) AS n_consumer_loans,

        SUM(CASE WHEN contract_type = 'Revolving loans'
            THEN 1 ELSE 0 END) AS n_revolving_loans,

        SUM(CASE WHEN contract_type = 'XNA'
            OR contract_type IS NULL
            THEN 1 ELSE 0 END) AS n_unknown_contract_type,

        -- 3. Financial metrics

        SUM(amt_application)
            AS total_application,

        SUM(amt_credit)
            AS total_credit,

        AVG(amt_application)
            AS avg_application,

        AVG(amt_credit)
            AS avg_credit,

        MAX(amt_credit)
            AS max_credit,

        AVG(amt_annuity)
            AS avg_annuity,

        AVG(credit_application_ratio)
            AS avg_credit_application_ratio,

        AVG(credit_application_diff)
            AS avg_credit_application_diff,

        -- 4. Approved credit metrics

        SUM(CASE WHEN is_approved = 1
            THEN amt_credit
            END) AS total_approved_credit,

        AVG(CASE WHEN is_approved = 1
            THEN amt_credit
            END) AS avg_approved_credit,

        -- 5. Data quality indicators

        SUM(CASE WHEN amt_application = 0
            THEN 1 ELSE 0 END) AS n_zero_application,

        COUNT(credit_application_ratio)
            AS n_valid_ratio,

        -- 6. Time metrics

        -MIN(days_decision)
            AS days_since_first_decision,

        -MAX(days_decision)
            AS days_since_last_decision,

        AVG(CAST(cnt_payment AS DECIMAL(18,3)))
            AS avg_cnt_payment,

        MAX(cnt_payment)
            AS max_cnt_payment,

        COUNT(cnt_payment)
            AS n_payment_count_known

    FROM dbo.previous_application
    GROUP BY sk_id_curr
)

-- 7. Calculate ratios and create physical table

SELECT
    *,

    CAST(
        1.0 * n_approved / NULLIF(n_prev, 0)
        AS DECIMAL(18,6)
    ) AS approval_rate,

    CAST(
        1.0 * n_refused / NULLIF(n_prev, 0)
        AS DECIMAL(18,6)
    ) AS rejection_rate,

    CAST(
        1.0 * n_canceled / NULLIF(n_prev, 0)
        AS DECIMAL(18,6)
    ) AS cancellation_rate,

    CAST(
        1.0 * n_unused_offer / NULLIF(n_prev, 0)
        AS DECIMAL(18,6)
    ) AS unused_offer_rate,

    CAST(
        1.0 * n_unknown_payment / NULLIF(n_prev, 0)
        AS DECIMAL(18,6)
    ) AS unknown_payment_rate,

    CAST(
        1.0 * n_zero_application / NULLIF(n_prev, 0)
        AS DECIMAL(18,6)
    ) AS zero_application_rate,

    CAST(
        1.0 * n_valid_ratio / NULLIF(n_prev, 0)
        AS DECIMAL(18,6)
    ) AS valid_ratio_rate,

    CAST(
        1.0 * n_payment_count_known / NULLIF(n_prev, 0)
        AS DECIMAL(18,6)
    ) AS payment_count_coverage

INTO dbo.prev_agg
FROM aggregated;


ALTER TABLE dbo.prev_agg
ALTER COLUMN sk_id_curr INT NOT NULL;

ALTER TABLE dbo.prev_agg
ADD CONSTRAINT PK_prev_agg
PRIMARY KEY CLUSTERED (sk_id_curr);