USE covidGDP_project_sql;

DELETE FROM stg_gdp_current_usd_raw
WHERE `Country Name` IN (
    -- Agregados geográficos y regionales
    'Africa Eastern and Southern', 'Africa Western and Central', 'Arab World', 
    'Caribbean small states', 'Central Europe and the Baltics', 'East Asia & Pacific', 
    'East Asia & Pacific (excluding high income)', 'East Asia & Pacific (IDA & IBRD countries)', 
    'Euro area', 'Europe & Central Asia', 'Europe & Central Asia (excluding high income)', 
    'Europe & Central Asia (IDA & IBRD countries)', 'European Union', 'Latin America & Caribbean', 
    'Latin America & Caribbean (excluding high income)', 'Latin America & the Caribbean (IDA & IBRD countries)', 
    'Middle East & North Africa', 'Middle East, North Africa, Afghanistan & Pakistan', 
    'Middle East, North Africa, Afghanistan & Pakistan (excluding high income)', 
    'Middle East, North Africa, Afghanistan & Pakistan (IDA & IBRD)', 'North America', 
    'South Asia', 'South Asia (IDA & IBRD)', 'Sub-Saharan Africa', 
    'Sub-Saharan Africa (excluding high income)', 'Sub-Saharan Africa (IDA & IBRD countries)', 
    'World', 'Pacific island small states', 'Small states', 'Other small states',
    -- Categorías económicas y de ingresos
    'High income', 'Low & middle income', 'Low income', 'Lower middle income', 
    'Middle income', 'Upper middle income', 'Heavily indebted poor countries (HIPC)', 
    'Least developed countries: UN classification', 'OECD members',
    -- Categorías institucionales (IBRD/IDA)
    'IBRD only', 'IDA & IBRD total', 'IDA blend', 'IDA only', 'IDA total', 
    'Fragile and conflict affected situations', 'Not classified',
    -- Categorías demográficas
    'Early-demographic dividend', 'Late-demographic dividend', 
    'Post-demographic dividend', 'Pre-demographic dividend'
);


SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE dim_country;
TRUNCATE TABLE dim_indicator;
TRUNCATE TABLE fct_gdp;
TRUNCATE TABLE fact_epidemiology;
TRUNCATE TABLE fact_government_response;
SET FOREIGN_KEY_CHECKS = 1;


/* ---------- Dimensiones ---------- */
INSERT INTO dim_country (country, country_code)
SELECT DISTINCT
    NULLIF(TRIM(`Country Name`), '') AS country,
    NULLIF(TRIM(`Country Code`), '') AS country_code
FROM stg_gdp_current_usd_raw
ORDER BY country;

-- SELECT * FROM dim_country;

INSERT INTO dim_indicator (indicator_name, indicator_code)
SELECT DISTINCT
    NULLIF(TRIM(`Indicator Name`), '') AS indicator_name,
    NULLIF(TRIM(`Indicator Code`), '') AS indicator_code
FROM stg_gdp_current_usd_raw;

INSERT INTO dim_indicator (indicator_name, indicator_code)
SELECT DISTINCT
    NULLIF(TRIM(`Indicator Name`), '') AS indicator_name,
    NULLIF(TRIM(`Indicator Code`), '') AS indicator_code
FROM stg_gdp_growth_annual_raw;

INSERT INTO dim_indicator (indicator_name, indicator_code)
SELECT DISTINCT
    NULLIF(TRIM(`Indicator Name`), '') AS indicator_name,
    NULLIF(TRIM(`Indicator Code`), '') AS indicator_code
FROM stg_gdp_per_capita_raw;

-- SELECT * FROM dim_indicator;

/* ---------- Fact ---------- */
INSERT INTO fact_epidemiology (
    covid_date,
    country_code,
    tested,
    confirmed,
    dead
)
SELECT
    STR_TO_DATE(TRIM(r.date), '%d-%m-%Y') AS covid_date,
    UPPER(TRIM(r.countrycode)) AS country_code,
    CAST(TRIM(NULLIF(r.tested, '')) AS UNSIGNED) AS tested,
    CAST(TRIM(NULLIF(r.confirmed, '')) AS UNSIGNED) AS confirmed,
    CAST(TRIM(NULLIF(r.dead, '')) AS UNSIGNED) AS dead
FROM stg_epidemiology_raw r
JOIN dim_country dc
    ON dc.country_code = UPPER(TRIM(r.countrycode))
WHERE TRIM(r.countrycode) <> ''
  AND STR_TO_DATE(TRIM(r.date), '%d-%m-%Y') IS NOT NULL
  AND (TRIM(r.tested) REGEXP '^[0-9]+$' OR TRIM(r.tested) = '')
  AND (TRIM(r.confirmed) REGEXP '^[0-9]+$' OR TRIM(r.confirmed) = '')
  AND (TRIM(r.dead) REGEXP '^[0-9]+$' OR TRIM(r.dead) = '');

-- SELECT COUNT(*) AS n_facts FROM fact_epidemiology;

INSERT IGNORE INTO fact_government_response (
    covid_date,
    country_code,
    c1_school_closing,
    c2_workplace_closing,
    c3_cancel_public_events,
    c4_restrictions_on_gatherings,
    c5_close_public_transport,
    c6_stay_at_home_requirements,
    c7_restrictions_on_internal_movement,
    c8_international_travel_controls,
    e1_income_support,
    e2_debtcontract_relief,
    e3_fiscal_measures,
    e4_international_support,
    h1_public_information_campaigns,
    h2_testing_policy,
    h3_contact_tracing,
    h4_emergency_investment_in_healthcare,
    h5_investment_in_vaccines
)
SELECT
    STR_TO_DATE(TRIM(r.date), '%d-%m-%Y') AS covid_date,
    UPPER(TRIM(r.countrycode)) AS country_code,
    CAST(CAST(NULLIF(TRIM(r.c1_school_closing), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.c2_workplace_closing), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.c3_cancel_public_events), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.c4_restrictions_on_gatherings), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.c5_close_public_transport), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.c6_stay_at_home_requirements), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.c7_restrictions_on_internal_movement), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.c8_international_travel_controls), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.e1_income_support), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.e2_debtcontract_relief), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.e3_fiscal_measures), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.e4_international_support), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.h1_public_information_campaigns), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.h2_testing_policy), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.h3_contact_tracing), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.h4_emergency_investment_in_healthcare), '') AS DOUBLE) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(r.h5_investment_in_vaccines), '') AS DOUBLE) AS UNSIGNED)
FROM stg_government_response_raw r
JOIN dim_country dc
    ON dc.country_code = UPPER(TRIM(r.countrycode))
WHERE TRIM(r.countrycode) <> ''
  AND STR_TO_DATE(TRIM(r.date), '%d-%m-%Y') IS NOT NULL;

-- SELECT COUNT(*) AS n_facts FROM fact_government_response;

CREATE TABLE stg_gdp_long AS
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2000 AS gdp_year,
    NULLIF(r.`2000`, '') AS gdp_value
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2001,
    NULLIF(r.`2001`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2002,
    NULLIF(r.`2002`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2003,
    NULLIF(r.`2003`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2004,
    NULLIF(r.`2004`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2005,
    NULLIF(r.`2005`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2006,
    NULLIF(r.`2006`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2007,
    NULLIF(r.`2007`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2008,
    NULLIF(r.`2008`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2009,
    NULLIF(r.`2009`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2010,
    NULLIF(r.`2010`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2011,
    NULLIF(r.`2011`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2012,
    NULLIF(r.`2012`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2013,
    NULLIF(r.`2013`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2014,
    NULLIF(r.`2014`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2015,
    NULLIF(r.`2015`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2016,
    NULLIF(r.`2016`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2017,
    NULLIF(r.`2017`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2018,
    NULLIF(r.`2018`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2019,
    NULLIF(r.`2019`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2020,
    NULLIF(r.`2020`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2021,
    NULLIF(r.`2021`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2022,
    NULLIF(r.`2022`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2023,
    NULLIF(r.`2023`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2024,
    NULLIF(r.`2024`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    r.`Country Name`,
    r.`Country Code`,
    r.`Indicator Name`,
    r.`Indicator Code`,
    2025,
    NULLIF(r.`2025`, '')
FROM stg_gdp_current_usd_raw r
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2000,
    NULLIF(rg.`2000`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2001,
    NULLIF(rg.`2001`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2002,
    NULLIF(rg.`2002`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2003,
    NULLIF(rg.`2003`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2004,
    NULLIF(rg.`2004`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2005,
    NULLIF(rg.`2005`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2006,
    NULLIF(rg.`2006`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2007,
    NULLIF(rg.`2007`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2008,
    NULLIF(rg.`2008`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2009,
    NULLIF(rg.`2009`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2010,
    NULLIF(rg.`2010`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2011,
    NULLIF(rg.`2011`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2012,
    NULLIF(rg.`2012`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2013,
    NULLIF(rg.`2013`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2014,
    NULLIF(rg.`2014`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2015,
    NULLIF(rg.`2015`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2016,
    NULLIF(rg.`2016`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2017,
    NULLIF(rg.`2017`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2018,
    NULLIF(rg.`2018`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2019,
    NULLIF(rg.`2019`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2020,
    NULLIF(rg.`2020`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2021,
    NULLIF(rg.`2021`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2022,
    NULLIF(rg.`2022`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2023,
    NULLIF(rg.`2023`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2024,
    NULLIF(rg.`2024`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rg.`Country Name`,
    rg.`Country Code`,
    rg.`Indicator Name`,
    rg.`Indicator Code`,
    2025,
    NULLIF(rg.`2025`, '')
FROM stg_gdp_growth_annual_raw rg
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2000,
    NULLIF(rp.`2000`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2001,
    NULLIF(rp.`2001`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2002,
    NULLIF(rp.`2002`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2003,
    NULLIF(rp.`2003`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2004,
    NULLIF(rp.`2004`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2005,
    NULLIF(rp.`2005`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2006,
    NULLIF(rp.`2006`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2007,
    NULLIF(rp.`2007`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2008,
    NULLIF(rp.`2008`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2009,
    NULLIF(rp.`2009`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2010,
    NULLIF(rp.`2010`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2011,
    NULLIF(rp.`2011`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2012,
    NULLIF(rp.`2012`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2013,
    NULLIF(rp.`2013`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2014,
    NULLIF(rp.`2014`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2015,
    NULLIF(rp.`2015`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2016,
    NULLIF(rp.`2016`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2017,
    NULLIF(rp.`2017`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2018,
    NULLIF(rp.`2018`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2019,
    NULLIF(rp.`2019`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2020,
    NULLIF(rp.`2020`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2021,
    NULLIF(rp.`2021`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2022,
    NULLIF(rp.`2022`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2023,
    NULLIF(rp.`2023`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2024,
    NULLIF(rp.`2024`, '')
FROM stg_gdp_per_capita_raw rp
UNION ALL
SELECT 
    rp.`Country Name`,
    rp.`Country Code`,
    rp.`Indicator Name`,
    rp.`Indicator Code`,
    2025,
    NULLIF(rp.`2025`, '')
FROM stg_gdp_per_capita_raw rp;

SELECT COUNT(*), `Indicator Name`, `Indicator Code` FROM stg_gdp_long fg GROUP BY `Indicator Name`, `Indicator Code`;

INSERT INTO fct_gdp (country_code, indicator_id, gdp_year, gdp_value)
SELECT
    UPPER(TRIM(r.`Country Code`)) AS country_code,
    i.indicator_id,
    CAST(r.gdp_year AS UNSIGNED) AS gdp_year,
    CAST(
        CAST(NULLIF(TRIM(r.gdp_value), '') AS DOUBLE)
        AS DECIMAL(32,14)
    ) AS gdp_value
FROM stg_gdp_long r
JOIN dim_indicator i
    ON i.indicator_code = TRIM(r.`Indicator Code`)
JOIN dim_country c 
    ON UPPER(TRIM(r.`Country Code`)) = c.country_code
WHERE r.gdp_value IS NOT NULL;

SELECT COUNT(*) AS n_facts FROM fct_gdp;
SELECT * FROM fct_gdp WHERE gdp_value < 0 LIMIT 3;