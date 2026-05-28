---
title: "03_Regresion_Logistica.R"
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

\# 1. Carga de la librería ecológica requerida
# Si no la tienes instalada, ejecuta: install.packages("vegan")

```{r}
library(vegan)
```

\# 2. Carga de los conjuntos de datos nativos de la clase

```{r}
data(varespec) # Matriz de comunidades vegetales y líquenes
data(varechem) # Matriz de propiedades químicas del suelo
```

\# Asignamos la matriz química a nuestra variable de trabajo principal.

```{r}
df <- varechem
```

\# Exportamos los datos de química del suelo a CSV para cumplir la evidencia de Git

```{r}
write.csv(df, "varechem_data.csv", row.names = FALSE)
```

\# 3. Creación de la Variable Respuesta Binaria (Dicotómica)
# Evaluamos si el liquen Cladonia fimbriata ('Cladfimb') está presente (\>0 se asigna 1)
# o ausente (0 se asigna 0) en cada sitio de muestreo.

```{r}
df$presencia <- ifelse(varespec$Cladfimb > 0, 1, 0)
```

\# 4. Ajuste del Modelo de Regresión Logística
# Empleamos glm() con 'family = binomial' ya que la respuesta es binaria (0 o 1).

```{r}
modelo1 <- glm(presencia ~ pH, data = df, family = binomial)
```

\# 5. Despliegue del resumen del modelo para análisis de coeficientes

```{r}
summary(modelo1)
```

\# INTERPRETACIÓN DE PASOS CLAVE:
# - family = binomial: Activa la función de enlace 'logit', transformando la
# probabilidad de presencia a una escala lineal para estimar los parámetros.
# - Coeficiente del Intercepto (24.089): Representa el valor base del log-odds.
# - Coeficiente de 'pH' (-7.080): Su signo negativo indica una relación inversa;
# a medida que el pH del suelo aumenta (suelos más alcalinos), la probabilidad
# de presencia del liquen Cladonia fimbriata disminuye sustancialmente.
# - Pr(\>\|z\|) del Intercepto (0.0489): Es menor a 0.05, lo que demuestra que es
# estadísticamente significativo para la estructura del modelo.
