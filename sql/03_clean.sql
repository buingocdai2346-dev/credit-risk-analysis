USE CreditRisk;
GO

IF OBJECT_ID('dbo.application_train') IS NOT NULL
    DROP TABLE dbo.application_train;
GO

WITH c AS (
    SELECT 
        TRY_CAST(SK_ID_CURR AS INT) AS sk_id_curr,
        TRY_CAST(TARGET AS TINYINT) AS target,
        NULLIF(NAME_CONTRACT_TYPE,'') AS contract_type,

        CASE WHEN CODE_GENDER IN ('M','F') 
             THEN CODE_GENDER 
        END AS gender,

        NULLIF(FLAG_OWN_CAR,'') AS flag_own_car,
        TRY_CAST(OWN_CAR_AGE AS FLOAT) AS own_car_age,
        NULLIF(NAME_INCOME_TYPE,'') AS income_type,
        NULLIF(NAME_EDUCATION_TYPE,'') AS education_type,
        NULLIF(NAME_FAMILY_STATUS,'') AS family_status,
        NULLIF(NAME_HOUSING_TYPE,'') AS housing_type,
        NULLIF(OCCUPATION_TYPE,'') AS occupation_type,

        CASE WHEN ORGANIZATION_TYPE IN ('XNA','') THEN NULL
             ELSE ORGANIZATION_TYPE 
        END AS organization_type,

        TRY_CAST(CNT_CHILDREN AS INT) AS cnt_children,
        TRY_CAST(CNT_FAM_MEMBERS AS FLOAT) AS cnt_fam_members,
        TRY_CAST(AMT_INCOME_TOTAL AS DECIMAL(18,2)) AS amt_income,
        TRY_CAST(AMT_CREDIT AS DECIMAL(18,2)) AS amt_credit,
        TRY_CAST(AMT_ANNUITY AS DECIMAL(18,2)) AS amt_annuity,
        TRY_CAST(AMT_GOODS_PRICE AS DECIMAL(18,2)) AS amt_goods_price,
        TRY_CAST(DAYS_BIRTH AS FLOAT) AS days_birth,
        TRY_CAST(DAYS_EMPLOYED AS FLOAT) AS days_employed,
        TRY_CAST(EXT_SOURCE_1 AS FLOAT) AS ext_source_1,
        TRY_CAST(EXT_SOURCE_2 AS FLOAT) AS ext_source_2,
        TRY_CAST(EXT_SOURCE_3 AS FLOAT) AS ext_source_3
    FROM stg.application_train
)

SELECT 
    sk_id_curr, target, contract_type, gender, flag_own_car, own_car_age,
    income_type, education_type, family_status, housing_type, occupation_type,
    organization_type, cnt_children, cnt_fam_members,
    amt_income, amt_credit, amt_annuity, amt_goods_price,

    CAST(-days_birth / 365.25 AS DECIMAL(5,1)) AS age_years,

    CASE WHEN days_employed = 365243 THEN NULL 
         ELSE CAST(-days_employed / 365.25 AS DECIMAL(5,1))
    END AS years_employed,

    CASE WHEN days_employed = 365243 THEN 1 
         ELSE 0 
    END AS is_employed_anomaly,

    CASE WHEN amt_income > 472500 THEN 1 
         ELSE 0 
    END AS is_income_outlier,

    CAST(amt_credit / NULLIF(amt_income,0) AS DECIMAL(10,2)) AS credit_income_ratio,

    CAST(amt_annuity / NULLIF(amt_income,0) AS DECIMAL(10,4)) AS annuity_income_ratio,

    ext_source_1, ext_source_2, ext_source_3

INTO dbo.application_train
FROM c;
GO

ALTER TABLE dbo.application_train
ALTER COLUMN sk_id_curr INT NOT NULL;
GO

ALTER TABLE dbo.application_train
ADD CONSTRAINT pk_application PRIMARY KEY (sk_id_curr);
GO
-- ==================================================


WITH cleaned AS (
    SELECT
        TRY_CAST(NULLIF(SK_ID_CURR, '') AS INT)
            AS sk_id_curr,

        TRY_CAST(NULLIF(SK_ID_BUREAU, '') AS INT)
            AS sk_id_bureau,

        NULLIF(CREDIT_ACTIVE, '')
            AS credit_active,

        NULLIF(CREDIT_CURRENCY, '')
            AS credit_currency,

        TRY_CAST(NULLIF(DAYS_CREDIT, '') AS INT)
            AS days_credit,

        TRY_CAST(NULLIF(CREDIT_DAY_OVERDUE, '') AS INT)
            AS credit_day_overdue,

        TRY_CAST(NULLIF(DAYS_CREDIT_ENDDATE, '') AS FLOAT)
            AS days_credit_enddate,

        TRY_CAST(NULLIF(DAYS_ENDDATE_FACT, '') AS FLOAT)
            AS days_enddate_fact,

        TRY_CAST(NULLIF(AMT_CREDIT_MAX_OVERDUE, '') AS DECIMAL(18,3))
            AS amt_credit_max_overdue,

        TRY_CAST(NULLIF(CNT_CREDIT_PROLONG, '') AS INT)
            AS cnt_credit_prolong,

        TRY_CAST(NULLIF(AMT_CREDIT_SUM, '') AS DECIMAL(18,3))
            AS amt_credit_sum,

        TRY_CAST(NULLIF(AMT_CREDIT_SUM_DEBT, '') AS DECIMAL(18,3))
            AS amt_credit_sum_debt,

        TRY_CAST(NULLIF(AMT_CREDIT_SUM_LIMIT, '') AS DECIMAL(18,3))
            AS amt_credit_sum_limit,

        TRY_CAST(NULLIF(AMT_CREDIT_SUM_OVERDUE, '') AS DECIMAL(18,3))
            AS amt_credit_sum_overdue,

        NULLIF(CREDIT_TYPE, '')
            AS credit_type,

        TRY_CAST(NULLIF(DAYS_CREDIT_UPDATE, '') AS INT)
            AS days_credit_update

    FROM stg.bureau
)

SELECT *,

    CASE
        WHEN amt_credit_sum_debt IS NULL THEN NULL
        WHEN amt_credit_sum_debt < 0 THEN 1
        ELSE 0
    END AS is_negative_debt,

    CASE
        WHEN amt_credit_sum_overdue IS NULL THEN NULL
        WHEN amt_credit_sum_overdue > 0 THEN 1
        ELSE 0
    END AS has_overdue,

    CASE
        WHEN credit_currency IS NULL THEN NULL
        WHEN credit_currency <> 'currency 1' THEN 1
        ELSE 0
    END AS is_non_main_currency,

    CASE
        WHEN amt_credit_sum_debt < 0 THEN 0
        ELSE amt_credit_sum_debt
    END AS amt_debt_nonneg

INTO dbo.bureau
FROM cleaned;

ALTER TABLE dbo.bureau
ALTER COLUMN sk_id_bureau INT NOT NULL;

ALTER TABLE dbo.bureau
ALTER COLUMN sk_id_curr INT NOT NULL;

ALTER TABLE dbo.bureau
ADD CONSTRAINT PK_bureau PRIMARY KEY CLUSTERED (sk_id_bureau);

CREATE NONCLUSTERED INDEX IX_bureau_sk_id_curr
ON dbo.bureau(sk_id_curr);

-- ==================================================

;WITH cleaned AS (
    SELECT
        TRY_CAST(NULLIF(SK_ID_PREV, '') AS INT)
            AS sk_id_prev,

        TRY_CAST(NULLIF(SK_ID_CURR, '') AS INT)
            AS sk_id_curr,

        NULLIF(NAME_CONTRACT_TYPE, '')
            AS contract_type,

        TRY_CAST(NULLIF(AMT_ANNUITY, '') AS DECIMAL(18,3))
            AS amt_annuity,

        TRY_CAST(NULLIF(AMT_APPLICATION, '') AS DECIMAL(18,3))
            AS amt_application,

        TRY_CAST(NULLIF(AMT_CREDIT, '') AS DECIMAL(18,3))
            AS amt_credit,

        TRY_CAST(NULLIF(AMT_DOWN_PAYMENT, '') AS DECIMAL(18,3))
            AS amt_down_payment,

        TRY_CAST(NULLIF(AMT_GOODS_PRICE, '') AS DECIMAL(18,3))
            AS amt_goods_price,

        TRY_CAST(NULLIF(RATE_DOWN_PAYMENT, '') AS FLOAT)
            AS rate_down_payment,

        NULLIF(NAME_CASH_LOAN_PURPOSE, '')
            AS cash_loan_purpose,

        NULLIF(NAME_CONTRACT_STATUS, '')
            AS contract_status,

        TRY_CAST(NULLIF(DAYS_DECISION, '') AS INT)
            AS days_decision,

        NULLIF(NAME_PAYMENT_TYPE, '')
            AS payment_type,

        NULLIF(CODE_REJECT_REASON, '')
            AS reject_reason,

        NULLIF(NAME_CLIENT_TYPE, '')
            AS client_type,

        NULLIF(CHANNEL_TYPE, '')
            AS channel_type,

        TRY_CAST(NULLIF(CNT_PAYMENT, '') AS FLOAT)
            AS cnt_payment,

        NULLIF(NAME_YIELD_GROUP, '')
            AS yield_group,

        TRY_CAST(NULLIF(DAYS_FIRST_DUE, '') AS FLOAT)
            AS days_first_due,

        TRY_CAST(NULLIF(DAYS_LAST_DUE_1ST_VERSION, '') AS FLOAT)
            AS days_last_due_1st_version,

        TRY_CAST(NULLIF(DAYS_LAST_DUE, '') AS FLOAT)
            AS days_last_due,

        TRY_CAST(NULLIF(DAYS_TERMINATION, '') AS FLOAT)
            AS days_termination,

        TRY_CAST(NULLIF(NFLAG_INSURED_ON_APPROVAL, '') AS FLOAT)
            AS is_insured_on_approval

    FROM stg.previous_application
),

processed AS (
    SELECT
        sk_id_prev,
        sk_id_curr,
        contract_type,
        amt_annuity,
        amt_application,
        amt_credit,
        amt_down_payment,
        amt_goods_price,
        rate_down_payment,

        CASE
            WHEN cash_loan_purpose = 'XNA' THEN NULL
            WHEN cash_loan_purpose = 'XAP' THEN 'Not Applicable'
            ELSE cash_loan_purpose
        END AS cash_loan_purpose,

        contract_status,
        days_decision,

        NULLIF(payment_type, 'XNA')
            AS payment_type,

        reject_reason,

        NULLIF(client_type, 'XNA')
            AS client_type,

        channel_type,
        cnt_payment,
        yield_group,

        NULLIF(days_first_due, 365243)
            AS days_first_due,

        NULLIF(days_last_due_1st_version, 365243)
            AS days_last_due_1st_version,

        NULLIF(days_last_due, 365243)
            AS days_last_due,

        NULLIF(days_termination, 365243)
            AS days_termination,

        is_insured_on_approval,

        CASE
            WHEN payment_type = 'XNA' THEN 1
            ELSE 0
        END AS is_payment_type_unknown

    FROM cleaned
)
SELECT
    *,
    CASE
        WHEN contract_status = 'Approved' THEN 1
        ELSE 0
    END AS is_approved,

    CASE
        WHEN contract_status = 'Refused' THEN 1
        ELSE 0
    END AS is_refused,

    CASE
        WHEN contract_status = 'Canceled' THEN 1
        ELSE 0
    END AS is_canceled,

    CASE
        WHEN contract_status = 'Unused offer' THEN 1
        ELSE 0
    END AS is_unused_offer,

    CASE
        WHEN amt_application > 0
        THEN CAST(
            amt_credit / NULLIF(amt_application, 0)
            AS DECIMAL(18,6)
        )
        ELSE NULL
    END AS credit_application_ratio,

    amt_credit - amt_application
        AS credit_application_diff

INTO dbo.previous_application
FROM processed;

ALTER TABLE dbo.previous_application
ALTER COLUMN sk_id_prev INT NOT NULL;

ALTER TABLE dbo.previous_application
ALTER COLUMN sk_id_curr INT NOT NULL;

ALTER TABLE dbo.previous_application
ADD CONSTRAINT PK_previous_application
PRIMARY KEY CLUSTERED (sk_id_prev);

CREATE NONCLUSTERED INDEX IX_previous_application_sk_id_curr
ON dbo.previous_application (sk_id_curr);