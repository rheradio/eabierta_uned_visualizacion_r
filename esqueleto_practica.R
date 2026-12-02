# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  PRÁCTICA: LALIGA 2025/26 EN DATOS
#  Esqueleto para completar
#
#  "Visualización avanzada de datos estadísticos con R"
#  Curso de Enseñanza Abierta, UNED
#  R. Heradio Gil
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  CÓMO USAR ESTE FICHERO
#
#    1. Abra en RStudio el proyecto del curso. Este fichero y los datos de
#       la práctica (datasets/laliga_2025_2026.csv) ya forman parte de él.
#    2. Sustituya cada ___ por el código que falta. Algunos huecos son el
#       nombre de una función; otros, una expresión completa.
#    3. Ejecute el código tarea a tarea con Run (Ctrl+Enter) y compruebe
#       el resultado antes de pasar a la siguiente.
#    4. Escriba sus respuestas a las preguntas como comentarios, tras
#       "# Respuesta:".
#
#  El enunciado (enunciado.pdf) explica cada tarea y sugiere las funciones
#  que conviene usar.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

source("paquetes_y_constantes/paquetes.R")
source("paquetes_y_constantes/constantes.R")

# Escriba entre comillas el nombre de su equipo favorito, tal como aparece
# en los datos (el enunciado recoge la lista completa).
MI_EQUIPO <- ___


# Parte 1. Primer contacto con los datos ---------------------------------------

## Tarea 1. Leer los datos -----------------------------------------------------

# Lea el fichero datasets/laliga_2025_2026.csv, guárdelo en la variable
# partidos y muestre la tabla y su número de filas.
partidos <- ___("datasets/laliga_2025_2026.csv")
partidos
___(partidos)

# Pregunta 1.1: ¿por qué hay exactamente 380 partidos?
# Respuesta:

# Pregunta 1.2: ¿qué columnas son cuantitativas y cuáles cualitativas?
# Respuesta:

# Pregunta 1.3: si se quiere estudiar esta temporada de LaLiga, ¿los 380
# partidos son una población o una muestra? ¿Y si se quiere estudiar el
# fútbol profesional en general?
# Respuesta:

## Tarea 2. Goles con vectores -------------------------------------------------

# Sume, partido a partido, los goles del equipo local y los del visitante.
goles_partido <- partidos$goles_local ___ partidos$goles_visitante

# Calcule los goles de toda la temporada y los del partido con más goles.
___(goles_partido)
___(goles_partido)

# Cuente con un bucle for cuántos partidos terminaron sin goles.
sin_goles <- 0
for (i in ___) {
  if (___) {
    sin_goles <- sin_goles + 1
  }
}
sin_goles

# Repita el recuento sin bucle, con sum() y una comparación.
___

# Calcule la media de goles de los equipos locales y la de los visitantes.
___(partidos$goles_local)
___(partidos$goles_visitante)

# Pregunta 2.1: ¿marcan más, por término medio, los locales o los visitantes?
# Respuesta:

## Tarea 3. Una función para los puntos ----------------------------------------

# Complete la función: una victoria vale 3 puntos; un empate, 1, y una
# derrota, 0.
calcular_puntos <- function(goles_favor, goles_contra) {
  if_else(goles_favor > goles_contra, ___,
          if_else(goles_favor ___ goles_contra, ___, ___))
}

# Comprobación con una victoria (2-0), un empate (1-1) y una derrota (0-3):
# el resultado debe ser 3 1 0.
calcular_puntos(c(2, 1, 0), c(0, 1, 3))


# Parte 2. ¿Cuántos goles se marcan por partido? -------------------------------

## Tarea 4. La distribución de los goles ---------------------------------------

# Añada a partidos la columna goles_totales, con los goles de cada partido.
partidos <- partidos |>
  ___(goles_totales = goles_local + goles_visitante)

# Dibuje un histograma de goles_totales con una barra por cada número de
# goles.
partidos |>
  ggplot(aes(x = ___)) +
  ___(binwidth = 1, fill = AZUL, color = "white") +
  scale_x_continuous(breaks = 0:10) +
  labs(
    x = "Goles en el partido",
    y = "Número de partidos"
  )

# Busque el partido con más goles de la temporada.
partidos |>
  ___(goles_totales, n = 1)

# Pregunta 4.1: ¿es simétrica la distribución? Si no lo es, ¿hacia qué lado
# se alarga su cola?
# Respuesta:

## Tarea 5. Resúmenes numéricos ------------------------------------------------

# Calcule la media y la mediana de goles_totales.
___(partidos$goles_totales)
___(partidos$goles_totales)

# Obtenga la moda: cuente cuántas veces aparece cada valor y ordene los
# recuentos de mayor a menor.
partidos |>
  ___(goles_totales) |>
  arrange(___)

# Calcule la cuasidesviación típica, el primer y el tercer cuartil, y la
# MAD.
___(partidos$goles_totales)
___(partidos$goles_totales, c(0.25, 0.75))
___(partidos$goles_totales)

# Pregunta 5.1: ¿cómo se ordenan la moda, la mediana y la media? ¿Qué indica
# ese orden sobre la asimetría de la distribución?
# Respuesta:

# Pregunta 5.2: ¿entre qué valores se encuentra la mitad central de los
# partidos?
# Respuesta:


# Parte 3. ¿Pesa jugar en casa? ------------------------------------------------

## Tarea 6. Victorias locales, empates y victorias visitantes ------------------

# Convierta resultado en un factor con los niveles en este orden: local,
# empate y visitante.
partidos <- partidos |>
  mutate(resultado = ___(
    resultado,
    levels = c(___)
  ))

# Dibuje un diagrama de barras con el número de partidos de cada resultado.
partidos |>
  ggplot(aes(x = resultado)) +
  ___(fill = AZUL) +
  labs(
    x = "Resultado del partido",
    y = "Número de partidos"
  )

# Calcule el porcentaje de partidos de cada resultado.
partidos |>
  count(resultado) |>
  mutate(porcentaje = round(100 * ___, 1))

# Pregunta 6.1: ¿qué porcentaje de partidos gana el equipo local? ¿Y el
# visitante?
# Respuesta:

## Tarea 7. Tiros en casa y fuera ----------------------------------------------

# Construya una tabla larga con una fila por equipo y partido: la columna
# condicion indicará si el equipo jugaba como local o como visitante, y la
# columna tiros, cuántos tiros hizo.
tiros_largo <- partidos |>
  select(fecha, tiros_local, tiros_visitante) |>
  ___(
    cols = c(tiros_local, tiros_visitante),
    names_to = ___,
    values_to = ___,
    names_prefix = "tiros_"
  )
tiros_largo

# Calcule la media, la mediana y la cuasidesviación típica de los tiros de
# cada condición.
tiros_largo |>
  ___(condicion) |>
  ___(
    media = mean(tiros),
    mediana = median(tiros),
    desviacion = sd(tiros)
  )

# Compare las dos distribuciones con densidades superpuestas y con
# diagramas de caja.
tiros_largo |>
  ggplot(aes(x = tiros)) +
  ___(aes(color = condicion, fill = condicion), alpha = 1/4) +
  scale_color_manual(values = c(AZUL, ROJO)) +
  scale_fill_manual(values = c(AZUL, ROJO)) +
  labs(
    x = "Tiros en el partido",
    y = "Densidad",
    color = "Condición",
    fill = "Condición"
  )

tiros_largo |>
  ggplot(aes(x = tiros, y = condicion)) +
  ___() +
  labs(
    x = "Tiros en el partido",
    y = NULL
  )

# Pregunta 7.1: ¿quién tira más, el local o el visitante? ¿Ayuda esto a
# explicar los resultados de la Tarea 6?
# Respuesta:


# Parte 4. La clasificación ----------------------------------------------------

## Tarea 8. Una fila por equipo y partido --------------------------------------

# Para calcular la clasificación hace falta una fila por equipo y partido
# (380 x 2 = 760 filas). Complete el código:
#   - pivot_longer() apila equipo_local y equipo_visitante en la columna
#     equipo, y anota en condicion de dónde procede cada valor. Como
#     elimina las columnas que apila, antes se copian los nombres de los dos
#     equipos en nombre_local y nombre_visitante para recuperar el rival.
#   - if_else() elige, según la condición, los goles y los tiros a puerta de
#     cada equipo, y calcular_puntos() le asigna sus puntos.
por_equipo <- partidos |>
  mutate(
    nombre_local = equipo_local,
    nombre_visitante = equipo_visitante
  ) |>
  pivot_longer(
    cols = c(___),
    names_to = "condicion",
    values_to = "equipo",
    names_prefix = "equipo_"
  ) |>
  mutate(
    rival = if_else(condicion == "local", nombre_visitante, nombre_local),
    goles_favor = if_else(condicion == "local", goles_local, goles_visitante),
    goles_contra = if_else(condicion == "local", ___),
    tiros_puerta = if_else(condicion == "local", ___,
                           ___),
    puntos = ___
  ) |>
  select(fecha, equipo, rival, condicion, goles_favor, goles_contra,
         tiros_puerta, puntos)
por_equipo
nrow(por_equipo)

# Pregunta 8.1: si la unidad de observación es el partido, la tabla partidos
# está ordenada (tidy). ¿Por qué, entonces, no sirve tal cual para calcular
# la clasificación?
# Respuesta:

## Tarea 9. Los mejores partidos de su equipo ----------------------------------

# Muestre las tres mayores victorias de su equipo: filtre sus partidos,
# calcule la diferencia de goles, ordene de mayor a menor diferencia y
# quédese con las tres primeras filas.
por_equipo |>
  ___(equipo == MI_EQUIPO) |>
  ___(diferencia = goles_favor - goles_contra) |>
  ___(desc(diferencia)) |>
  ___(n = 3)

## Tarea 10. La clasificación final --------------------------------------------

# Resuma por_equipo con una fila por equipo: partidos jugados, ganados,
# empatados y perdidos, goles a favor y en contra, y puntos. Después,
# calcule la diferencia de goles, ordene por puntos (y, a igualdad de
# puntos, por diferencia de goles) y numere las posiciones.
clasificacion <- por_equipo |>
  group_by(___) |>
  summarize(
    jugados = ___,
    ganados = sum(puntos == 3),
    empatados = ___,
    perdidos = ___,
    goles_favor = sum(goles_favor),
    goles_contra = ___,
    puntos = ___
  ) |>
  mutate(diferencia = goles_favor - goles_contra) |>
  arrange(___) |>
  mutate(posicion = 1:n())
clasificacion

# Muestre los cuatro primeros y los tres últimos.
clasificacion |>
  ___
clasificacion |>
  ___

# Guarde la clasificación en datasets/clasificacion_laliga.csv.
___(clasificacion, "datasets/clasificacion_laliga.csv")

# Pregunta 10.1: ¿qué equipo ganó la liga y con cuántos puntos? ¿En qué
# puesto terminó su equipo?
# Respuesta:

### Reto opcional: ¿quién desciende de verdad? ---------------------------------

# Levante, Osasuna y Mallorca terminaron empatados a 42 puntos. Su
# clasificación los ordena por diferencia de goles, pero el reglamento
# deshace el empate con los partidos que jugaron entre ellos. Filtre esos
# partidos y sume los puntos que obtuvo cada equipo.
empatados <- c("Levante", "Osasuna", "Mallorca")
por_equipo |>
  filter(equipo ___ empatados, rival ___ empatados) |>
  group_by(equipo) |>
  summarize(puntos = ___) |>
  arrange(desc(puntos))

# Pregunta 10.2: según el reglamento, ¿cuál de los tres desciende?
# Respuesta:

## Tarea 11. La clasificación en un gráfico ------------------------------------

# Añada la columna zona y dibuje una barra horizontal con los puntos de
# cada equipo, ordenadas por puntos y coloreadas por zona.
clasificacion <- clasificacion |>
  mutate(zona = if_else(posicion <= 4, "Cuatro primeros",
                        if_else(posicion ___ 18, "Tres últimos", "Resto")))

grafica_clasificacion <- clasificacion |>
  ggplot(aes(x = puntos, y = ___(equipo, puntos), fill = zona)) +
  ___() +
  scale_fill_manual(values = c("Cuatro primeros" = VERDE, "Resto" = GRIS,
                               "Tres últimos" = ROJO)) +
  labs(
    x = "Puntos",
    y = NULL,
    fill = "Zona"
  ) +
  theme(legend.position = "bottom")
grafica_clasificacion

# Pregunta 11.1: ¿por qué aquí se usa geom_col() y no geom_bar()?
# Respuesta:


# Parte 5. Tiros, goles y rendimiento en casa y fuera --------------------------

## Tarea 12. ¿Más tiros a puerta, más goles? -----------------------------------

# Calcule, para cada equipo, sus tiros a puerta y sus goles de toda la
# temporada.
tiros_goles <- por_equipo |>
  group_by(equipo) |>
  summarize(
    tiros_puerta = ___,
    goles = ___
  )

# Dibuje el diagrama de dispersión con la recta de regresión.
tiros_goles |>
  ggplot(aes(x = tiros_puerta, y = goles)) +
  ___(color = AZUL, size = 2) +
  ___(method = "lm", se = FALSE, color = VERDE) +
  labs(
    x = "Tiros a puerta en la temporada",
    y = "Goles a favor"
  )

# Calcule los coeficientes de correlación de Pearson y de Spearman.
cor(tiros_goles$tiros_puerta, tiros_goles$goles, method = ___)
cor(tiros_goles$tiros_puerta, tiros_goles$goles, method = ___)

# Pregunta 12.1: ¿por qué el coeficiente de Pearson es mucho mayor que el de
# Spearman? Fíjese en los dos puntos del extremo superior derecho.
# Respuesta:

# Pregunta 12.2: ¿demuestra esta correlación que tirar más a puerta hace
# marcar más goles? ¿Qué otra variable podría influir en las dos?
# Respuesta:

## Tarea 13. Victorias, empates y derrotas en casa y fuera ---------------------

# Traduzca los puntos de cada fila de por_equipo a un resultado (victoria,
# empate o derrota) y compare su reparto en casa y fuera con barras
# apiladas al 100 %.
por_equipo <- por_equipo |>
  mutate(resultado_equipo = factor(
    if_else(puntos == 3, "victoria", if_else(puntos == 1, ___, ___)),
    levels = c("victoria", "empate", "derrota")
  ))

por_equipo |>
  ggplot(aes(y = condicion, fill = resultado_equipo)) +
  geom_bar(position = ___) +
  scale_x_continuous(labels = label_percent()) +
  scale_fill_manual(values = c(VERDE, AMARILLO, ROJO)) +
  labs(
    x = "Porcentaje de partidos",
    y = "Condición",
    fill = "Resultado"
  )

# Pregunta 13.1: ¿qué tramos miden lo mismo en las dos barras? ¿Por qué?
# Respuesta:

## Tarea 14. Puntos en casa y fuera --------------------------------------------

# Calcule los puntos de cada equipo como local y como visitante, ensanche
# la tabla para que cada condición ocupe una columna y dé a esas columnas
# nombres más claros.
casa_fuera <- por_equipo |>
  group_by(equipo, condicion) |>
  summarize(puntos = sum(puntos), .groups = "drop") |>
  ___(names_from = ___, values_from = ___) |>
  ___(puntos_local = local, puntos_visitante = visitante)
casa_fuera

# Muestre los tres equipos con mayor diferencia entre los puntos de casa y
# los de fuera.
casa_fuera |>
  mutate(diferencia = ___) |>
  arrange(desc(diferencia)) |>
  slice_head(n = 3)

# Añada a casa_fuera la zona de cada equipo, la misma que en la Tarea 11.
# Los equipos de cada zona están en clasificacion: compruebe con %in% a
# qué zona pertenece cada equipo de casa_fuera.
cuatro_primeros <- clasificacion |>
  filter(zona == "Cuatro primeros")
tres_ultimos <- clasificacion |>
  filter(zona == "Tres últimos")
casa_fuera <- casa_fuera |>
  mutate(zona = if_else(
    equipo ___ cuatro_primeros$equipo, "Cuatro primeros",
    if_else(equipo ___ tres_ultimos$equipo, "Tres últimos", "Resto")
  ))

# Dibuje un punto semitransparente por equipo, coloreado según su zona como
# en la Tarea 11, con la diagonal y = x y etiquetas con los nombres de los
# cuatro primeros. Desplace las etiquetas con nudge_x y nudge_y para que se
# vea la línea que une cada una con su punto.
grafica_casa_fuera <- casa_fuera |>
  ggplot(aes(x = puntos_local, y = puntos_visitante, color = ___)) +
  geom_abline(intercept = 0, slope = 1, linetype = "dashed", color = GRIS) +
  geom_point(size = 2, alpha = ___) +
  ___(
    data = filter(casa_fuera, ___),
    aes(label = equipo),
    size = 2.5, nudge_x = ___, nudge_y = ___, min.segment.length = 0
  ) +
  ___(values = c(
    "Cuatro primeros" = VERDE, "Resto" = GRIS, "Tres últimos" = ROJO
  )) +
  coord_cartesian(xlim = c(0, 60), ylim = c(0, 60)) +
  labs(
    x = "Puntos como local",
    y = "Puntos como visitante"
  ) +
  theme(legend.position = "none")
grafica_casa_fuera

# Pregunta 14.1: ¿qué equipos dependen más de su estadio? ¿Hay algún equipo
# que sumara más puntos fuera que en casa?
# Respuesta:


# Parte 6. Una figura para compartir -------------------------------------------

## Tarea 15. Componer y guardar ------------------------------------------------

# Componga la gráfica de la clasificación y la de casa y fuera, una al
# lado de la otra, y guarde el resultado en graficas/practica_laliga.pdf,
# con 28 cm de ancho y 12 cm de alto.
figura_final <- grafica_clasificacion ___ grafica_casa_fuera
figura_final
___(
  "graficas/practica_laliga.pdf", figura_final,
  width = 28, height = 12, units = "cm"
)
