# Visualización avanzada de datos estadísticos con R

Código y datos del curso de Enseñanza Abierta de la UNED *Visualización avanzada de datos estadísticos con R: técnicas y aplicaciones prácticas*.

Autor: Rubén Heradio Gil.

## Cómo usarlo

1. Descargue el material desde <https://github.com/rheradio/eabierta_uned_visualizacion_r/archive/refs/heads/main.zip> y descomprímalo.
2. En RStudio, cree un proyecto a partir de esa carpeta (*File* → *New Project…* → *Existing Directory*) o abra el fichero `eabierta_uned_visualizacion_r.Rproj`.
3. Abra el fichero del bloque que quiera seguir y ejecute su código. Los paquetes necesarios se instalan solos la primera vez.

Se necesita R 4.4.0 o posterior.

## Contenido

| Fichero | Contenido |
|---|---|
| `01.R`, `01_ejercicios.R` | Bloque 1: breve introducción a R y RStudio |
| `02.R`, `02_ejercicios.R` | Bloque 2: estadística descriptiva y visualización de datos |
| `03.R`, `03_ejercicios.R` | Bloque 3: transformación de datos |
| `esqueleto_practica.R` | Práctica final: código que hay que completar |
| `paquetes_y_constantes/` | `paquetes.R` instala y carga los paquetes; `constantes.R` define colores, formas y `guardar_grafica()` |
| `datasets/` | Conjuntos de datos que usan los tres bloques y la práctica |
| `graficas/` | Carpeta donde se guardan las figuras que genera el código |

## Práctica

La práctica final aplica lo aprendido en los tres bloques a los 380 partidos de la temporada 2025/26 de LaLiga. Para hacerla, abra `esqueleto_practica.R`, sustituya cada `___` por el código que falta y responda a las preguntas como comentarios, siguiendo las instrucciones del enunciado.

Los datos, `datasets/laliga_2025_2026.csv`, se han adaptado de [football-data.co.uk](https://www.football-data.co.uk): se han seleccionado las columnas de interés y se han traducido al castellano.
