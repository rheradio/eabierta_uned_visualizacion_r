# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  BLOQUE 1. EJERCICIOS DE AUTOEVALUACIÓN
#
#  "Visualización avanzada de datos estadísticos con R"
#  Curso de Enseñanza Abierta, UNED
#  R. Heradio Gil
#
#  Este fichero recoge el código de los doce ejercicios de autoevaluación del
#  Bloque 1 (Sección 1.19). El código de los ejemplos del bloque está en 01.R.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  CÓMO NAVEGAR ENTRE EL CURSO Y ESTE FICHERO
#
#  Cada ejercicio del curso aparece en dos lugares
#    * El enunciado, en la Sección 1.19 del Bloque 1.
#    * La solución, en el Apéndice A (Solucionario), Sección A.1.
#
#  Del curso al código
#    Cada comentario de sección reproduce el número y el título del ejercicio:
#    para localizar el código del Ejercicio 1.6, basta con buscar aquí
#    "Ejercicio 1.6". Dentro de cada ejercicio, los subapartados llevan la
#    misma letra que en el enunciado: a), b), c)...
#
#  Del código al curso
#    El número que encabeza cada fragmento es el del ejercicio, de modo que el
#    enunciado y la solución se localizan por ese mismo número en los dos
#    lugares indicados arriba. La solución del Apéndice A es donde se razona
#    cada decisión; los comentarios de este fichero solo la resumen.
#
#  Con RStudio
#    El menú de navegación de la esquina inferior izquierda del panel de
#    edición, y el índice del documento (Ctrl+Shift+O; en macOS,
#    Cmd+Shift+O), muestran el árbol de ejercicios y saltan a cualquiera de
#    ellos con un solo clic (Sección 1.13.4).
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  CONTENIDO
#
#    Ejercicio   Título
#      1.1       calculadora
#      1.2       comunidades autónomas según su superficie
#      1.3       if frente a if/else
#      1.4       identical
#      1.5       if_else como for+if
#      1.6       cálculo de la mediana
#      1.7       vector ascendente y descendente
#      1.8       normalizar entre 0 y 1
#      1.9       reordenación de niveles
#      1.10      coste de ampliar un vector iterativamente
#      1.11      clasificación de variables
#      1.12      el mejor bateador
#
#    Datos que se leen
#      datasets/beisbol.csv ............... Ejercicios 1.9 y 1.12
#
#    Ficheros que se escriben
#      comunidades_por_superficie.csv ..... Ejercicio 1.2 (en la raíz del
#                                           proyecto, no en datasets/)
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


# Preparación del entorno -----------------------------------------------------

# Instala (solo la primera vez) y carga los paquetes del curso, y define las
# constantes compartidas por todo el código (Sección 1.13.3).
source("paquetes_y_constantes/paquetes.R")
source("paquetes_y_constantes/constantes.R")


# Ejercicio 1.1: calculadora --------------------------------------------------

# Traducción a R de tres expresiones aritméticas. Conviene fijarse en dos
# detalles de notación: la potencia se escribe con ^ y la raíz cuadrada con
# sqrt(). Los paréntesis, aunque en algún caso serían redundantes, hacen
# explícito el orden de evaluación.

## a) 3.8875^4 + 2(6 - 5)^(3 + 2) ---------------------------------------------

3.8875^4 + (2 * (6 - 5)^(3 + 2))

## b) Raíz cuadrada de (6 + 3)(10 - 5) ----------------------------------------

sqrt((6 + 3) * (10 - 5))

## c) (10 - 2^3 * 3^5) dividido por la raíz de (6/7 + 1) ----------------------

(10 - (2^3 * 3^5)) / sqrt((6 / 7) + 1)

## d) Redondeo a dos decimales con una tubería --------------------------------

# La tubería |> pasa el resultado de la expresión como primer argumento de
# round(), de modo que el segundo argumento (el número de decimales) es el
# único que hay que escribir (Sección 1.12.3). En a) y c), los paréntesis que
# rodean la expresión completa son necesarios: sin ellos, la tubería solo
# redondearía el último término.
(3.8875^4 + (2 * (6 - 5)^(3 + 2))) |>
  round(2)
sqrt((6 + 3) * (10 - 5)) |>
  round(2)
((10 - (2^3 * 3^5)) / sqrt((6 / 7) + 1)) |>
  round(2)


# Ejercicio 1.2: comunidades autónomas según su superficie --------------------

# Se parte de la Tabla 1.7 del enunciado (superficies del INE, a partir de
# datos del IGN) para construir, columna a columna, un tibble y guardarlo en
# disco.

## a) Un vector por cada columna de la tabla ----------------------------------

# Los tres vectores tienen la misma longitud, 17, y sus elementos se
# corresponden posición a posición: el elemento i de cada vector describe a la
# misma comunidad autónoma.
posiciones <- 1:17
comunidades <-
  c("Castilla y León", "Andalucía", "Castilla-La Mancha", "Aragón",
    "Extremadura", "Cataluña", "Galicia", "Comunidad Valenciana",
    "Región de Murcia", "Principado de Asturias", "Navarra",
    "Madrid", "Canarias", "País Vasco", "Cantabria",
    "La Rioja", "Islas Baleares")
superficies <-
  c(94218, 87628, 79447, 47740, 41634, 32112, 29584, 23266,
    11316, 10606, 10392, 8027, 7446, 7234, 5330, 5045, 4992)

## b) Superficie porcentual de cada comunidad ---------------------------------

# La operación es vectorizada (Sección 1.7): 100 * superficies multiplica por
# 100 los diecisiete elementos de una sola vez, sin necesidad de ningún bucle,
# y otro tanto ocurre con la división y con el redondeo.
superficie_total <- sum(superficies)
superficies_porcentuales <- ((100 * superficies) / superficie_total) |>
  round(2)
superficies_porcentuales

## c) El tibble con las cuatro columnas ---------------------------------------

# tibble() toma como nombre de cada columna el del vector correspondiente
# (Sección 1.16.6).
comunidades_por_superficie <-
  tibble(posiciones, comunidades, superficies, superficies_porcentuales)

## d) Guardado del tibble en un fichero CSV -----------------------------------

# El fichero se guarda en la raíz del proyecto (el directorio de trabajo), y
# no en datasets/, para que los ficheros que genera el código no se mezclen
# con los datos originales del curso.
write_csv(comunidades_por_superficie, "comunidades_por_superficie.csv")


# Ejercicio 1.3: if frente a if/else ------------------------------------------

# ¿Imprimen lo mismo los dos fragmentos? No. La diferencia está en que
# print("b") queda dentro o fuera de la estructura de selección.

## Fragmento 1: if sin else ---------------------------------------------------

# print("b") está fuera del if, de modo que se ejecuta siempre. Imprime "a" y
# después "b".
x <- 2
if (x == 2) {
  print("a")
}
print("b")

## Fragmento 2: if/else -------------------------------------------------------

# Ahora print("b") es la rama alternativa, así que solo se ejecuta cuando la
# condición es FALSE. Como x vale 2, imprime únicamente "a".
x <- 2
if (x == 2) {
  print("a")
} else {
  print("b")
}


# Ejercicio 1.4: identical ----------------------------------------------------

# Se trata de reescribir una comparación de vectores sin usar identical(),
# apoyándose en la coerción de logical a integer (Sección 1.14.1.2).

## Enunciado: comparación con identical() -------------------------------------

a <- 1:100
b <- 1:100
d <- 51:150
e <- 50:150
identical(a, b)
identical(a, d)
identical(a, e)

## Solución: comparación con != y sum() ---------------------------------------

# a != b produce un vector de logicals; al sumarlo, R convierte TRUE en 1 y
# FALSE en 0, de modo que la suma es cero si todos los elementos coinciden.
# En estos tres casos el resultado es correcto. La tercera comparación
# enfrenta vectores de longitudes 100 y 101: R recicla el más corto
# (Sección 1.7.1) y avisa de que 101 no es múltiplo de 100, pero la respuesta,
# FALSE, es la correcta.
sum(a != b) == 0
sum(a != d) == 0
sum(a != e) == 0

## ¿Funciona en todos los casos? ----------------------------------------------

# No. Si una longitud es múltiplo de la otra, R recicla en silencio y el
# método puede responder TRUE con vectores distintos. Tampoco distingue tipos
# (1:3 frente a c(1, 2, 3)) ni nombres, da TRUE con un vector vacío y
# devuelve NA si hay valores ausentes. identical() compara longitud, tipo,
# atributos y contenido.
sum(1:2 != c(1, 2, 1, 2)) == 0
identical(1:2, c(1, 2, 1, 2))


# Ejercicio 1.5: if_else como for+if ------------------------------------------

# El ejercicio pide sustituir una función vectorizada por un bucle explícito,
# para comprobar que la versión con bucle es más larga y menos legible. En R,
# la existencia de un for suele ser señal de que hay una alternativa mejor.

## Enunciado: la versión vectorizada con if_else() ----------------------------

dosis <- c(0.25, 0.5, 0.35, -0.25, 0.25, -0.5, 0.75)
dosis <- if_else(dosis < 0, NA, dosis)

## Solución: la versión equivalente con for + if ------------------------------

# seq_along(dosis) genera las posiciones 1, 2, ..., length(dosis), que es la
# forma segura de recorrer un vector por índice (Sección 1.15.2).
dosis <- c(0.25, 0.5, 0.35, -0.25, 0.25, -0.5, 0.75)
for (i in seq_along(dosis)) {
  if (dosis[i] < 0) {
    dosis[i] <- NA
  }
}


# Ejercicio 1.6: cálculo de la mediana ----------------------------------------

# La mediana es el valor central del vector ordenado. El cálculo se bifurca
# según la paridad de n:
#   * n impar: hay un único elemento central, el de la posición (n + 1) / 2.
#   * n par:   hay dos, los de las posiciones n / 2 y n / 2 + 1, y la mediana
#              es su media aritmética.
#
# CUIDADO al traducir "la posición central" a código: mitad <- round(n / 2)
# parece equivalente a (n + 1) / 2, pero no lo es. round() aplica redondeo al
# par más próximo (round(2.5) es 2 y round(3.5) es 4), de modo que la
# expresión falla para n = 1, 5, 9, 13, ... (y acierta, por casualidad, para
# n = 3, 7, 11, ...). La primera de las comprobaciones de más abajo, con
# n = 5, detectaría el fallo; una comprobación con n = 7, no.
mediana <- function(x) {
  x_ordenado <- sort(x)
  n <- length(x_ordenado)
  if (n %% 2 == 0) {
    (x_ordenado[n / 2] + x_ordenado[(n / 2) + 1]) / 2
  } else {
    x_ordenado[(n + 1) / 2]
  }
}

# Comprobación frente a median(), la función que ya incorpora R: el primer
# vector tiene longitud impar y el segundo, par.
identical(
  mediana(c(8, 3, 12, 5, 7)),
  median(c(8, 3, 12, 5, 7))
)

identical(
  mediana(c(8, 3, 12, 5, 7, 15)),
  median(c(8, 3, 12, 5, 7, 15))
)

# Aunque el enunciado excluye los NA, conviene saber que sort() los elimina:
# mediana() devuelve 2, mientras que median() devuelve NA (Sección 1.9.4).
mediana(c(3, NA, 1))
median(c(3, NA, 1))


# Ejercicio 1.7: vector ascendente y descendente ------------------------------

# El mismo vector (1, 2, ..., 15, 14, 13, ..., 1) se construye de tres formas
# distintas, cada una con más restricciones que la anterior.

## a) El tramo ascendente -----------------------------------------------------

ascendente <- 1:15

## b) El tramo descendente ----------------------------------------------------

descendente <- 14:1

## c) Los dos tramos concatenados con c() -------------------------------------

ambos <- c(ascendente, descendente)

## d) Lo mismo con dos bucles for, sin c() ni : en su cuerpo ------------------

# El vector se reserva de una vez con vector() y cada bucle rellena uno de los
# dos tramos. El segundo escribe a partir de la posición 16 (de ahí el
# i + 15) con los valores 14, 13, ..., 1 (de ahí el 15 - i).
ambos <- vector("integer", 29)
for (i in 1:15) {
  ambos[i] <- i
}
for (i in 1:14) {
  ambos[i + 15] <- 15 - i
}

## e) Lo mismo con un solo bucle for ------------------------------------------

# Un if dentro del bucle decide qué tramo se está rellenando. Para i > 15, el
# valor buscado es 30 - i: en i = 16 vale 14 y en i = 29 vale 1.
ambos <- vector("integer", 29)
for (i in seq_along(ambos)) {
  if (i <= 15) {
    ambos[i] <- i
  } else {
    ambos[i] <- 30 - i
  }
}


# Ejercicio 1.8: normalizar entre 0 y 1 ---------------------------------------

# Normalizar consiste en llevar los valores de un vector al intervalo [0, 1]
# mediante la Ecuación 1.1: v = (x - min) / (max - min). Sirve para comparar
# o combinar variables medidas en unidades distintas, como la estatura y el
# peso; no cambia la relación entre ellas.
estatura <- c(1.65, 1.7, 1.82, 1.69, 1.61, 1.57)
peso <- c(70, 73, 90, NA, 58, 62)

## a) Versión preliminar, sin tratamiento de NA -------------------------------

# Como min() y max() devuelven NA en cuanto el vector contiene un NA, esta
# versión aplicada a peso devuelve un vector entero de NA.
normalizar_01 <- function(x) {
  (x - min(x)) / (max(x) - min(x))
}

## b) Versión con el argumento na.rm ------------------------------------------

# Añadir un parámetro na.rm y propagarlo a min() y a max() hace que el
# comportamiento ante los valores ausentes lo decida quien llama a la función,
# tal y como hacen las funciones predefinidas de R (Sección 1.9.4). Los NA del
# vector original siguen apareciendo como NA en el resultado, pero ya no
# contaminan el cálculo del mínimo y del máximo.
normalizar_01 <- function(x, na.rm = FALSE) {
  (x - min(x, na.rm = na.rm)) / (max(x, na.rm = na.rm) - min(x, na.rm = na.rm))
}

## c) Encadenamiento con round(), de dos formas -------------------------------

round(normalizar_01(peso, na.rm = TRUE), 1)   # con llamadas anidadas

peso |>                                       # con tuberías
  normalizar_01(na.rm = TRUE) |>
  round(1)

## d) Vectores cuyos valores son todos iguales --------------------------------

# Con c(2, 2, 2), el máximo y el mínimo coinciden y la división entre cero
# produce NaN. La versión siguiente devuelve ceros en ese caso. La condición
# comprueba primero que el rango no sea NA: como FALSE & NA es FALSE, sigue
# siendo un valor lógico válido para if.
normalizar_01(c(2, 2, 2))
normalizar_01 <- function(x, na.rm = FALSE) {
  minimo <- min(x, na.rm = na.rm)
  rango <- max(x, na.rm = na.rm) - minimo
  if (!is.na(rango) & rango == 0) {
    x - minimo   # todos los valores son iguales: devuelve ceros
  } else {
    (x - minimo) / rango
  }
}
normalizar_01(c(2, 2, 2))

# La normalización es muy sensible a los valores atípicos: basta un valor
# extremo para que el resto se comprima cerca de cero.
round(normalizar_01(c(1, 2, 3, 100)), 2)


# Ejercicio 1.9: reordenación de niveles --------------------------------------

# Se vuelve al conjunto de datos de béisbol del Ejemplo 1.1 para practicar con
# el operador $, con la coerción de logical a integer y con la reordenación
# de los niveles de un factor.

## a) Carga del conjunto de datos ---------------------------------------------

estadisticas_beisbol <- read_csv("datasets/beisbol.csv")

## b) Número máximo de oportunidades para batear ------------------------------

max(estadisticas_beisbol$oportunidades_batear)

## c) Porcentaje de jugadores que nunca batearon ------------------------------

# La comparación == 0 produce un vector de logicals; sum() lo convierte en el
# recuento de jugadores sin ninguna oportunidad (Sección 1.14.1.2), y el
# cociente entre ese recuento y el número de filas, multiplicado por 100, da
# el porcentaje.
100 * sum(estadisticas_beisbol$oportunidades_batear == 0) /
  nrow(estadisticas_beisbol)

## d) Los diez jugadores con más oportunidades para batear --------------------

# La tubería encadena los pasos de la pista del enunciado: convertir la
# columna en factor (cuyos niveles quedan en orden alfabético), reordenar esos
# niveles según las oportunidades de bateo con fct_reorder(), ordenar el
# factor con sort(decreasing = TRUE) y quedarse con los diez primeros.
estadisticas_beisbol$identificador_jugador |>
  factor() |>
  fct_reorder(estadisticas_beisbol$oportunidades_batear) |>
  sort(decreasing = TRUE) |>
  head(10)


# Ejercicio 1.10: coste de ampliar un vector iterativamente -------------------

# Las dos versiones simulan los mismos 99 999 lanzamientos de un dado y solo
# se diferencian en cómo gestionan la memoria. system.time() devuelve tres
# medidas; la que interesa comparar es elapsed, el tiempo real transcurrido.
# Los tiempos dependen del ordenador: en el que se ejecutó para el curso, la
# segunda versión tardó unas veinte veces más (9.43 s frente a 0.42 s).
NUM_LANZAMIENTOS <- 99999
dado <- 1:6

# Primera versión: preasignación (coste lineal)
#
# El vector se reserva una sola vez y cada iteración se limita a escribir un
# valor en su posición, sin copiar nada.
system.time({
  resultados <- vector("integer", NUM_LANZAMIENTOS)
  for (i in 1:NUM_LANZAMIENTOS) {
    resultados[i] <- sample(dado, size = 1)
  }
})

# Segunda versión: crecimiento dinámico (coste cuadrático)
#
# c(resultados, ...) no amplía el vector existente: construye uno nuevo y
# copia en él todo lo acumulado hasta ese momento. El número total de copias
# crece con el cuadrado del número de iteraciones.
system.time({
  resultados <- c()
  for (i in 1:NUM_LANZAMIENTOS) {
    resultados <- c(resultados, sample(dado, size = 1))
  }
})


# Ejercicio 1.11: clasificación de variables ----------------------------------

# El ejercicio no requiere código: la clasificación razonada está en el
# Apéndice A. Un detalle que sí puede comprobarse en R: guardado como número,
# un código postal pierde los ceros iniciales, por eso conviene guardarlo
# como character.
as.numeric("08001")


# Ejercicio 1.12: el mejor bateador -------------------------------------------

# Con pocas oportunidades, el azar produce porcentajes extremos, así que solo
# se compara a los jugadores con más de 500. Entre ellos, se busca el de
# mayor proporción de éxitos. El umbral es una elección del analista, y aun
# así la proporción contiene una parte de azar.
estadisticas_beisbol |>
  filter(oportunidades_batear > 500) |>
  filter(proporcion_exitos == max(proporcion_exitos))
