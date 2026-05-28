---
title: "04_Regresion_Multinomial.R"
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

\# Carga de la librería mandatoria para regresiones logísticas multinomiales

```{r}
library(nnet)
```

\# 1. Preparación y asignación del conjunto de datos

```{r}
datos_multinomial <- iris
```

\# Guardamos el dataset en formato CSV en nuestra carpeta local para la entrega en Git

```{r}
write.csv(datos_multinomial, "datos_iris_multinomial.csv", row.names = FALSE)
```

\# 2. Ajuste del Modelo Logístico Multinomial
# Modelamos la variable multiclase 'Species' (contiene setosa, versicolor, virginica)
# utilizando como variables predictoras las dimensiones físicas del pétalo.

```{r}
modelo_multinom <- multinom(Species ~ Petal.Length + Petal.Width, data = datos_multinomial)
```

\# 3. Visualización de coeficientes y errores estándar del modelo

```{r}
summary(modelo_multinom)
```

\# INTERPRETACIÓN DE PASOS CLAVE:
# - multinom(): Extiende la lógica binaria resolviendo de manera simultánea ecuaciones
# de momios frente a una categoría tomada por R como nivel de referencia (Setosa).
# - Los coeficientes estiman la probabilidad de cambio de pertenecer a una especie
# específica (Versicolor o Virginica) versus la especie base por cada unidad que
# varían la longitud o anchura de los pétalos.
