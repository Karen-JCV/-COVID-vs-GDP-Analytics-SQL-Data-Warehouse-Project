USE covidGDP_project_sql;

-- FUNCTION

DELIMITER $$
DROP FUNCTION IF EXISTS fn_pct_change$$
CREATE FUNCTION fn_pct_change(p_old DECIMAL(18,4), p_new DECIMAL(18,4))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    IF p_old IS NULL OR p_old = 0 THEN
        RETURN NULL;
    END IF;
    RETURN ROUND(100 * (p_new - p_old) / p_old, 2);
END$$
DELIMITER ;

-- Utilizando fn_pct_change

CREATE OR REPLACE VIEW vw_gdp_variation2 AS
SELECT
    country_region,
    ROUND(AVG(CASE WHEN covid_period = 'pre_covid' THEN gdp_value END), 2) AS avg_pre_covid,
    ROUND(AVG(CASE WHEN covid_period = 'post_covid' THEN gdp_value END), 2) AS avg_post_covid,
    fn_pct_change(
        AVG(CASE WHEN covid_period = 'pre_covid' THEN gdp_value END),
        AVG(CASE WHEN covid_period = 'post_covid' THEN gdp_value END)
    ) AS pct_change
FROM vw_gdp_enriched
WHERE indicator_name = 'GDP (current US$)'
GROUP BY country_region
ORDER BY pct_change;

SELECT * FROM vw_gdp_variation2;

-- PROCEDURE

-- Crear tabla 'agg_country_gdp_summary'

CREATE TABLE IF NOT EXISTS agg_country_gdp_summary (
    country_region VARCHAR(100) NOT NULL,
	avg_pre_covid DECIMAL(18,2),
    avg_post_covid DECIMAL(18,2),
    pct_change DECIMAL(10,2),
	n_years_pre INT,
    n_years_post INT,
	last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP 
        ON UPDATE CURRENT_TIMESTAMP,
	PRIMARY KEY (country_region)
);

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_refresh_gdp_summary$$
CREATE PROCEDURE sp_refresh_gdp_summary()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error en refresh GDP summary';
    END;

    START TRANSACTION;

    DELETE FROM agg_country_gdp_summary;

    INSERT INTO agg_country_gdp_summary (
        country_region,
        avg_pre_covid,
        avg_post_covid,
        pct_change,
        n_years_pre,
        n_years_post
    )
    SELECT
        country_region,
        AVG(CASE WHEN covid_period='pre_covid' THEN gdp_value END),
        AVG(CASE WHEN covid_period='post_covid' THEN gdp_value END),
        fn_pct_change(
            AVG(CASE WHEN covid_period='pre_covid' THEN gdp_value END),
            AVG(CASE WHEN covid_period='post_covid' THEN gdp_value END)
        ),
        COUNT(CASE WHEN covid_period='pre_covid' THEN 1 END),
        COUNT(CASE WHEN covid_period='post_covid' THEN 1 END)
    FROM vw_gdp_enriched
    WHERE indicator_name = 'GDP (current US$)'
    GROUP BY country_region;

    COMMIT;

END$$

DELIMITER ;

CALL sp_refresh_gdp_summary();

SELECT * FROM agg_country_gdp_summary;

-- TRIGGER

DELIMITER $$

DROP TRIGGER IF EXISTS trg_gdp_validate$$
CREATE TRIGGER trg_gdp_validate
BEFORE INSERT ON fct_gdp
FOR EACH ROW
BEGIN
    IF NEW.gdp_year < 1960 OR NEW.gdp_year > 2030 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'gdp_year fuera de rango';
    END IF;
END$$

DELIMITER ;

-- Prueba del trigger

INSERT INTO fct_gdp (fact_id, country_code, indicator_id, gdp_year, gdp_value)
VALUES (1, 'ESP', 1, 2034, -500);