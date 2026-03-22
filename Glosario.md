# 📖 Glosario de Términos y Campos

## 🏛️ 1. Government Response (Políticas COVID)

Los prefijos indican el tipo de medida:

* **C = Containment (Contención)**
* **E = Economic (Económico)**
* **H = Health (Salud)**

---

### 🔒 Medidas de Contención (C)

| Campo                                    | Descripción                             |
| ---------------------------------------- | --------------------------------------- |
| **c1_school_closing**                    | Cierre de escuelas                      |
| **c2_workplace_closing**                 | Cierre de lugares de trabajo            |
| **c3_cancel_public_events**              | Cancelación de eventos públicos         |
| **c4_restrictions_on_gatherings**        | Restricciones en reuniones              |
| **c5_close_public_transport**            | Cierre de transporte público            |
| **c6_stay_at_home_requirements**         | Confinamiento (quedarse en casa)        |
| **c7_restrictions_on_internal_movement** | Restricciones de movilidad interna      |
| **c8_international_travel_controls**     | Restricciones de viajes internacionales |

👉 Valores más altos = medidas más estrictas


📊 Niveles de medidas de contención COVID:

| Nivel | Descripción breve | Medidas típicas                                                                         |
| ----- | ----------------- | --------------------------------------------------------------------------------------- |
| 0     | Sin restricciones | Vida normal, sin limitaciones específicas                                               |
| 1     | Riesgo bajo       | Recomendaciones básicas (mascarilla en interiores, higiene, distancia)                  |
| 2     | Riesgo medio      | Limitación de aforos, horarios reducidos, restricciones en reuniones                    |
| 3     | Riesgo alto       | Cierre parcial de hostelería, movilidad limitada, restricciones más estrictas           |
| 4     | Riesgo muy alto   | Confinamientos, cierre de actividades no esenciales, fuertes restricciones de movilidad |


---

### 💰 Medidas Económicas (E)

| Campo                        | Descripción                          |
| ---------------------------- | ------------------------------------ |
| **e1_income_support**        | Ayudas directas a ciudadanos         |
| **e2_debtcontract_relief**   | Alivio de deudas                     |
| **e3_fiscal_measures**       | Gasto público (estímulos económicos) |
| **e4_international_support** | Ayuda internacional recibida         |

---

### 🏥 Medidas Sanitarias (H)

| Campo                                     | Descripción           |
| ----------------------------------------- | --------------------- |
| **h1_public_information_campaigns**       | Campañas informativas |
| **h2_testing_policy**                     | Política de testeo    |
| **h3_contact_tracing**                    | Rastreo de contactos  |
| **h4_emergency_investment_in_healthcare** | Inversión en sanidad  |
| **h5_investment_in_vaccines**             | Inversión en vacunas  |

---

## 🦠 2. Epidemiology (COVID)

| Campo                | Descripción                |
| -------------------- | -------------------------- |
| **tested**           | Número de tests realizados |
| **confirmed**        | Casos confirmados          |
| **dead**             | Fallecimientos             |
| **hospitalised**     | Hospitalizados             |
| **hospitalised_icu** | UCI                        |
| **quarantined**      | Personas en cuarentena     |

---

## 💵 3. Indicadores Económicos (GDP)

| Indicador                     | Explicación sencilla                                  |
| ----------------------------- | ----------------------------------------------------- |
| **GDP (current US$)**         | Tamaño total de la economía de un país                |
| **GDP growth (%)**            | Qué tan rápido crece o decrece la economía            |
| **GDP per capita**            | PIB dividido por población (nivel de vida aproximado) |
| **GDP per capita growth (%)** | Cómo mejora o empeora el nivel de vida                |

💡 Códigos:

| Indicador                        | Código            | Desglose del código                                                                                                               |
| -------------------------------- | ----------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| GDP (current US$)                | NY.GDP.MKTP.CD    | **NY**: Economía nacional · **GDP**: Producto Interno Bruto · **MKTP**: Precio de mercado · **CD**: dólares actuales              |
| GDP growth (annual %)            | NY.GDP.MKTP.KD.ZG | **NY**: Economía nacional · **GDP**: PIB · **MKTP**: Precio de mercado · **KD**: dólares constantes · **ZG**: tasa de crecimiento |
| GDP per capita growth (annual %) | NY.GDP.PCAP.KD.ZG | **NY**: Economía nacional · **GDP**: PIB · **PCAP**: per cápita · **KD**: dólares constantes · **ZG**: tasa de crecimiento        |


🧠 Cómo interpretar los códigos

Estos códigos siguen el estándar del Banco Mundial, donde:

NY → Área temática (National Accounts / cuentas nacionales)

GDP → Indicador principal (Producto Interno Bruto)

MKTP / PCAP → Tipo de medida

CD / KD / ZG → Unidad o transformación:

CD = Current Dollars (valores actuales)
KD = Constant Dollars (ajustado por inflación)
ZG = Growth (crecimiento porcentual)

---

## 🧠 4. Conceptos clave (explicados simple)

### 📊 PIB (GDP)

Es el **valor total de todo lo que produce un país** en un año. GDP = Gross Domestic Product

👉 Ejemplo:

* Si un país produce más → su economía crece

---

### 📉 Crecimiento económico

Indica si la economía:

* 📈 Crece (positivo)
* 📉 Se contrae (negativo)

---

### 👤 PIB per cápita

PIB dividido entre habitantes.

👉 Sirve para estimar:

* Nivel de riqueza promedio

---

### 🦠 Impacto COVID

Se analiza comparando:

* **pre_covid** → antes de 2020
* **post_covid** → desde 2020

---

### 🔄 Variación porcentual (% change)

Mide cuánto cambia algo respecto al pasado.

👉 Ejemplo:

* PIB pasa de 100 → 110
* Variación = **+10%**

---

## 🔍 5. Cómo interpretar el análisis

* Más restricciones (**C altas**)
  → pueden frenar la economía a corto plazo

* Más gasto público (**E3 alto**)
  → puede ayudar a la recuperación

* Mejores políticas sanitarias (**H**)
  → reducen impacto sanitario

---

## 📌 Resumen rápido

* **C** → restricciones
* **E** → ayudas económicas
* **H** → salud pública
* **GDP** → tamaño de la economía
* **Growth** → velocidad de crecimiento

---
