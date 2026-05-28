---
title: "02_Regresion_Poisson.R"
author: "David HO"
format: html
editor: visual
---

## Quarto

Quarto enables you to weave together content and executable code into a finished document. To learn more about Quarto see <https://quarto.org>.

## Running Code

When you click the **Render** button a document will be generated that includes both content and the output of embedded code. You can embed code like this:

```{r}
1 + 1
```

You can add options to executable code like this

```{r}
#| echo: false
2 * 2
```

The `echo: false` option disables the printing of code (only output is displayed).

\# 1. Carga de librerías esenciales para manipulación de datos y fechas

```{r}
library(tidyverse)
library(lubridate)
```

\# 2. Carga del set de datos reales de focos de calor/satélite
# El archivo debe estar guardado en tu directorio de trabajo actual

```{r}
fires <- read.csv("SUOMI_VIIRS_C2_Central_America_7d.csv", stringsAsFactors = FALSE)
```

\# 3. Preparación y extracción de componentes temporales
# Transformamos la columna de fecha a formato Date y extraemos mes y año.

```{r}
fires <- fires %>%
  mutate(acq_date = as.Date(acq_date),
         mes = month(acq_date),
         año = year(acq_date))
```

\# 4. Agrupación de datos para calcular la variable respuesta (Conteo de Incendios)
# Filtramos por niveles de confianza nominal y alto, calculamos los días transcurridos
# y agrupamos por día y periodo (día/noche) obteniendo el conteo total y el FRP promedio.

```{r}
conteo_diario <- fires %>%
  filter(confidence %in% c("nominal", "high")) %>%
  mutate(dia = as.numeric(acq_date - min(acq_date)) + 1) %>%
  group_by(dia, daynight) %>%
  summarise(
    n_incendios = n(),          # Variable Respuesta (Conteo discreto)
    frp_media = mean(frp),      # Predictor: Intensidad media del fuego
    .groups = "drop"
  )
```

\# Exportamos la base procesada a un nuevo archivo CSV de evidencia para el portafolio

```{r}
write.csv(conteo_diario, "conteo_diario_incendios.csv", row.names = FALSE)
```

\# 5. Ajuste del Modelo de Regresión de Poisson
# Usamos la función glm() con la familia poisson(link = "log") debido a que
# modelamos datos de conteos enteros no negativos.

```{r}
modelo_poisson <- glm(n_incendios ~ daynight + frp_media, 
                      family = poisson(link = "log"), 
                      data = conteo_diario)
```

\# 6. Despliegue de los resultados estadísticos del modelo

```{r}
summary(modelo_poisson)
```

\# INTERPRETACIÓN DE PASOS CLAVE:
# - poisson(link = "log"): Aplica un enlace logarítmico natural. Esto garantiza
# que las predicciones del número de incendios sean siempre valores positivos.
# - Coeficiente 'daynightN' (-0.9745): Al ser negativo y estadísticamente significativo
# (p-value \< 2e-16), demuestra que la tasa esperada de detección de incendios
# disminuye drásticamente durante la noche en comparación con el día.
# - Coeficiente 'frp_media' (-0.0303): Muestra la relación de la intensidad sobre el conteo.
