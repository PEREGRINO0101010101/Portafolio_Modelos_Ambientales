---
title: "07_Series_Tiempo_BSTS.R"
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

\# 1. Inicialización de librerías para series de tiempo y modelos bayesianos

```{r}
library(CausalImpact)
library(zoo)
library(dplyr)
library(tidyverse)
```

\# 2. Carga y formateo cronológico del dataset de calidad de agua

```{r}
datos <- read.csv("BKB_WaterQualityData_2020084 (1).csv", stringsAsFactors = FALSE)
datos$Read_Date <- as.Date(datos$Read_Date, format = "%m/%d/%Y")
```

\# 3. Filtrado de datos enfocado en la estación "Bay" y selección de variables clave

```{r}
bay <- datos %>% 
  filter(Site_Id == "Bay") %>% 
  select(Read_Date, 
         oxigeno = "Dissolved.Oxygen..mg.L.", 
         temp_agua = "Water.Temp...C.", 
         pH = "pH..standard.units.", 
         salinidad = "Salinity..ppt.",
         secchi = "Secchi.Depth..m.")
```

\# 4. Limpieza del dataframe: Conversión estricta a numérico y remoción de valores nulos

```{r}
bay <- bay %>% 
  mutate(across(-Read_Date, as.numeric)) %>% 
  arrange(Read_Date) %>% 
  drop_na()
```

\# 5. Configuración de ventanas de tiempo (Pre e Intervención Causal)
# Definimos los rangos temporales para estructurar el antes y el después de un hito ambiental

```{r}
fecha_intervencion <- as.Date("2016-01-01")
pre_period <- c(min(bay$Read_Date), fecha_intervencion - 1)
post_period <- c(fecha_intervencion, max(bay$Read_Date))
```

\# 6. Construcción del Objeto Temporal Indexado de tipo Zoo

```{r}
y <- zoo(bay$oxigeno, bay$Read_Date) # Variable Respuesta en el tiempo
predictores <- bay[, c("temp_agua", "pH", "salinidad", "secchi")]
X <- zoo(predictores, bay$Read_Date) # Covariables de control
datos_zoo <- cbind(y, X)
```

\# 7. Ejecución del modelo de Series de Tiempo Estructurales Bayesianas (BSTS)

```{r}
impacto <- CausalImpact(datos_zoo, pre.period = pre_period, post.period = post_period)
```

\# 8. Reportes estadísticos y gráficos del análisis

```{r}
summary(impacto)
summary(impacto, "report")
plot(impacto)
```

\# INTERPRETACIÓN DE PASOS CLAVE:
# - zoo(): Convierte los vectores planos en series temporales ordenadas cronológicamente,
# requisito indispensable para modelos dinámicos.
# - CausalImpact(): Construye un modelo de espacio de estados bayesiano (BSTS) sobre
# el periodo previo para predecir cuál habría sido el comportamiento contrapáctico
# del Oxígeno Disuelto en ausencia de intervenciones, permitiendo aislar efectos causales.
