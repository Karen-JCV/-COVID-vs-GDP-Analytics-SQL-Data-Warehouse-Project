USE covidGDP_project_sql;

-- Q1: Evolución anual del PIB global (valores absolutos y promedio por país)
-- Objetivo: observar la tendencia global y el efecto de COVID en los valores absolutos y promedio.
SELECT 
    gdp_year,
    SUM(gdp_value) AS total_gdp,
    ROUND(AVG(gdp_value),2) AS avg_gdp,
    COUNT(DISTINCT country_code) AS n_countries
FROM vw_gdp_enriched
WHERE indicator_name = 'GDP (current US$)'
GROUP BY gdp_year
ORDER BY gdp_year;

-- Q2: Evolución anual del crecimiento (%) del PIB
-- Objetivo: identificar años de caída o aceleración en el crecimiento global en el siglo XXI.
SELECT *
FROM vw_global_gdp_growth_kpi
ORDER BY gdp_year;

-- Q3: Evolución del crecimiento per cápita (%)
-- Objetivo: mostrar cómo cambió el bienestar económico promedio por persona cuatro años antes y cuatro años después del COVID.
SELECT *
FROM vw_global_gdp_percapita_growth_kpi
WHERE gdp_year IN (2016, 2017, 2018, 2019, 2020, 2021, 2022, 2023, 2024)
ORDER BY gdp_year;

-- Q4: Top 10 países con mayor caída del PIB post-COVID (%)
-- Objetivo: identificar los países más afectados por la pandemia en términos económicos.
SELECT *
FROM vw_gdp_variation
ORDER BY pct_change ASC
LIMIT 10;

-- Q5: Top 10 países con mayor recuperación post-COVID (%)
-- Objetivo: identificar países que lograron recuperarse o incluso crecer pese a la pandemia.
SELECT *
FROM vw_gdp_variation
ORDER BY pct_change DESC
LIMIT 10;

-- Q6: Ranking de países según crecimiento post-COVID (valores absolutos)
-- Objetivo: analizar qué países lideraron en PIB real después de COVID.
WITH post_covid_rank AS (
    SELECT
        country_region,
        ROUND(AVG(CASE WHEN covid_period = 'post_covid' THEN gdp_value END),2) AS avg_post_covid,
        DENSE_RANK() OVER (
            ORDER BY AVG(CASE WHEN covid_period = 'post_covid' THEN gdp_value END) DESC
        ) AS rank_post
    FROM vw_gdp_enriched
    WHERE indicator_name = 'GDP (current US$)'
    GROUP BY country_region
)
SELECT *
FROM post_covid_rank
WHERE rank_post <= 10
ORDER BY rank_post;

-- Q7: Análisis de crecimiento vs políticas gubernamentales
-- Objetivo: evaluar relación entre medidas restrictivas y desempeño económico.
SELECT *
FROM vw_gdp_vs_policy
ORDER BY gdp_year DESC, gdp_value DESC;

-- Q8: Variación del crecimiento per cápita antes y después del COVID
-- Objetivo: medir impacto en términos de crecimiento económico por habitante.
SELECT 
    country_region,
    covid_period,
    n_records,
    avg_gdp_percapita_growth
FROM vw_country_percapita_covid_comparison
ORDER BY 
    country_region,
    CASE covid_period 
        WHEN 'pre_covid' THEN 1
        WHEN 'post_covid' THEN 2
    END;

-- Q9: Top 5 países con mayor diferencia entre crecimiento del PIB y crecimiento per cápita post-COVID
-- Objetivo: identificar países donde el PIB creció pero el beneficio per cápita fue menor (desigualdad o concentración económica)
WITH growth_diff AS (
    SELECT
        c.country_region,
        ROUND(MAX(CASE WHEN c.covid_period='post_covid' THEN c.avg_gdp END),2) AS avg_post_gdp,
        ROUND(MAX(p.avg_gdp_percapita_growth),2) AS post_percapita_growth,
        ROUND(
            MAX(CASE WHEN c.covid_period='post_covid' THEN c.avg_gdp END) - MAX(p.avg_gdp_percapita_growth),2
        ) AS diff_growth
    FROM vw_country_gdp_covid_comparison c
    JOIN vw_country_percapita_covid_comparison p
        ON c.country_region = p.country_region
    GROUP BY c.country_region
)
SELECT *
FROM growth_diff
ORDER BY diff_growth DESC
LIMIT 5;

-- Q10: Evolución de las 5 economías más grandes antes y después de COVID
-- Objetivo: observar cómo los gigantes económicos fueron afectados y cómo se recuperaron.
WITH top5_gdp AS (
    SELECT country_region
    FROM vw_country_gdp_covid_comparison
    WHERE covid_period='pre_covid'
    ORDER BY total_gdp DESC
    LIMIT 5
)
SELECT e.country_region, e.covid_period, ROUND(AVG(e.gdp_value),2) AS avg_gdp
FROM vw_gdp_enriched e
JOIN top5_gdp t
    ON e.country_region = t.country_region
WHERE indicator_name='GDP (current US$)'
GROUP BY e.country_region, e.covid_period
ORDER BY avg_gdp, country_region DESC;

-- Q11: Ranking regional por crecimiento post-COVID
-- Objetivo: identificar qué regiones globales se recuperaron mejor tras la pandemia.
WITH region_growth AS (
    SELECT
        SUBSTRING(country_region,1,14) AS region_code,  -- puedes ajustar según tu tabla de regiones
        ROUND(AVG(CASE WHEN covid_period='post_covid' THEN gdp_value END),2) AS avg_post_gdp
    FROM vw_gdp_enriched
    WHERE indicator_name='GDP (current US$)'
    GROUP BY region_code
)
SELECT *
FROM region_growth
ORDER BY avg_post_gdp DESC;