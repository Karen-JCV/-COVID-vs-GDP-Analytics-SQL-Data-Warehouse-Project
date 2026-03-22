USE covidGDP_project_sql;

-- Análisis económico con clasificación pre/post COVID

CREATE OR REPLACE VIEW vw_gdp_enriched AS
SELECT
    g.fact_id,
    g.country_code,
    dc.country AS country_region,
    g.indicator_id,
    di.indicator_name,
    g.gdp_year,
    ROUND(g.gdp_value, 2) AS gdp_value,
    CASE 
        WHEN g.gdp_year < 2020 THEN 'pre_covid'
        WHEN g.gdp_year >= 2020 THEN 'post_covid'
    END AS covid_period
FROM fct_gdp g
JOIN dim_country dc 
    ON dc.country_code = g.country_code
JOIN dim_indicator di 
    ON di.indicator_id = g.indicator_id;

SELECT * FROM vw_gdp_enriched LIMIT 10;
SELECT COUNT(*) FROM vw_gdp_enriched;

-- Evolución de KPI global por año, impacto en totales y promedios segmentados por indicador.
/*
 “Los indicadores de crecimiento (%) no son agregables como los valores absolutos de PIB, 
 por lo que se diseñaron vistas separadas para evitar distorsiones analíticas.”
 */

CREATE OR REPLACE VIEW vw_global_gdp_kpi AS
SELECT
    gdp_year,
    COUNT(DISTINCT country_code) AS n_countries,
    SUM(gdp_value) AS total_gdp,
    ROUND(AVG(gdp_value), 2) AS avg_gdp
FROM vw_gdp_enriched
WHERE indicator_name = 'GDP (current US$)'
GROUP BY gdp_year;

CREATE OR REPLACE VIEW vw_global_gdp_growth_kpi AS
SELECT
    gdp_year,
    COUNT(DISTINCT country_code) AS n_countries,
    ROUND(AVG(gdp_value), 2) AS avg_gdp_growth
FROM vw_gdp_enriched
WHERE indicator_name = 'GDP growth (annual %)'
GROUP BY gdp_year;

CREATE OR REPLACE VIEW vw_global_gdp_percapita_growth_kpi AS
SELECT
    gdp_year,
    COUNT(DISTINCT country_code) AS n_countries,
    ROUND(AVG(gdp_value), 2) AS avg_gdp_percapita_growth
FROM vw_gdp_enriched
WHERE indicator_name = 'GDP per capita growth (annual %)'
GROUP BY gdp_year;

SELECT * FROM vw_global_gdp_kpi;
SELECT * FROM vw_global_gdp_growth_kpi;
SELECT * FROM vw_global_gdp_percapita_growth_kpi;

-- KPI por país y período COVID (antes y después)
/*
 “Se evitaron agregaciones incorrectas separando los indicadores económicos según su naturaleza 
 (valores absolutos vs tasas de crecimiento), garantizando coherencia analítica en la comparación pre y post COVID.”
*/

CREATE OR REPLACE VIEW vw_country_gdp_covid_comparison AS
SELECT
    country_region,
    covid_period,
    COUNT(*) AS n_records,
    ROUND(AVG(gdp_value), 2) AS avg_gdp,
    SUM(gdp_value) AS total_gdp
FROM vw_gdp_enriched
WHERE indicator_name = 'GDP (current US$)'
GROUP BY country_region, covid_period
ORDER BY total_gdp DESC;

CREATE OR REPLACE VIEW vw_country_growth_covid_comparison AS
SELECT
    country_region,
    covid_period,
    COUNT(*) AS n_records,
    ROUND(AVG(gdp_value), 2) AS avg_gdp_growth
FROM vw_gdp_enriched
WHERE indicator_name = 'GDP growth (annual %)'
GROUP BY country_region, covid_period
ORDER BY avg_gdp_growth;

CREATE OR REPLACE VIEW vw_country_percapita_covid_comparison AS
SELECT
    country_region,
    covid_period,
    COUNT(*) AS n_records,
    ROUND(AVG(gdp_value), 2) AS avg_gdp_percapita_growth
FROM vw_gdp_enriched
WHERE indicator_name = 'GDP per capita growth (annual %)'
GROUP BY country_region, covid_period
ORDER BY avg_gdp_percapita_growth;

SELECT * FROM vw_country_gdp_covid_comparison LIMIT 10;
SELECT * FROM vw_country_growth_covid_comparison LIMIT 3;
SELECT * FROM vw_country_percapita_covid_comparison LIMIT 3;

-- Variación GDP pre vs post COVID, siendo el impacto directo del COVID en cada país, es decir, “qué países crecieron o cayeron tras el COVID”

CREATE OR REPLACE VIEW vw_gdp_variation AS
SELECT
    country_region,
    ROUND(AVG(CASE WHEN covid_period = 'pre_covid' THEN gdp_value END), 2) AS avg_pre_covid,
    ROUND(AVG(CASE WHEN covid_period = 'post_covid' THEN gdp_value END), 2) AS avg_post_covid,
    ROUND(
        100 * (
            AVG(CASE WHEN covid_period = 'post_covid' THEN gdp_value END) -
            AVG(CASE WHEN covid_period = 'pre_covid' THEN gdp_value END)
        ) / NULLIF(AVG(CASE WHEN covid_period = 'pre_covid' THEN gdp_value END), 0)
    , 2) AS pct_change
FROM vw_gdp_enriched
WHERE indicator_name = 'GDP (current US$)'
GROUP BY country_region
ORDER BY pct_change;

SELECT * FROM vw_gdp_variation LIMIT 10;

-- Vista combinada GDP + COVID, cruce de economía con epidemiología para analizar impacto sanitario vs económico para los años 2020, 2021, 2022
/*
 “Para evitar duplicidades en los datos epidemiológicos, se realizó una agregación previa por país y año antes 
 de su integración con los indicadores económicos.”
 */

CREATE OR REPLACE VIEW vw_gdp_vs_covid AS
SELECT
    country_region,
    gdp_year,
    gdp_value,
    total_confirmed,
    total_deaths
FROM (
    SELECT
        g.country_region,
        g.gdp_year,
        g.gdp_value,
        e.total_confirmed,
        e.total_deaths,
        ROW_NUMBER() OVER (
            PARTITION BY g.gdp_year
            ORDER BY g.gdp_value DESC
        ) AS rn
    FROM (
        SELECT
            country_code,
            country_region,
            gdp_year,
            gdp_value
        FROM vw_gdp_enriched
        WHERE indicator_name = 'GDP (current US$)'
    ) g
    LEFT JOIN (
        SELECT
            country_code,
            YEAR(covid_date) AS covid_year,
            SUM(confirmed) AS total_confirmed,
            SUM(dead) AS total_deaths
        FROM fact_epidemiology
        GROUP BY country_code, YEAR(covid_date)
    ) e
        ON g.country_code = e.country_code
        AND g.gdp_year = e.covid_year
    WHERE g.gdp_year IN (2020, 2021, 2022) AND total_deaths IS NOT NULL
) t
WHERE rn <= 3
ORDER BY gdp_year DESC, gdp_value DESC;

SELECT * FROM vw_gdp_vs_covid LIMIT 10;

-- Vista GDP + respuesta gubernamental para el análisis supuesto de: si políticas más estrictas → mayor impacto económico
/*
 “Se seleccionaron las tres principales economías por año mediante funciones de ventana, 
 integrando indicadores de políticas gubernamentales agregados para analizar su relación 
 con el desempeño económico durante la pandemia.”
 */

CREATE OR REPLACE VIEW vw_gdp_vs_policy AS
SELECT
    country_region,
    gdp_year,
    gdp_value,
    avg_school_closing,
    avg_lockdown,
    avg_fiscal_support
FROM (
    SELECT
        g.country_region,
        g.gdp_year,
        g.gdp_value,
        gr.avg_school_closing,
        gr.avg_lockdown,
        gr.avg_fiscal_support,
        ROW_NUMBER() OVER (
            PARTITION BY g.gdp_year
            ORDER BY g.gdp_value DESC
        ) AS rn
    FROM (
        SELECT
            country_code,
            country_region,
            gdp_year,
            gdp_value
        FROM vw_gdp_enriched
        WHERE indicator_name = 'GDP (current US$)'
    ) g
    LEFT JOIN (
        SELECT
            country_code,
            YEAR(covid_date) AS covid_year,
            AVG(c1_school_closing) AS avg_school_closing,
            AVG(c6_stay_at_home_requirements) AS avg_lockdown,
            AVG(e3_fiscal_measures) AS avg_fiscal_support
        FROM fact_government_response
        GROUP BY country_code, YEAR(covid_date)
    ) gr
        ON g.country_code = gr.country_code
        AND g.gdp_year = gr.covid_year
    WHERE g.gdp_year IN (2020, 2021, 2022)
    AND gr.avg_school_closing IS NOT NULL
    AND gr.avg_lockdown IS NOT NULL
    AND gr.avg_fiscal_support IS NOT NULL
) t
WHERE rn <= 3
ORDER BY gdp_year DESC, gdp_value DESC;

SELECT * FROM vw_gdp_vs_policy;