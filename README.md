# 📊 COVID vs GDP Analytics — SQL Data Warehouse Project

## 📌 Overview

Este proyecto implementa un **Data Warehouse en SQL** diseñado para analizar el impacto de la pandemia de COVID-19 en indicadores económicos globales, especialmente el **PIB (GDP)**.

Se construye una arquitectura completa tipo **ELT (Extract, Load, Transform)** con:

* Capa **Staging (raw data)**
* Capa **Core (modelo dimensional limpio)**
* **Transformaciones y limpieza**
* **Vistas semánticas**
* **Consultas analíticas avanzadas**
* Objetos avanzados: **Function, Stored Procedure y Trigger**

---

## 🏗️ Arquitectura del Proyecto

```
STAGING (raw) → CORE (dim/fact) → SEMANTIC LAYER (views) → ANALYTICS
```

---

## 🧩 1. Staging Layer (Raw Data)

Tablas diseñadas para ingestión de datos en formato **texto sin transformar**:

* `stg_government_response_raw`
* `stg_epidemiology_raw`
* `stg_gdp_per_capita_raw`
* `stg_gdp_growth_annual_raw`
* `stg_gdp_current_usd_raw`

### 🔹 Características

* Datos en bruto (VARCHAR / TEXT)
* Sin validación estricta
* Columnas de auditoría:

  * `source_file`
  * `ingested_at`

### 🔹 Validaciones iniciales

Se aplican checks de calidad:

* Formato de fechas (`STR_TO_DATE`)
* Códigos de país (`REGEXP`)
* Validación numérica

---

## 🧱 2. Core Layer (Modelo Dimensional)

### 📌 Dimensiones

#### `dim_country`

* Catálogo único de países
* Clave: `country_code`

#### `dim_indicator`

* Catálogo de indicadores económicos
* Ejemplo:

  * GDP (current US$)
  * GDP growth (%)
  * GDP per capita growth (%)

---

### 📌 Tablas de hechos

#### `fct_gdp`

* Métricas económicas por país/año
* Granularidad: **country + year + indicator**

#### `fact_epidemiology`

* Datos COVID:

  * casos confirmados
  * fallecimientos
  * tests

#### `fact_government_response`

* Políticas públicas:

  * confinamientos
  * restricciones
  * ayudas económicas

---

## 🧹 3. Limpieza y Transformación

### 🔹 Procesos clave

* Eliminación de agregados regionales (ej: *World*, *EU*)
* Normalización:

  * `TRIM`, `UPPER`
* Casting de tipos:

  * `VARCHAR → INT / DECIMAL`
* Validación con `REGEXP`
* Uso de `NULLIF` para valores vacíos

### 🔹 Transformación importante

Conversión de formato **wide → long**:

Tabla generada:

* `stg_gdp_long`

Permite:

* Modelado analítico eficiente
* Inserción en `fct_gdp`

---

## 📊 4. Semantic Layer (Views)

### 🔹 Vista base enriquecida

#### `vw_gdp_enriched`

* Añade:

  * nombre país
  * indicador
  * periodo COVID:

    * `pre_covid`
    * `post_covid`

---

### 🔹 KPIs Globales

* `vw_global_gdp_kpi`
* `vw_global_gdp_growth_kpi`
* `vw_global_gdp_percapita_growth_kpi`

📌 Nota:

> Los indicadores de crecimiento (%) no son agregables como valores absolutos.

---

### 🔹 Análisis por país

* `vw_country_gdp_covid_comparison`
* `vw_country_growth_covid_comparison`
* `vw_country_percapita_covid_comparison`

---

### 🔹 Impacto del COVID

#### `vw_gdp_variation`

* Comparación:

  * promedio pre vs post COVID
  * % cambio

---

### 🔹 Cruces analíticos

#### `vw_gdp_vs_covid`

* GDP vs:

  * casos
  * muertes

#### `vw_gdp_vs_policy`

* GDP vs:

  * restricciones
  * políticas económicas

---

## 🔍 5. Consultas Analíticas Avanzadas

El proyecto incluye múltiples queries que responden preguntas clave:

### 📌 Ejemplos

* Evolución del PIB global
* Caída económica por país
* Recuperación post-COVID
* Ranking de economías
* Impacto de políticas públicas
* Diferencias entre crecimiento total y per cápita

---

## 🧠 6. Lógica Avanzada en SQL

### 🔹 Function

#### `fn_pct_change(old, new)`

Calcula variación porcentual:

```sql
fn_pct_change(p_old, p_new)
```

✔ Manejo de división por cero
✔ Reutilizable en vistas y procedimientos

---

### 🔹 Stored Procedure

#### `sp_refresh_gdp_summary`

* Refresca tabla agregada:

  * `agg_country_gdp_summary`
* Usa:

  * transacciones (`BEGIN / COMMIT`)
  * control de errores (`HANDLER`)
* Calcula:

  * medias pre/post COVID
  * % cambio
  * número de años analizados

---

### 🔹 Trigger

#### `trg_gdp_validate`

* Tipo: `BEFORE INSERT`
* Tabla: `fct_gdp`

✔ Valida:

* `gdp_year` dentro de rango (1960–2030)

✔ Evita inserciones inválidas:

```sql
IF NEW.gdp_year < 1960 OR NEW.gdp_year > 2030
```

---

## ⚙️ Ejecución del Proyecto

### 1. Crear base de datos

```sql
CREATE DATABASE covidGDP_project_sql;
```

### 2. Ejecutar scripts en orden:

1. Staging tables
2. Validaciones
3. Limpieza
4. Dimensiones
5. Facts
6. Views
7. Queries
8. Function / Procedure / Trigger

---

## 📈 Casos de Uso

* Análisis económico global post-pandemia
* Data storytelling (BI dashboards)
* Modelado dimensional (star schema)
* Práctica de SQL avanzado

---

## 🚀 Tecnologías

* SQL (MySQL compatible)
* Data Warehouse Design
* Window Functions
* Data Cleaning & Transformation

---

## 📌 Conclusiones

Este proyecto demuestra:

* Diseño completo de un **Data Warehouse**
* Integración de datos heterogéneos
* Aplicación de buenas prácticas analíticas
* Uso de SQL avanzado para análisis real

### Preguntas antes de iniciar el análisis y conclusiones



| **Antes del proyecto** (Preguntas)                                                        | **Después del proyecto** (Conclusiones)                                                                                            |
| ----------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| ¿Cómo impactaron las medidas de contención en la economía de cada país?                   | Restricciones estrictas (**C1, C2…**) protegieron la salud pero afectaron el PIB; hubo un trade-off entre economía y salud.        |
| ¿Las ayudas económicas y fiscales fueron efectivas para mitigar la caída económica?       | Las políticas económicas (**E1, E2…**) ayudaron a suavizar la caída del PIB y proteger el nivel de vida.                           |
| ¿Existe relación entre la rapidez de las medidas sanitarias y la gravedad de la pandemia? | Las políticas de salud (**H1, H2…**) tempranas redujeron casos graves y muertes, facilitando la recuperación económica más rápida. |
| —                                                                                         | El **timing** y la coordinación de medidas son clave: decisiones rápidas y basadas en datos generan mejores resultados.            |
| —                                                                                         | No hay una política universal: cada país necesita adaptar las medidas a su contexto social y económico.                            |


---

## 👤 Autor

Proyecto desarrollado como práctica avanzada de ingeniería de datos y analítica SQL.

## 📫 Conéctate conmigo

LinkedIn: https://www.linkedin.com/in/karen-camacho-verastegui/
Portafolio: https://github.com/karen-JCV/
---
