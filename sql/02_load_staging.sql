USE covidGDP_project_sql;

/* ---------- Checks de volumen ---------- */
SELECT 'stg_government_response_raw' AS table_name, COUNT(*) AS n_rows FROM stg_government_response_raw
UNION ALL
SELECT 'stg_epidemiology_raw' AS table_name, COUNT(*) AS n_rows FROM stg_epidemiology_raw
UNION ALL
SELECT 'stg_gdp_per_capita_raw' AS table_name, COUNT(*) AS n_rows FROM stg_gdp_per_capita_raw
UNION ALL
SELECT 'stg_gdp_growth_annual_raw' AS table_name, COUNT(*) AS n_rows FROM stg_gdp_growth_annual_raw
UNION ALL
SELECT 'stg_gdp_current_usd_raw' AS table_name, COUNT(*) AS n_rows FROM stg_gdp_current_usd_raw;

/* ---------- Muestras ---------- */
SELECT * FROM stg_government_response_raw LIMIT 10;
SELECT * FROM stg_epidemiology_raw LIMIT 10;
SELECT * FROM stg_gdp_per_capita_raw LIMIT 10;
SELECT * FROM stg_gdp_growth_annual_raw LIMIT 10;
SELECT * FROM stg_gdp_current_usd_raw LIMIT 10;

/* ---------- Checks de parseabilidad ---------- */
SELECT
    SUM(CASE WHEN STR_TO_DATE(date, '%d-%m-%Y') IS NULL THEN 1 ELSE 0 END) AS bad_metric_date,
    SUM(CASE WHEN countrycode NOT REGEXP '^[A-Z]{3}$' THEN 1 ELSE 0 END) AS bad_metric_cc,
    SUM(CASE WHEN c1_school_closing NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_sc,
    SUM(CASE WHEN c2_workplace_closing NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_wc,   
    SUM(CASE WHEN c3_cancel_public_events NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_cpe,
    SUM(CASE WHEN c4_restrictions_on_gatherings NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_rg,
    SUM(CASE WHEN c5_close_public_transport NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_cpt,
    SUM(CASE WHEN c6_stay_at_home_requirements NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_sahr,
    SUM(CASE WHEN c7_restrictions_on_internal_movement NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_rim,   
    SUM(CASE WHEN c8_international_travel_controls NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_itc,
    SUM(CASE WHEN e1_income_support NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_is,
    SUM(CASE WHEN e2_debtcontract_relief NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_dr,
    SUM(CASE WHEN e3_fiscal_measures NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_fm,
    SUM(CASE WHEN e4_international_support NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_ins,   
    SUM(CASE WHEN h1_public_information_campaigns NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_pic,
    SUM(CASE WHEN h2_testing_policy NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_tp,
    SUM(CASE WHEN h3_contact_tracing NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_ct,
    SUM(CASE WHEN h4_emergency_investment_in_healthcare NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_ieh,
    SUM(CASE WHEN h5_investment_in_vaccines NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_iv
FROM stg_government_response_raw;


SELECT
    SUM(CASE WHEN STR_TO_DATE(date, '%d-%m-%Y') IS NULL THEN 1 ELSE 0 END) AS bad_metric_date,
    SUM(CASE WHEN country NOT REGEXP '^[\\p{L} \\-\\'']+$' THEN 1 ELSE 0 END) AS bad_metric_country,
    SUM(CASE WHEN countrycode NOT REGEXP '^[A-Z]{3}$' THEN 1 ELSE 0 END) AS bad_metric_cc,
    SUM(CASE WHEN tested NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_tested,
    SUM(CASE WHEN confirmed NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_confirmed,
    SUM(CASE WHEN dead NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_dead
FROM stg_epidemiology_raw;

 
SELECT
    SUM(CASE WHEN `Country Name` NOT REGEXP '^[\\p{L} \\-\\'']+$' THEN 1 ELSE 0 END) AS bad_metric_country,
    SUM(CASE WHEN `Country Code` NOT REGEXP '^[A-Z]{3}$' THEN 1 ELSE 0 END) AS bad_metric_cc,
    SUM(CASE WHEN `Indicator Name` NOT REGEXP '^[A-Za-z0-9 ()$%/,.-]+$' THEN 1 ELSE 0 END) AS bad_metric_in,
    SUM(CASE WHEN `Indicator Code` NOT REGEXP '^[A-Za-z0-9 ()$%/,.-]+$' THEN 1 ELSE 0 END) AS bad_metric_ic,
    SUM(CASE WHEN `1960` NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_1960
FROM stg_gdp_per_capita_raw;


SELECT
    SUM(CASE WHEN `Country Name` NOT REGEXP '^[\\p{L} \\-\\'']+$' THEN 1 ELSE 0 END) AS bad_metric_country,
    SUM(CASE WHEN `Country Code` NOT REGEXP '^[A-Z]{3}$' THEN 1 ELSE 0 END) AS bad_metric_cc,
    SUM(CASE WHEN `Indicator Name` NOT REGEXP '^[A-Za-z0-9 ()$%/,.-]+$' THEN 1 ELSE 0 END) AS bad_metric_in,
    SUM(CASE WHEN `Indicator Code` NOT REGEXP '^[A-Za-z0-9 ()$%/,.-]+$' THEN 1 ELSE 0 END) AS bad_metric_ic,
    SUM(CASE WHEN `1960` NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_1960
FROM stg_gdp_growth_annual_raw;


SELECT
    SUM(CASE WHEN `Country Name` NOT REGEXP '^[\\p{L} \\-\\'']+$' THEN 1 ELSE 0 END) AS bad_metric_country,
    SUM(CASE WHEN `Country Code` NOT REGEXP '^[A-Z]{3}$' THEN 1 ELSE 0 END) AS bad_metric_cc,
    SUM(CASE WHEN `Indicator Name` NOT REGEXP '^[A-Za-z0-9 ()$%/,.-]+$' THEN 1 ELSE 0 END) AS bad_metric_in,
    SUM(CASE WHEN `Indicator Code` NOT REGEXP '^[A-Za-z0-9 ()$%/,.-]+$' THEN 1 ELSE 0 END) AS bad_metric_ic,
    SUM(CASE WHEN `1960` NOT REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN 1 ELSE 0 END) AS bad_metric_1960
FROM stg_gdp_current_usd_raw;

-- SELECT DISTINCT(`Country Name`) FROM stg_gdp_current_usd_raw WHERE `Country Name` NOT REGEXP '^[\\p{L} \\-\\'']+$';
