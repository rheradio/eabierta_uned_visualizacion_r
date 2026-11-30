# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  BLOQUE 2. ESTADÍSTICA DESCRIPTIVA: VISUALIZACIÓN DE DATOS Y MEDIDAS DE
#          TENDENCIA CENTRAL, DISPERSIÓN, ASIMETRÍA Y CORRELACIÓN
#
#  "Visualización avanzada de datos estadísticos con R"
#  Curso de Enseñanza Abierta, UNED
#  R. Heradio Gil
#
#  Este fichero recoge el código del Bloque 2. El de los ejercicios de
#  autoevaluación (Sección 2.10) se encuentra en 02_ejercicios.R.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  CÓMO NAVEGAR ENTRE EL CURSO Y ESTE FICHERO
#
#  Del curso al código
#    Cada comentario de sección reproduce el número y el título de la sección
#    del curso a la que corresponde. Para localizar el código de la Sección
#    2.4.3 del curso, basta con buscar aquí "2.4.3 Datos agregados".
#
#  Del código al curso
#    Los títulos numerados remiten a la sección del curso que lleva ese
#    número, cuyo enunciado reproducen (abreviado cuando es muy largo); los
#    títulos sin número describen un paso interno de la sección numerada que
#    los precede. Cuando un fragmento genera una figura del curso,
#    su título termina con la referencia entre corchetes, por ejemplo
#    [Figura 2.6], y el comentario que abre el fragmento indica la etiqueta
#    LaTeX de la figura (fig:02-galton-fda). Buscando esa etiqueta en
#    bloque_2/02_visualizacion/tema.tex se llega al punto
#    exacto del texto que explica el código. Las referencias del tipo
#    [Figura 2.1.c] apuntan a un panel concreto de una figura compuesta,
#    siguiendo la misma notación que el curso.
#
#  Con RStudio
#    El menú de navegación de la esquina inferior izquierda del panel de
#    edición, y el índice del documento (Ctrl+Shift+O; en macOS,
#    Cmd+Shift+O), muestran el árbol de secciones de este fichero y saltan a
#    cualquiera de ellas con un solo clic (Sección 1.13.4).
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  CONTENIDO
#
#    Secciones del curso con código en este fichero
#      2.1    ¿Por qué necesitamos la estadística? ........ Tabla 2.1
#      2.2    Toma de contacto con ggplot2 ................ Figura 2.1
#      2.3    Variación de una variable numérica .......... Figuras 2.2 a 2.7
#      2.4    Variación de una variable categórica ........ Figuras 2.8 a 2.10
#      2.5    Variación de una numérica según una categórica  Figuras 2.11 y
#                                                             2.13
#      2.6    Covariación de dos variables numéricas ...... Figuras 2.14 y 2.15
#      2.7    Covariación de dos variables categóricas .... Figura 2.16
#
#    Datos que se leen
#      datasets/galton.csv ........................ estaturas de padres e
#                                                   hijos (Galton)
#      datasets/numero_de_parejas_por_sexo.csv .... encuesta Natsal 2010
#      datasets/medicos_por_100mil_habitantes.csv . médicos por cada cien mil
#                                                   habitantes y territorio
#      datasets/cuestionario_desarrolladores.csv .. encuesta a desarrolladores
#
#    Figuras que se generan
#      graficas/paso_a_paso.pdf ................... Figura 2.1
#      graficas/galton_puntos.pdf ................. Figura 2.2.a
#      graficas/galton_puntos_apilados.pdf ........ Figura 2.2.b
#      graficas/galton_histogramas.pdf ............ Figura 2.3
#      graficas/galton_ddensidad.pdf .............. Figura 2.4
#      graficas/galton_dispersion.pdf ............. Figura 2.5
#      graficas/galton_fda.pdf .................... Figura 2.6
#      graficas/parejas_hombres_ddensidad.pdf ..... Figura 2.7
#      graficas/parejas_sexo_barras.pdf ........... Figura 2.8
#      graficas/parejas_sexo_tarta.pdf ............ Figura 2.9
#      graficas/medicos_por_cien_mil_habitantes_barras.pdf ..... Figura 2.10
#      graficas/parejas_95_dd.pdf ................. Figura 2.11
#      graficas/parejas_dcaja.pdf ................. Figura 2.13
#      graficas/galton_hijos_padres_regresion.pdf . Figura 2.14
#      graficas/correlacion_ddispersion.pdf ....... Figura 2.15
#      graficas/desarrolladores_ia_amenaza_puesto.pdf .......... Figura 2.16
#      graficas/galton_hijos_padres_ddispersion.pdf ... sin uso actualmente
#      graficas/galton_regresion_media.pdf ............ sin uso actualmente
#
#    La Figura 2.12 (esquema de un diagrama de caja) no se genera con R.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


# Preparación del entorno -----------------------------------------------------

# Las dos llamadas siguientes abren todos los ficheros de código del curso
# (Sección 1.13.3). La primera instala, solo la primera vez, los paquetes
# necesarios y los carga; la segunda define las constantes compartidas por
# todo el código: los colores (AZUL, ROJO, VERDE, AMARILLO, MARRON), las
# formas de los puntos y la función guardar_grafica().
#
# guardar_grafica(grafica, archivo, prop_ancho_pagina, prop_altura) guarda la
# gráfica en PDF con la anchura indicada como proporción del ancho de página
# del curso y con la altura indicada como proporción de esa anchura.
source("paquetes_y_constantes/paquetes.R")
source("paquetes_y_constantes/constantes.R")


# 2.1 ¿Por qué necesitamos la estadística? ------------------------------------

# El dataset de Galton recoge la estatura de 898 hijos e hijas junto con la
# de sus padres. Es el hilo conductor de casi todo el bloque [Tabla 2.1,
# tab:02-galton].
galton <- read_csv("datasets/galton.csv")


# 2.2 Toma de contacto con ggplot2 --------------------------------------------

# Los diez diagramas g1 a g10 son los diez estados intermedios por los que
# pasa la construcción de un diagrama con ggplot2, desde el lienzo vacío
# hasta la versión definitiva. Se componen al final de la sección en la
# Figura 2.1 [fig:02-paso-a-paso], y cada uno lleva como título la letra del
# panel que le corresponde en esa figura.
#
# Los colores y las formas de g8 a g10 se indican con sus códigos literales,
# en lugar de con las constantes AZUL y ROJO, porque en esta sección el curso
# todavía no ha presentado el fichero de constantes.

## 2.2.1 Inicialización de un diagrama con ggplot() [Figura 2.1.a] ------------

# Con ggplot() se declara de qué tibble proceden los datos. El resultado es
# un lienzo vacío: aún no se ha dicho cómo representarlos.
g1 <- ggplot(data = galton) +
  labs(title = "(a)")

## 2.2.2 Asociación entre columnas y atributos estéticos [Figura 2.1.b] -------

# aes() asocia columnas del tibble a propiedades visuales del diagrama. Al
# asignar sendas columnas a los ejes x e y, ggplot2 ya puede calcular su
# rango y dibujar los ejes, aunque todavía no se vea ningún dato.
g2 <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura)) +
  labs(title = "(b)")

## 2.2.3 Capas geom [Figura 2.1.c] --------------------------------------------

# Las capas geométricas, que se añaden con +, deciden cómo se representan las
# observaciones. geom_point() las dibuja como puntos.
g3 <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura)) +
  geom_point() +
  labs(title = "(c)")

## 2.2.4 Atributos fijos y asociados [Figuras 2.1.d, 2.1.e y 2.1.f] -----------

# Un atributo estético indicado FUERA de aes() es un valor fijo: todos los
# puntos se pintan de rojo.
g4 <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura)) +
  geom_point(color = "red") +
  labs(title = "(d)")

# El mismo atributo DENTRO de aes() se asocia a una columna: ggplot2 asigna
# un color a cada valor de sexo y añade la leyenda correspondiente.
g5 <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura)) +
  geom_point(aes(color = sexo)) +
  labs(title = "(e)")

# Asociar dos atributos (color y forma) a la misma columna refuerza la
# distinción entre categorías y la hace legible también en blanco y negro.
g6 <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura)) +
  geom_point(aes(color = sexo, shape = sexo)) +
  labs(title = "(f)")

## 2.2.5 Combinación de capas geom [Figura 2.1.g] -----------------------------

# Sobre los puntos se superpone una segunda capa con la recta de regresión de
# cada sexo. Nótese que color = sexo se repite en las dos capas.
g7 <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura)) +
  geom_point(aes(color = sexo, shape = sexo)) +
  geom_smooth(method = "lm", se = FALSE, aes(color = sexo)) +
  labs(title = "(g)")

## 2.2.7 Capas scale [Figura 2.1.h] -------------------------------------------

# Dos cambios respecto a g7. Primero, la factorización explicada en la
# Sección 2.2.6: color = sexo sube al aes() de ggplot(), de modo que lo
# heredan todas las capas y no hay que repetirlo. Segundo, las capas scale_
# sustituyen los colores y las formas que ggplot2 elige por defecto.
g8 <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura, color = sexo)) +
  geom_point(aes(shape = sexo)) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_color_manual(values = c("#3C74EB", "#EA2A31")) +
  scale_shape_manual(values = c(2, 6)) +
  labs(title = "(h)")

## 2.2.8 Capa labs [Figura 2.1.i] ---------------------------------------------

# labs() rotula los ejes y los títulos de las leyendas. Dar el mismo texto a
# color y a shape hace que ggplot2 fusione ambas leyendas en una sola
# (Sección 2.2.9).
g9 <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura, color = sexo)) +
  geom_point(aes(shape = sexo)) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_color_manual(values = c("#3C74EB", "#EA2A31")) +
  scale_shape_manual(values = c(2, 6)) +
  labs(
    x = "Padre (metros)",
    y = "Hijo/a (metros)",
    color = "Sexo del hijo/a",
    shape = "Sexo del hijo/a",
    title = "(i)")

## 2.2.10 Capa theme [Figura 2.1.j] -------------------------------------------

# La capa theme controla todo lo que no depende de los datos: fondo,
# rejilla, tipografía, posición de la leyenda... theme_minimal() es uno de
# los temas predefinidos y es el que usa el curso.
g10 <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura, color = sexo)) +
  geom_point(aes(shape = sexo)) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_color_manual(values = c("#3C74EB", "#EA2A31")) +
  scale_shape_manual(values = c(2, 6)) +
  labs(
    x = "Padre (metros)",
    y = "Hijo/a (metros)",
    color = "Sexo del hijo/a",
    shape = "Sexo del hijo/a",
    title = "(j)"
  ) +
  theme_minimal()

## 2.2.13 Composición de figuras con patchwork [Figura 2.1] -------------------

# Etiqueta LaTeX: fig:02-paso-a-paso.
#
# El operador | de patchwork coloca dos diagramas uno al lado del otro y / los
# apila uno encima del otro.
paso_a_paso <-
  (g1 | g2) /
  (g3 | g4) /
  (g5 | g6) /
  (g7 | g8) /
  (g9 | g10)

guardar_grafica(paso_a_paso, "graficas/paso_a_paso.pdf", 1, 1.2)


# 2.3 Variación de una variable numérica --------------------------------------

# Para estudiar una sola variable numérica nos quedamos con la estatura de
# los 481 hijos varones, evitando así la mezcla de dos subpoblaciones con
# medias distintas.
galton_hijos <- galton |>
  filter(sexo == "hombre")

## 2.3.1 Primeras ideas sobre cómo visualizar una distribución ----------------

### Idea 1: superponer los puntos sobre el eje X [Figura 2.2.a] ---------------

# Etiqueta LaTeX: fig:02-previo-histograma.
#
# Todos los puntos se dibujan a la misma altura (y = 0.5), de modo que solo
# su posición horizontal transporta información. La transparencia
# (alpha = 1/4) permite intuir dónde se acumulan, pero los solapamientos
# ocultan la forma de la distribución.
galton_hijos_puntos <- galton_hijos |>
  ggplot(aes(x = estatura)) +
  geom_point(y = 0.5, size = 2, alpha = 1/4, color = AZUL) +
  scale_x_continuous(breaks = seq(1.5, 2.1, by = 0.05)) +
  labs(
    x = "Estatura (metros)",
    y = NULL
  ) +
  theme(axis.text.x = element_text(angle = 65, vjust = 1, hjust = 1))
guardar_grafica(galton_hijos_puntos, "graficas/galton_puntos.pdf", 0.7, 0.25)

### Idea 2: agrupar y apilar los puntos [Figura 2.2.b] ------------------------

# cut_width() discretiza la estatura en intervalos de 3 cm y geom_dotplot()
# apila los puntos de cada intervalo. Se ve ya la forma de la distribución,
# pero la figura resulta aparatosa cuando hay muchas observaciones.
estatura_discretizada <-
  tibble(estatura = cut_width(x = galton_hijos$estatura, width = 0.03))
galton_puntos_apilados <- estatura_discretizada |>
  ggplot(aes(x = estatura)) +
  geom_dotplot(binwidth = 1, stackdir = "up",
               color = AZUL, fill = "white",
               method = "histodot",
               dotsize = 0.12, alpha = 1/2,
               binpositions = "all", drop = TRUE) +
  labs(
    x = "Estatura (metros)"
  ) +
  theme(axis.text.x = element_text(angle = 70, vjust = 1, hjust = 1),
        axis.title.y = element_blank(),
        axis.ticks.y = element_blank(),
        axis.text.y = element_blank())
guardar_grafica(galton_puntos_apilados, "graficas/galton_puntos_apilados.pdf",
                0.5, 1.1)

## 2.3.2 Histogramas [Figura 2.3] ---------------------------------------------

# Etiqueta LaTeX: fig:02-galton-histogramas.
#
# El histograma sustituye la pila de puntos por una barra cuya altura es el
# número de observaciones del intervalo. Los dos diagramas siguientes
# resumen exactamente los mismos datos y solo se diferencian en la anchura de
# los intervalos, binwidth, lo que ilustra hasta qué punto esa elección
# condiciona la lectura de la figura.
histograma_1 <- galton_hijos |>
  ggplot(aes(x = estatura)) +
  geom_histogram(binwidth = 0.03, alpha = 1/2,
                 color = AZUL, fill = AZUL) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 5) +
  labs(
    x = "Estatura (metros)",
    y = "#Hijos",
    subtitle = "binwidth = 0.03"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

histograma_2 <- galton_hijos |>
  ggplot(aes(x = estatura)) +
  geom_histogram(binwidth = 0.05, alpha = 1/2,
                 color = AZUL, fill = AZUL) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 5) +
  labs(
    x = "Estatura (metros)",
    y = "#Hijos",
    subtitle = "binwidth = 0.05") +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

galton_hijos_histogramas <- (histograma_1 + histograma_2)
guardar_grafica(galton_hijos_histogramas, "graficas/galton_histogramas.pdf",
                1, 0.3)

## 2.3.3 Diagramas de densidad [Figura 2.4] -----------------------------------

# Etiqueta LaTeX: fig:02-galton-ddensidad.
#
# geom_density() suaviza el histograma y elimina la dependencia de binwidth:
# el eje vertical deja de ser un recuento y pasa a ser una densidad, de modo
# que el área bajo la curva vale 1.
galton_ddensidad <- galton_hijos |>
  ggplot(aes(x = estatura)) +
  geom_density(alpha = 1/2,
               color = AZUL, fill = AZUL) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 10) +
  labs(
    x = "Estatura (metros)",
    y = "Densidad hijos"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))
guardar_grafica(galton_ddensidad, "graficas/galton_ddensidad.pdf", 0.5, 0.5)

## 2.3.4 Medidas de tendencia central: media, mediana y moda ------------------

### Media ---------------------------------------------------------------------

# Las dos instrucciones calculan lo mismo: la primera programa la fórmula de
# la Ecuación 2.1 y la segunda usa la función de R.
sum(galton_hijos$estatura)/nrow(galton_hijos)
mean(galton_hijos$estatura)

### Mediana -------------------------------------------------------------------

# El valor que deja por debajo a la mitad de las observaciones.
median(galton_hijos$estatura)

### Moda ----------------------------------------------------------------------

# R no incluye ninguna función nativa para la moda, porque apenas se usa con
# datos cuantitativos. Se obtiene contando las repeticiones de cada valor con
# count() y ordenándolas de mayor a menor con arrange(desc()).
galton_hijos |>
  count(estatura) |>
  arrange(desc(n))

## 2.3.5 Medidas de dispersión ------------------------------------------------

# Título completo de la sección en el curso: "Medidas de dispersión:
# rango, percentiles, FDA, cuasivarianza, cuasidesviación típica y MAD".

### Tres muestras con la misma media y distinta dispersión [Figura 2.5] -------

# Etiqueta LaTeX: fig:02-galton-dispersion.
#
# Generamos tres muestras artificiales de 100 000 estaturas, todas centradas
# en 1.75 m pero cada vez más dispersas. set.seed() fija la semilla del
# generador de números aleatorios para que la figura sea reproducible.
set.seed(200)
estaturas_generadas <- tibble(
  poca_dispersion = rnorm(1e5, 1.75, 0.025),
  mucha_dispersion = abs(rnorm(1e5, 1.75, 0.5)),
  dispersion_total = runif(1e5, 0.75, 2.75)
)

# Todo lo que comparten los tres paneles (escalas, rótulos, el mismo recorte
# del eje horizontal y la línea roja de la media) se factoriza en g, y cada
# panel solo añade su capa de densidad y su subtítulo. Compartir escala y
# recorte es imprescindible para que las tres dispersiones sean comparables a
# simple vista.
g <- estaturas_generadas |>
  ggplot() +
  scale_x_continuous(n.breaks = 8) +
  scale_y_continuous(n.breaks = 5) +
  labs(
    x = "Estatura (metros)",
    y = "Densidad hijos"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1)) +
  coord_cartesian(xlim = c(1.0, 2.4)) +
  geom_vline(xintercept = 1.75, color = ROJO, linewidth = 1) +
  theme(axis.text.y = element_blank(), axis.ticks.y = element_blank())

g1 <- g +
  geom_density(aes(x = poca_dispersion), alpha = 1/4,
               color = AZUL, fill = AZUL) +
  labs(subtitle = "(a) Poca dispersión")

g2 <- g +
  geom_density(aes(x = mucha_dispersion), alpha = 1/4,
               color = AZUL, fill = AZUL) +
  labs(subtitle = "(b) Mucha dispersión")

g3 <- g +
  geom_density(aes(x = dispersion_total), alpha = 1/4,
               color = AZUL, fill = AZUL) +
  labs(subtitle = "(c) Dispersión total")

guardar_grafica(g1 | g2 | g3, "graficas/galton_dispersion.pdf", 1, 0.25)

### Rango ---------------------------------------------------------------------

# range() devuelve el mínimo y el máximo; diff(), la distancia entre ambos.
range(galton_hijos$estatura) |>
  diff()

### La FDA de la estatura de los hijos ----------------------------------------

# Versión exploratoria de la Figura 2.6, sin las anotaciones de percentiles
# que se añaden más abajo. stat_ecdf() dibuja la función de distribución
# acumulada: para cada estatura del eje horizontal, la proporción de hijos
# que miden esa estatura o menos.
galton_hijos |>
  ggplot(aes(estatura)) +
  stat_ecdf(color = AZUL) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 10, label = label_percent()) +
  labs(
    x = "Estatura (metros)",
    y = "Percentil"
  ) +
  theme(axis.text.x = element_text(angle = 65, vjust = 1, hjust = 1))

### Percentiles con quantile() y FDA con ecdf() -------------------------------

# Las dos funciones recorren el mismo camino en direcciones opuestas y ambas
# trabajan en tantos por uno, no en tantos por ciento.

# Del porcentaje a la estatura: ¿qué estatura corresponde al percentil 2.5 %?
quantile(galton_hijos$estatura, 0.025)

# De la estatura al porcentaje: ¿en qué percentil se sitúa alguien que mide
# 1.63 m? ecdf() no devuelve un número, sino una función que después se
# instancia con el valor que interese.
fda <- ecdf(galton_hijos$estatura)
fda(1.63)

### Cuasidesviación típica ----------------------------------------------------

# Programando la fórmula de la Ecuación 2.4: la raíz cuadrada de la suma de
# las desviaciones respecto a la media al cuadrado, dividida entre n - 1.
sqrt(
  sum((galton_hijos$estatura - mean(galton_hijos$estatura))^2)/
    (nrow(galton_hijos)-1)
)
# Usando la función de R.
sd(galton_hijos$estatura)

### MAD -----------------------------------------------------------------------

# La desviación absoluta mediana (Ecuación 2.5) es la alternativa robusta a
# la cuasidesviación típica: la mediana de las distancias a la mediana.
median(abs(galton_hijos$estatura - median(galton_hijos$estatura)))

# mad() calcula lo mismo, pero por defecto multiplica el resultado por
# 1.4826 para que sea comparable con la desviación típica de una distribución
# normal; con constant = 1 se obtiene la MAD sin reescalar.
mad(galton_hijos$estatura, constant = 1)
mad(galton_hijos$estatura)

### Mínimo y máximo -----------------------------------------------------------

min(galton_hijos$estatura)
max(galton_hijos$estatura)

### La mediana como percentil 50 ----------------------------------------------

# Las dos formas de calcular la mediana son equivalentes, ya que la mediana
# es el percentil 50.
mediana <- median(galton_hijos$estatura)
mediana <- quantile(galton_hijos$estatura, 0.5)

### Intervalo interpercentílico del 95 % --------------------------------------

# Rango robusto: descarta el 2.5 % de los datos más bajos y el 2.5 % de los
# más altos, conservando el 95 % central de la muestra.
porcentaje_datos_eliminados <- 1 - 0.95
limite_inf <- quantile(galton_hijos$estatura, porcentaje_datos_eliminados / 2)
limite_sup <- quantile(galton_hijos$estatura,
                       1 - (porcentaje_datos_eliminados / 2))

### FDA anotada con la mediana y el intervalo del 95 % [Figura 2.6] -----------

# Etiqueta LaTeX: fig:02-galton-fda.
#
# tibble_percentiles reúne los tres puntos que se van a señalar sobre la
# curva. str_glue() compone cada etiqueta insertando el valor calculado entre
# llaves.
tibble_percentiles <- tibble(
  valor = c(limite_inf, mediana, limite_sup),
  percentil = c(0.025, 0.5, 0.975),
  etiqueta = c(
    str_glue("2.5% = {limite_inf}"),
    str_glue("Mediana = {mediana}"),
    str_glue("97.5% = {limite_sup}"))
)

# Sobre la FDA se superponen tres líneas horizontales discontinuas, una por
# percentil, y las etiquetas anteriores, que geom_label_repel() aparta de la
# curva y conecta con una flecha.
galton_fda <- galton_hijos |>
  ggplot(aes(estatura)) +
  stat_ecdf(color = AZUL, size = 1, alpha = 1/2) +
  geom_hline(yintercept = c(0.025, 0.5, 0.975),
             color = ROJO, linetype = "dashed", alpha = 1/2) +
  geom_label_repel(
    data = tibble_percentiles,
    aes(x = valor, y = percentil, label = etiqueta),
    color = ROJO, size = 3, nudge_y = -0.05, nudge_x = 0.3,
    arrow = arrow(length = unit(0.02, "npc"))
  ) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 5, label = label_percent()) +
  labs(
    x = "Estatura (metros)",
    y = "Percentil"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

guardar_grafica(galton_fda, "graficas/galton_fda.pdf", 0.5, 0.7)

## 2.3.6 Medidas de asimetría [Figura 2.7] ------------------------------------

# Etiqueta LaTeX: fig:02-parejas-hombres-ddensidad.
#
# Cambiamos de dataset: el número de parejas declaradas a lo largo de la vida
# por 796 hombres británicos en la encuesta Natsal 2010. A diferencia de la
# estatura, es una variable marcadamente asimétrica.
parejas <- read_csv("datasets/numero_de_parejas_por_sexo.csv")

parejas_hombres <- parejas |>
  filter(sexo == "Hombre")

### 2.3.6.2 Interpretación de los valores [Figura 2.7.a] ----------------------

# Con todo el rango de valores, unos pocos encuestados con cifras
# extraordinariamente altas comprimen la curva contra el eje vertical y hacen
# ilegible la zona donde se concentran casi todos los datos.
parejas_hombres_rango_completo_ddensidad <- parejas_hombres |>
  ggplot(aes(x = numero_de_parejas)) +
  geom_density(color = AZUL, fill = AZUL, alpha = 1/3) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 10) +
  labs(
    x = "Número de parejas",
    y = "Densidad",
    subtitle = "(a) Todos los valores"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

### 2.3.6.3 Zoom sobre el intervalo del 95 % [Figura 2.7.b] -------------------

# La solución es reutilizar el panel anterior y limitar el eje horizontal al
# intervalo interpercentílico del 95 %. Conviene usar coord_cartesian(), que
# hace zoom sobre la curva ya calculada, y no xlim(), que descartaría las
# observaciones de las colas y alteraría la curva.
limite_inf <- quantile(parejas_hombres$numero_de_parejas, 0.025)
limite_sup <- quantile(parejas_hombres$numero_de_parejas, 0.975)
parejas_hombres_95_ddensidad <- parejas_hombres_rango_completo_ddensidad +
  labs(subtitle = "(b) Intervalo interprecentílico al 95%") +
  coord_cartesian(xlim = c(limite_inf, limite_sup))

parejas_hombres_ddensidad <-
  (parejas_hombres_rango_completo_ddensidad + parejas_hombres_95_ddensidad)
guardar_grafica(parejas_hombres_ddensidad,
                "graficas/parejas_hombres_ddensidad.pdf",
                1, 0.3)

# Huella numérica de la asimetría: en una distribución simétrica media y
# mediana coinciden, mientras que aquí la media queda muy por encima de la
# mediana, arrastrada por la cola derecha.
mean(parejas_hombres$numero_de_parejas)
median(parejas_hombres$numero_de_parejas)


# 2.4 Variación de una variable categórica ------------------------------------

## 2.4.1 Diagrama de barras [Figura 2.8] --------------------------------------

# Etiqueta LaTeX: fig:02-parejas-sexo-barras.
#
# geom_bar() cuenta por sí mismo cuántas observaciones hay en cada categoría;
# no hay que calcular los totales de antemano. Al asociar sexo al eje y, las
# barras salen horizontales y las etiquetas se leen sin girar la cabeza.
parejas_sexo_barras <- parejas |>
  ggplot(aes(y = sexo)) +
  geom_bar(aes(fill = sexo), width = 0.5) +
  scale_fill_manual(values = c(AZUL, ROJO)) +
  labs(
    x = "#Personas en la muestra",
    y = "Sexo",
    fill = "Sexo"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

guardar_grafica(parejas_sexo_barras,
                "graficas/parejas_sexo_barras.pdf",
                0.5, 0.4)

## 2.4.2 Diagrama de tarta [Figura 2.9] ---------------------------------------

# Etiqueta LaTeX: fig:02-parejas-sexo-tarta.
#
# En ggplot2 un diagrama de tarta es una única barra apilada (de ahí el
# y = factor(1)) a la que coord_polar() enrolla sobre un sistema de
# coordenadas polares. La capa theme apaga ejes, marcas y rejilla, que
# carecen de sentido en esta representación.
parejas_sexo_tarta <- parejas |>
  ggplot(aes(y = factor(1))) +
  geom_bar(aes(fill = sexo), width = 1) +
  scale_fill_manual(values = c(AZUL, ROJO)) +
  coord_polar() +
  labs(fill = "Sexo") +
  theme(
    axis.text = element_blank(),
    axis.title = element_blank(),
    axis.ticks = element_blank(),
    panel.grid = element_blank(),
    line = element_blank()
  )

guardar_grafica(parejas_sexo_tarta,
                "graficas/parejas_sexo_tarta.pdf",
                0.5, 0.3)

## 2.4.3 Datos agregados [Figura 2.10] ----------------------------------------

# Etiqueta LaTeX: fig:02-medicos-por-cien-mil-habitantes-barras.
#
# En este dataset cada fila es un territorio y el recuento de médicos ya
# viene calculado. Con datos agregados no sirve geom_bar(), que contaría
# filas; hay que usar geom_col() (o geom_bar(stat = "identity")), que toma la
# altura de la barra de una columna del tibble.
#
# La conversión a factor de la comunidad autónoma es la que permite después
# reordenar las barras.
medicos_por_cien_mil_habitantes <-
  read_csv("datasets/medicos_por_100mil_habitantes.csv") |>
  mutate(comunidad_o_ciudad_autonoma = factor(comunidad_o_ciudad_autonoma))

# Los tres paneles representan exactamente las mismas cifras y solo se
# diferencian en el orden de las barras. El orden alfabético es el que
# ggplot2 aplica por defecto y es el menos informativo de los tres.
medicos_por_cien_mil_habitantes_barras_alfabetico <-
  medicos_por_cien_mil_habitantes |>
  ggplot(aes(x = num_medicos, y = comunidad_o_ciudad_autonoma)) +
  geom_bar(stat = "identity", color = AZUL, fill = AZUL, alpha = 1/2) +
  scale_x_continuous(n.breaks = 10) +
  labs(
    x = "#Médicos",
    y = "Comunidad/ciudad autónoma",
    subtitle = "(a) Alfabético"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

# fct_rev() invierte el orden de los niveles del factor, de modo que la lista
# alfabética se lee de arriba abajo.
medicos_por_cien_mil_habitantes_barras_alfabetico_inv <-
  medicos_por_cien_mil_habitantes |>
  ggplot(aes(x = num_medicos, y = fct_rev(comunidad_o_ciudad_autonoma))) +
  geom_col(color = AZUL, fill = AZUL, alpha = 1/2) +
  scale_x_continuous(n.breaks = 10) +
  labs(
    x = "#Médicos",
    y = NULL,
    subtitle = "(b) Alfabético\ninvertido"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

# fct_reorder() ordena los niveles según el número de médicos. Es el orden
# que responde a la pregunta que motiva la figura: ¿qué territorios tienen
# más médicos por habitante?
medicos_por_cien_mil_habitantes_barras_num_medicos <-
  medicos_por_cien_mil_habitantes |>
  ggplot(aes(x = num_medicos,
             y = fct_reorder(comunidad_o_ciudad_autonoma, num_medicos))) +
  geom_col(color = AZUL, fill = AZUL, alpha = 1/2) +
  scale_x_continuous(n.breaks = 10) +
  labs(
    x = "#Médicos",
    y = NULL,
    subtitle = "(c) Por\n#médicos"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

medicos_por_cien_mil_habitantes_barras <-
  (medicos_por_cien_mil_habitantes_barras_alfabetico +
     medicos_por_cien_mil_habitantes_barras_alfabetico_inv +
     medicos_por_cien_mil_habitantes_barras_num_medicos)
guardar_grafica(medicos_por_cien_mil_habitantes_barras,
                "graficas/medicos_por_cien_mil_habitantes_barras.pdf",
                1.2, 0.55)


# 2.5 Variación de una variable numérica según una categórica -----------------

## 2.5.1 Estrategia 1: densidades por cada nivel [Figura 2.11] ----------------

# Etiqueta LaTeX: fig:02-parejas-95-dd.
#
# Ahora se comparan hombres y mujeres, así que el zoom del 95 % se calcula
# sobre el dataset completo, no sobre uno de los sexos.
limite_inf <- quantile(parejas$numero_de_parejas, 0.025)
limite_sup <- quantile(parejas$numero_de_parejas, 0.975)

# Panel (a): asociar color y fill a sexo genera una curva por sexo sobre la
# misma línea base; alpha = 1/4 da la transparencia necesaria para apreciar
# el solape.
parejas_95_ddensidad <- parejas |>
  ggplot(aes(x = numero_de_parejas)) +
  geom_density(aes(color = sexo, fill = sexo), alpha = 1/4) +
  scale_color_manual(values = c(AZUL, ROJO)) +
  scale_fill_manual(values = c(AZUL, ROJO)) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 10) +
  labs(
    x = "Número de parejas",
    y = "Densidad",
    subtitle = "(a) geom_density()",
    color = "Sexo",
    fill = "Sexo"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1)) +
  coord_cartesian(xlim = c(limite_inf, limite_sup))

# Panel (b): geom_density_ridges(), del paquete ggridges, da a cada curva su
# propia línea base, lo que evita el solape a costa de dificultar la
# comparación de alturas. Como el eje vertical ya identifica el sexo, la
# leyenda sobra y se suprime con legend.position.
parejas_95_ddensidad_ridges <- parejas |>
  ggplot(aes(x = numero_de_parejas)) +
  geom_density_ridges(aes(color = sexo, fill = sexo, y = sexo), alpha = 1/4) +
  scale_color_manual(values = c(AZUL, ROJO)) +
  scale_fill_manual(values = c(AZUL, ROJO)) +
  scale_x_continuous(n.breaks = 10) +
  labs(
    x = "Número de parejas",
    y = "Densidad",
    subtitle = "(b) geom_density_ridges()",
    color = "Sexo",
    fill = "Sexo"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1),
        legend.position = "none") +
  coord_cartesian(xlim = c(limite_inf, limite_sup))

parejas_95_dd <- (parejas_95_ddensidad + parejas_95_ddensidad_ridges)
guardar_grafica(parejas_95_dd,
                "graficas/parejas_95_dd.pdf",
                1, 0.3)

## 2.5.2 Estrategia 2: diagramas de caja [Figura 2.13] ------------------------

# Etiqueta LaTeX: fig:02-parejas-dcaja.
#
# El diagrama de caja resume cada distribución en unos pocos estadísticos
# robustos (cuartiles, mediana y bigotes), alineados sobre un eje común. El
# esquema que explica cómo se leen es la Figura 2.12.
parejas_dcaja_con_atipicos <- parejas |>
  ggplot(aes(x = numero_de_parejas, y = sexo)) +
  geom_boxplot(alpha = 1/10) +
  scale_x_continuous(n.breaks = 10) +
  labs(
    x = "Número de parejas",
    y = NULL,
    subtitle = "(a) Con valores atípicos"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

# Los valores atípicos, que se dibujan como puntos sueltos, estiran el eje
# horizontal y aplastan las cajas. outliers = FALSE los oculta y deja ver la
# comparación entre ambos sexos.
parejas_dcaja_sin_atipicos <- parejas |>
  ggplot(aes(x = numero_de_parejas, y = sexo)) +
  geom_boxplot(outliers = FALSE) +
  scale_x_continuous(n.breaks = 10) +
  labs(
    x = "Número de parejas",
    y = NULL,
    subtitle = "(b) Sin valores atípicos"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

parejas_dcaja <- (parejas_dcaja_con_atipicos + parejas_dcaja_sin_atipicos)
guardar_grafica(parejas_dcaja,
                "graficas/parejas_dcaja.pdf",
                1, 0.2)


# 2.6 Covariación de dos variables numéricas ----------------------------------

## 2.6.1 Diagramas de dispersión y rectas de regresión ------------------------

### Color fijo frente a color asociado ----------------------------------------

# Los dos diagramas siguientes contrastan un color fijo, fuera de aes(), con
# un color asociado a la columna sexo, dentro de aes(). La composición no se
# incluye actualmente en el curso: su figura está comentada en tema.tex
# (fig:02-galton-hijos-padres-ddispersion).
galton_hijos_padres_ddispersion_1_color <- galton_hijos |>
  ggplot(aes(x = estatura_padre, y = estatura)) +
  geom_point(alpha = 1/4, color = AZUL) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 10) +
  labs(
    x = "Estatura padre (metros)",
    y = "Estatura hijo/hija (metros)",
    subtitle = "(a) Color fuera de aesthetics"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

galton_hijos_padres_ddispersion_2_colores <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura)) +
  geom_point(aes(color = sexo), alpha = 1/4) +
  scale_color_manual(values = c(AZUL, ROJO)) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 10) +
  labs(
    x = "Estatura padre (metros)",
    y = NULL,
    subtitle = "(b) Color dentro de aesthetics",
    color = "Sexo del hijo/hija"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

galton_hijos_padres_ddispersion <-
  (galton_hijos_padres_ddispersion_1_color +
     galton_hijos_padres_ddispersion_2_colores)
guardar_grafica(galton_hijos_padres_ddispersion,
                "graficas/galton_hijos_padres_ddispersion.pdf",
                1, 0.4)

### Puntos, recta de regresión y diagonal y = x [Figura 2.14.a] ---------------

# Etiqueta LaTeX: fig:02-galton-hijos-padres-regresion.
#
# geom_smooth(method = "lm") añade la recta de regresión, en verde, y
# geom_abline() la diagonal y = x, en amarillo. Comparar ambas es lo que
# revela la regresión a la media: la recta de regresión está menos inclinada
# que la diagonal.
galton_hijos_padres_regresion_1_recta <- galton_hijos |>
  ggplot(aes(x = estatura_padre, y = estatura)) +
  geom_point(color = AZUL, alpha = 1/4) +
  geom_smooth(method = "lm", se = FALSE, color = VERDE) +
  geom_abline(intercept = 0, slope = 1, color = AMARILLO, linetype = "dashed") +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 10) +
  labs(
    x = "Estatura padre (metros)",
    y = "Estatura hijo/hija (metros)",
    subtitle = "(a) Solo hijos varones"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

## 2.6.2 Covariación según una tercera variable categórica --------------------

### 2.6.2.1 Una recta de regresión por categoría [Figura 2.14.b] --------------

# Al declarar color = sexo en el aes() de ggplot(), la capa geom_smooth() lo
# hereda y calcula una recta de regresión por cada sexo, en lugar de una sola
# para toda la muestra.
galton_hijos_padres_regresion_2_rectas <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura, color = sexo)) +
  geom_point(alpha = 1/4) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_color_manual(values = c(AZUL, ROJO)) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 10) +
  labs(
    x = "Estatura padre (metros)",
    y = NULL,
    subtitle = paste0("(b) Rectas separadas para hijos e hijas\n",
                      "incluyendo el  color dentro del\n",
                      "aesthetics de geom_smooth()"),
    color = "Sexo del hijo/hija"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

### 2.6.2.2 Separación de las categorías en facets [Figura 2.14.c] ------------

# facet_grid() reparte las observaciones en tantos diagramas como niveles
# tenga la variable, con ejes comunes. labeller() sustituye los nombres de
# los niveles ("hombre", "mujer") por los rótulos que se quieren mostrar.
galton_hijos_padres_regresion_facet <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura, color = sexo)) +
  geom_point(alpha = 1/4) +
  geom_smooth(method = "lm", se = FALSE) +
  scale_color_manual(values = c(AZUL, ROJO)) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 10) +
  facet_grid(~sexo,
             labeller = labeller(sexo = c(hombre = "Hijos", mujer = "Hijas"))) +
  labs(
    x = "Estatura padre (metros)",
    y = "Estatura hijo/hija (metros)",
    subtitle = "(c) Diagramas separados para hijos e hijas usando facet_grid()",
    color = "Sexo del hijo/hija"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1),
        legend.position = "none")

### Composición de los tres paneles [Figura 2.14] -----------------------------

galton_hijos_padres_regresion <- (
  (galton_hijos_padres_regresion_1_recta |
     galton_hijos_padres_regresion_2_rectas) /
    galton_hijos_padres_regresion_facet
)
guardar_grafica(galton_hijos_padres_regresion,
                "graficas/galton_hijos_padres_regresion.pdf",
                1, 0.8)

## Regresión a la media -------------------------------------------------------

# Versión de la figura anterior centrada en la regresión a la media, con la
# recta de regresión (verde) y la diagonal y = x (marrón) resaltadas sobre la
# nube completa. No se incluye actualmente en el curso: su figura está
# comentada en tema.tex (fig:02-galton-regresion-media).
galton_regresion_media <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura)) +
  geom_point(aes(color = sexo), alpha = 1/4) +
  geom_smooth(method = "lm", se = FALSE, color = VERDE, linewidth = 2) +
  geom_abline(intercept = 0, slope = 1, color = MARRON,
              linewidth = 2) +
  scale_color_manual(values = c(AZUL, ROJO)) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 10) +
  labs(
    x = "Estatura padre (metros)",
    y = "Estatura hijo/hija (metros)",
    color = "Sexo del hijo/hija"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1),
        legend.position = "none")

guardar_grafica(galton_regresion_media,
                "graficas/galton_regresion_media.pdf",
                0.5, 0.8)

## 2.6.3 Correlación: covarianza, Pearson y Spearman --------------------------

### Coeficientes de la muestra de Galton --------------------------------------

# El argumento method elige el coeficiente. Las dos primeras llamadas
# ilustran que ambos son simétricos: intercambiar las variables no altera el
# resultado, primer indicio de que la correlación no implica causalidad. La
# coincidencia entre Pearson (0.26) y Spearman (0.25) indica que la relación
# entre ambas estaturas es lineal, sin curvaturas apreciables.
cor(galton$estatura, galton$estatura_padre, method = "pearson")
cor(galton$estatura_padre, galton$estatura, method = "pearson")
cor(galton$estatura, galton$estatura_padre, method = "spearman")

### 2.6.3.2 Interpretación visual de los coeficientes [Figura 2.15] -----------

# Etiqueta LaTeX: fig:02-correlacion-ddispersion.
#
# Para comparar Pearson y Spearman se generan seis muestras artificiales que
# combinan tres formas de relación (lineal, monótona no lineal y no monótona)
# con dos niveles de ruido (fuerte y débil).

# Fijar la semilla garantiza la reproducibilidad de la figura.
set.seed(1000)
n <- 200

# Variables X independientes. x_mono se construye por tramos para concentrar
# observaciones en la parte alta del recorrido, donde la exponencial crece.
x_lin <- runif(n, 0, 10)
x_mono <- c(runif(100, 0, 12), runif(50, 9, 12), runif(50, 11, 12))
x_par <- runif(n, -5, 5)

# A. Lineal fuerte y débil. La pendiente y la desviación típica del ruido
# determinan cuánta señal sobrevive.
y_lin_fuerte <- 2.5 * x_lin + rnorm(n, mean = 0, sd = 1.5)
y_lin_debil <- 0.05 * x_lin + rnorm(n, mean = 0, sd = 0.5)

# B. No lineal monótona, fuerte y débil (exponencial). Pearson se queda
# corto, pero Spearman la detecta porque la relación sigue siendo monótona.
y_mono_fuerte <- -exp(x_mono) + rnorm(n, mean = 0, sd = 12500)
y_mono_debil <- -exp(x_mono) + rnorm(n, mean = 0, sd = 50000)

# C. No lineal no monótona, fuerte y débil (parabólica). Aquí fallan los dos
# coeficientes: la relación es evidente en el diagrama, pero ni Pearson ni
# Spearman la capturan.
y_nomono_fuerte <- (x_par^2) + rnorm(n, mean = 0, sd = 1.2)
y_nomono_debil <- (x_par^2) + rnorm(n, mean = 0, sd = 10.0)

# Las seis muestras se apilan en un solo tibble, identificadas por la columna
# categoria. Sus niveles se declaran explícitamente para fijar el orden.
df <- tibble(
  x = c(x_lin, x_mono, x_par, x_lin, x_mono, x_par),
  y = c(y_lin_fuerte, y_mono_fuerte, y_nomono_fuerte,
        y_lin_debil, y_mono_debil, y_nomono_debil),
  categoria = factor(
    rep(c("1. Lineal Fuerte", "2. No Lineal Monótona Fuerte",
          "3. No Lineal No Monótona Fuerte", "4. Lineal Débil",
          "5. No Lineal Monótona Débil", "6. No Lineal No Monótona Débil"),
        each = n),
    levels = c("1. Lineal Fuerte", "2. No Lineal Monótona Fuerte",
               "3. No Lineal No Monótona Fuerte", "4. Lineal Débil",
               "5. No Lineal Monótona Débil", "6. No Lineal No Monótona Débil")
  )
)

# Los seis paneles solo se diferencian en los datos, el título y la fórmula
# que ajusta geom_smooth(), así que se factorizan en una función. El subtítulo
# de cada panel muestra sus dos coeficientes, calculados con cor().
crear_grafico_gg <- function(df_sub, titulo, color, formula_obj = y ~ x) {
  # Validación de seguridad por si el filtro da 0 filas
  if (nrow(df_sub) == 0) {
    stop(paste("Error: No hay datos para el título:", titulo,
               "- Revisa que los nombres de las categorías en df$categoria",
               "coincidan exactamente."))
  }

  cor_p <- round(cor(df_sub$x, df_sub$y, method = "pearson"), 2)
  cor_s <- round(cor(df_sub$x, df_sub$y, method = "spearman"), 2)

  ggplot(df_sub, aes(x = x, y = y)) +
    geom_point(color = color, alpha = 1/3) +
    geom_smooth(method = "lm", formula = formula_obj, color = ROJO,
                se = FALSE) +
    scale_y_continuous(labels = label_scientific()) +
    labs(
      title = titulo,
      subtitle = paste0("Pearson: ", cor_p, ", Spearman: ", cor_s),
      x = NULL, y = NULL
    )
}

# A cada panel se le pasa la fórmula que corresponde a la forma de su
# relación: y ~ x para las lineales, y ~ exp(x) para las exponenciales y
# y ~ poly(x, 2) para las parabólicas.
lineal_fuerte <- crear_grafico_gg(
  df[df$categoria == "1. Lineal Fuerte", ],
  "(a) Lineal fuerte", AZUL, y ~ x)
lineal_debil <- crear_grafico_gg(
  df[df$categoria == "4. Lineal Débil", ],
  "(b) Lineal débil", AZUL, y ~ x)
no_lineal_monot_fuerte <- crear_grafico_gg(
  df[df$categoria == "2. No Lineal Monótona Fuerte", ],
  "(c) No lineal monótona fuerte", AZUL, y ~ exp(x))
no_lineal_monot_debil <- crear_grafico_gg(
  df[df$categoria == "5. No Lineal Monótona Débil", ],
  "(d) No lineal monótona débil", AZUL, y ~ exp(x))
no_lineal_no_monot_fuerte <- crear_grafico_gg(
  df[df$categoria == "3. No Lineal No Monótona Fuerte", ],
  "(e) No lineal no monótona fuerte", AZUL, y ~ poly(x, 2))
no_lineal_no_monot_debil <- crear_grafico_gg(
  df[df$categoria == "6. No Lineal No Monótona Débil", ],
  "(f) No lineal no monótona débil", AZUL, y ~ poly(x, 2))

# Despliegue con patchwork
correlacion_ddispersion <- (lineal_fuerte | lineal_debil) /
  (no_lineal_monot_fuerte | no_lineal_monot_debil) /
  (no_lineal_no_monot_fuerte | no_lineal_no_monot_debil)

guardar_grafica(correlacion_ddispersion,
                "graficas/correlacion_ddispersion.pdf",
                1, 0.7)


# 2.7 Covariación de dos variables categóricas --------------------------------

# Etiqueta LaTeX de la figura de la sección:
# fig:02-desarrolladores-ia-amenaza-puesto.
#
# Encuesta a desarrolladores: se cruza el tipo de puesto con la percepción de
# la IA como amenaza para el empleo. Los cuatro paneles muestran las cuatro
# decisiones de diseño posibles sobre los mismos datos.
desarrolladores <- read_csv("datasets/cuestionario_desarrolladores.csv")

## Elección del eje y del relleno [Figuras 2.16.a, 2.16.b y 2.16.c] -----------

# Panel (a): el eje y es la percepción de amenaza y el relleno, el tipo de
# puesto. Responde a "dentro de cada respuesta, ¿qué puestos hay?".
desarrolladores_ia_amenaza_puesto_bar <- desarrolladores |>
  filter(!is.na(tipo_puesto) & !is.na(ia_amenaza_empleo)) |>
  ggplot(aes(fill = tipo_puesto, y = ia_amenaza_empleo)) +
  geom_bar() +
  scale_fill_manual(values = c(AZUL, ROJO)) +
  labs(
    title = "(a) Amenaza según el tipo de puesto",
    x = "#Encuestados",
    y = "¿La IA amenaza\ntu empleo?",
    fill = "Tipo de puesto"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

# Panel (b): los mismos datos con los papeles intercambiados. Responde a la
# pregunta inversa, "dentro de cada puesto, ¿qué se responde?".
desarrolladores_puesto_ia_amenaza_bar <- desarrolladores |>
  filter(!is.na(tipo_puesto) & !is.na(ia_amenaza_empleo)) |>
  ggplot(aes(fill = ia_amenaza_empleo, y = tipo_puesto)) +
  geom_bar() +
  scale_fill_manual(values = c(AZUL, ROJO, AMARILLO)) +
  labs(
    title = "(b) Tipo de puesto según amenaza",
    x = "#Encuestados",
    y = "Tipo de puesto",
    fill = "¿La IA amenaza\ntu empleo?"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

# Panel (c): position = "dodge" separa las barras en lugar de apilarlas, lo
# que facilita comparar categoría a categoría.
desarrolladores_puesto_ia_amenaza_dodge_bar <- desarrolladores |>
  filter(!is.na(tipo_puesto) & !is.na(ia_amenaza_empleo)) |>
  ggplot(aes(fill = ia_amenaza_empleo, y = tipo_puesto)) +
  geom_bar(position = "dodge") +
  scale_fill_manual(values = c(AZUL, ROJO, AMARILLO)) +
  labs(
    title = "(c) position = dodge",
    x = "#Encuestados",
    y = "Tipo de puesto",
    fill = "¿La IA amenaza\ntu empleo?"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

## Proporciones en lugar de recuentos [Figura 2.16.d] -------------------------

# Panel (d): position = "fill" normaliza cada barra al 100 %. Se pierde el
# tamaño de cada grupo, pero las proporciones pasan a ser comparables aunque
# los grupos tengan tamaños muy distintos.
desarrolladores_puesto_ia_amenaza_fill_bar <- desarrolladores |>
  filter(!is.na(tipo_puesto) & !is.na(ia_amenaza_empleo)) |>
  ggplot(aes(fill = ia_amenaza_empleo, y = tipo_puesto)) +
  geom_bar(position = "fill") +
  scale_fill_manual(values = c(AZUL, ROJO, AMARILLO)) +
  scale_x_continuous(labels = label_percent()) +
  labs(
    title = "(d) position = fill",
    x = "%Encuestados",
    y = "Tipo de puesto",
    fill = "¿La IA amenaza\ntu empleo?"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

## Composición de los cuatro paneles [Figura 2.16] ----------------------------

desarrolladores_ia_amenaza_puesto <- (
  desarrolladores_ia_amenaza_puesto_bar |
    desarrolladores_puesto_ia_amenaza_bar
) /
  (
    desarrolladores_puesto_ia_amenaza_dodge_bar |
      desarrolladores_puesto_ia_amenaza_fill_bar
  )

guardar_grafica(desarrolladores_ia_amenaza_puesto,
                "graficas/desarrolladores_ia_amenaza_puesto.pdf",
                1.25, 0.5)
