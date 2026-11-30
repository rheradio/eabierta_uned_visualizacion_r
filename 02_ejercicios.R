# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  BLOQUE 2. EJERCICIOS DE AUTOEVALUACIÓN
#
#  "Visualización avanzada de datos estadísticos con R"
#  Curso de Enseñanza Abierta, UNED
#  R. Heradio Gil
#
#  Este fichero recoge el código de los diez ejercicios de autoevaluación del
#  Bloque 2 (Sección 2.10). El código del bloque propiamente dicho está en 02.R.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  CÓMO NAVEGAR ENTRE EL CURSO Y ESTE FICHERO
#
#  Cada ejercicio del curso aparece en dos lugares
#    * El enunciado, en la Sección 2.10 del Bloque 2.
#    * La solución, en el Apéndice A (Solucionario), Sección A.2.
#
#  Del curso al código
#    Cada comentario de sección reproduce el número y el título del ejercicio:
#    para localizar el código del Ejercicio 2.4, basta con buscar aquí
#    "Ejercicio 2.4". Dentro de cada ejercicio, los subapartados llevan la
#    misma letra o el mismo número que en el enunciado.
#
#  Del código al curso
#    El número que encabeza cada fragmento es el del ejercicio, de modo que el
#    enunciado y la solución se localizan por ese mismo número en los dos
#    lugares indicados arriba. La tabla de figuras de más abajo dice, además,
#    a qué ejercicio corresponde cada PDF. La solución del Apéndice A es donde
#    se comentan los resultados; los comentarios de este fichero solo los
#    resumen.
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
#      2.1       Media y rango del salario, un resumen engañoso
#      2.2       Mediana y zoom interpercentílico del salario
#      2.3       Diagramas de caja del salario según el nivel de estudios
#      2.4       Correlación entre salario y años de experiencia
#      2.5       Cálculo manual del coeficiente de Spearman
#      2.6       Situación laboral según el nivel de estudios
#      2.7       Reducción de la dimensionalidad con la diferencia de
#                estaturas
#      2.8       La IA ante tareas complejas
#      2.9       Visualización mixta con densidades marginales
#      2.10      Visualización mixta con cajas marginales
#
#    Datos que se leen
#      datasets/cuestionario_desarrolladores.csv ... Ejercicios 2.1 a 2.4,
#                                                    2.6 y 2.8
#      datasets/galton.csv ......................... Ejercicios 2.7, 2.9 y 2.10
#
#    Figuras que se generan
#      graficas/salario_global.pdf ................. Ejercicio 2.1
#      graficas/salario_zoom.pdf ................... Ejercicio 2.2
#      graficas/salario_nivel_estudios.pdf ......... Ejercicio 2.3
#      graficas/salario_annios.pdf ................. Ejercicio 2.4
#      graficas/desarrolladores_sit_lab_nivel_estudios.pdf ..... Ejercicio 2.6
#      graficas/galton_reducido.pdf ................ Ejercicio 2.7
#      graficas/ia_tareas_complejas.pdf ............ Ejercicio 2.8
#      graficas/galton_mixto_densidad.pdf .......... Ejercicio 2.9
#      graficas/galton_mixto_caja.pdf .............. Ejercicio 2.10
#      graficas/galton_hijos_padres_ddispersion_left.pdf ....... paso
#                                                    intermedio del
#                                                    Ejercicio 2.9; no se
#                                                    incluye actualmente en
#                                                    el curso
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


# Preparación del entorno -----------------------------------------------------

# Instala (solo la primera vez) y carga los paquetes del curso, y define las
# constantes compartidas por todo el código: los colores (AZUL, ROJO,
# AMARILLO), las formas de los puntos y la función guardar_grafica(grafica,
# archivo, prop_ancho_pagina, prop_altura), que guarda la figura en PDF con la
# anchura indicada como proporción del ancho de página del curso y la altura
# como proporción de esa anchura.
source("paquetes_y_constantes/paquetes.R")
source("paquetes_y_constantes/constantes.R")


# Ejercicio 2.1: Media y rango del salario, un resumen engañoso ---------------

# Los cuatro apartados aplican a la variable salario_declarado el resumen más
# inmediato que cabe imaginar (tamaño, media, rango y diagrama de densidad)
# para comprobar, acto seguido, lo poco que ese resumen dice en una
# distribución fuertemente asimétrica.
#
# Los tres filtros se quedan con los encuestados que residen en España, han
# declarado su salario y lo han hecho en euros. Como se discute en el
# solucionario, cada filtro estrecha la muestra y aleja el resultado de la
# población de partida.
desarrolladores_espanoles <-
  read_csv("datasets/cuestionario_desarrolladores.csv") |>
  filter(pais == "España") |>
  filter(!is.na(salario_declarado)) |>
  filter(moneda == "EUR (euro)")

## a) Tamaño de la muestra ----------------------------------------------------

nrow(desarrolladores_espanoles)

## b) Media del salario -------------------------------------------------------

mean(desarrolladores_espanoles$salario_declarado)

## c) Rango: salario mínimo y máximo ------------------------------------------

# El mínimo, 0 euros, es la clave del ejercicio: no es un salario bajo, sino
# un valor ausente disfrazado de número, que ni read_csv() ni el filtro de NA
# pueden detectar.
range(desarrolladores_espanoles$salario_declarado)

## d) Diagrama de densidad del salario ----------------------------------------

# Al tener que abarcar el eje x hasta los 450 000 euros para dar cabida a unas
# pocas observaciones, la curva comprime toda la información relevante contra
# el margen izquierdo.
salario_global <- desarrolladores_espanoles |>
  ggplot(aes(x = salario_declarado)) +
  geom_density(color = AZUL, fill = AZUL, alpha = 1/4) +
  scale_x_continuous(n.breaks = 10) +
  labs(
    x = "Salario declarado (euros)",
    y = "Densidad"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))
guardar_grafica(salario_global, "graficas/salario_global.pdf", 0.7, 0.3)


# Ejercicio 2.2: Mediana y zoom interpercentílico del salario -----------------

# Los dos defectos detectados en el Ejercicio 2.1, una media arrastrada por
# los extremos y una figura ilegible, se corrigen con dos herramientas del
# bloque: la mediana y el zoom sobre el intervalo interpercentílico
# (Sección 2.3.6.3).

## a) Mediana del salario -----------------------------------------------------

# La mediana queda unos 8 000 euros por debajo de la media. Esa distancia
# entre ambas es la huella de la asimetría.
median(desarrolladores_espanoles$salario_declarado)

## b) Percentiles P10 y P90 ---------------------------------------------------

limite_inf <- quantile(desarrolladores_espanoles$salario_declarado, 0.1)
limite_inf
limite_sup <- quantile(desarrolladores_espanoles$salario_declarado, 0.9)
limite_sup

## c) Diagrama de densidad con zoom sobre el 80 % central ---------------------

# coord_cartesian() se limita a recortar la ventana de visualización: la curva
# se sigue estimando sobre los 555 salarios. Usar xlim() en su lugar
# descartaría las observaciones de las colas y cambiaría la curva.
salario_zoom <- desarrolladores_espanoles |>
  ggplot(aes(x = salario_declarado)) +
  geom_density(color = AZUL, fill = AZUL, alpha = 1/4) +
  coord_cartesian(xlim = c(limite_inf, limite_sup)) +
  scale_x_continuous(n.breaks = 10) +
  labs(
    x = "Salario declarado (euros)",
    y = "Densidad"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))
guardar_grafica(salario_zoom, "graficas/salario_zoom.pdf", 0.7, 0.3)


# Ejercicio 2.3: Diagramas de caja del salario según el nivel de estudios -----

# Primera variable explicativa: el nivel de estudios. Al cruzar una variable
# numérica con una categórica de ocho niveles, el diagrama de caja gana al de
# densidad, porque resume cada grupo en cinco estadísticos sobre un eje común
# en lugar de superponer ocho curvas (Sección 2.5.2).

## Encuestados que declararon su nivel de estudios ----------------------------

desarrolladores_espanoles <- desarrolladores_espanoles |>
  filter(!is.na(nivel_estudios))

## Orden de los niveles: de la titulación más baja a la más alta --------------

# nivel_estudios es una variable ordinal, así que sus niveles se declaran
# explícitamente en la escala de titulación; si se dejara como texto, ggplot2
# la ordenaría alfabéticamente. La categoría "Otros" es residual y su posición
# en la escala es necesariamente arbitraria.
desarrolladores_espanoles <- desarrolladores_espanoles |>
  mutate(nivel_estudios = factor(
    nivel_estudios,
    levels = c("Primaria", "Secundaria", "Ciclo formativo superior",
               "Otros", "Universitarios sin titular", "Grado",
               "Máster", "Doctorado o título profesional")
  ))

## Diagramas de caja horizontales, sin valores atípicos -----------------------

# Las cajas se disponen en horizontal para que las etiquetas de los ocho
# niveles no se solapen, y outliers = FALSE evita que los salarios de hasta
# 450 000 euros estiren el eje y aplasten las cajas contra el origen.
salario_nivel_estudios <- desarrolladores_espanoles |>
  ggplot(aes(x = salario_declarado, y = nivel_estudios)) +
  geom_boxplot(outliers = FALSE) +
  scale_x_continuous(n.breaks = 10) +
  labs(
    x = "Salario declarado (euros)",
    y = "Nivel de estudios"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

guardar_grafica(salario_nivel_estudios, "graficas/salario_nivel_estudios.pdf",
                0.6, 0.6)


# Ejercicio 2.4: Correlación entre salario y años de experiencia --------------

# Segunda variable explicativa: los años de experiencia, esta vez numérica.
#
# El dataset se vuelve a leer desde cero, de modo que el filtrado por nivel de
# estudios del Ejercicio 2.3 no se arrastra hasta aquí. A los tres filtros del
# Ejercicio 2.1 se añade uno más, el de quienes declararon su experiencia, con
# lo que la muestra queda en 550 encuestados.
desarrolladores_espanoles <-
  read_csv("datasets/cuestionario_desarrolladores.csv") |>
  filter(pais == "España") |>
  filter(!is.na(salario_declarado)) |>
  filter(moneda == "EUR (euro)") |>
  filter(!is.na(anios_experiencia))

## 1) Descarte de los salarios fuera del intervalo de P10 a P90 ---------------

# Atención a la diferencia con el Ejercicio 2.2: allí coord_cartesian() solo
# ajustaba el zoom y la curva seguía calculándose sobre toda la muestra; aquí
# filter() elimina de verdad 100 observaciones, de manera que la recta de
# regresión y los coeficientes se calculan sobre las 450 restantes. Es una
# decisión metodológica que debe declararse.
#
# Los percentiles se recalculan sobre esta muestra de 550, no sobre la de 555
# del Ejercicio 2.2.
limite_inf <- quantile(desarrolladores_espanoles$salario_declarado, 0.1)
limite_inf
limite_sup <- quantile(desarrolladores_espanoles$salario_declarado, 0.9)
limite_sup

desarrolladores_espanoles <- desarrolladores_espanoles |>
  filter(salario_declarado >= limite_inf) |>
  filter(salario_declarado <= limite_sup)

## 2) Salario en función de la experiencia, con recta de regresión ------------

salario_annios <- desarrolladores_espanoles |>
  ggplot(aes(x = anios_experiencia, y = salario_declarado)) +
  geom_point(alpha = 1/4, color = AZUL) +
  geom_smooth(method = "lm", se = FALSE, color = ROJO) +
  scale_x_continuous(n.breaks = 10) +
  labs(
    x = "Años de experiencia",
    y = "Salario declarado (euros)"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

guardar_grafica(salario_annios, "graficas/salario_annios.pdf", 0.6, 0.6)

## 3) Coeficientes de correlación de Pearson y de Spearman --------------------

# Ambos resultan modestos (0.31 y 0.40): la experiencia se asocia al salario,
# pero deja sin explicar la mayor parte de su variabilidad. Que Spearman
# supere a Pearson apunta a una relación monótona pero no estrictamente
# lineal.
cor(desarrolladores_espanoles$salario_declarado,
    desarrolladores_espanoles$anios_experiencia,
    method = "pearson")

cor(desarrolladores_espanoles$salario_declarado,
    desarrolladores_espanoles$anios_experiencia,
    method = "spearman")


# Ejercicio 2.5: Cálculo manual del coeficiente de Spearman -------------------

# Los apartados a) y b) se resuelven con lápiz y papel sobre la Tabla 2.3 del
# enunciado; aquí solo se recoge el código de los apartados c) y d). Los
# datos son los ocho desarrolladores ficticios de esa tabla: experiencia en
# años y salario bruto anual en miles de euros.
x <- c(1, 2, 3, 4, 6, 9, 14, 30)
y <- c(22, 30, 28, 40, 47, 55, 52, 58)

## c) Comprobación en R del cálculo hecho a mano ------------------------------

# rank() devuelve la posición de cada observación dentro de su variable, es
# decir, las dos columnas de rangos calculadas a mano.
rank(x)
rank(y)

# Las dos llamadas siguientes confirman la definición del coeficiente:
# calcular Spearman sobre los datos equivale a calcular Pearson sobre sus
# rangos. Ambas devuelven 0.952381, que es la fracción 20/21 obtenida a mano.
cor(x, y, method = "spearman")
cor(rank(x), rank(y), method = "pearson")

# Pearson sobre los datos originales se queda en 0.7733, muy por debajo,
# porque la relación es monótona pero no lineal: la curva se aplana hacia la
# derecha y la observación de 30 años pesa desproporcionadamente.
cor(x, y, method = "pearson")

## d) El efecto de los empates ------------------------------------------------

# Al redondear los salarios a la decena de miles aparecen tres parejas de
# valores repetidos. rank() resuelve cada empate asignando el rango medio de
# las posiciones en disputa (2.5, 5.5 y 7.5), y el coeficiente baja de 0.9524
# a 0.9335: igualar salarios que antes quedaban ordenados elimina parte del
# orden sobre el que se apoya Spearman.
y_redondeado <- c(20, 30, 30, 40, 50, 60, 50, 60)
rank(y_redondeado)
cor(x, y_redondeado, method = "spearman")
cor(rank(x), rank(y_redondeado), method = "pearson")


# Ejercicio 2.6: Situación laboral según el nivel de estudios -----------------

# El mismo nivel de estudios del Ejercicio 2.3, ahora cruzado con una segunda
# variable categórica: la situación laboral. Se usa la encuesta completa y no
# solo los participantes españoles, porque repartir 555 observaciones entre
# ocho niveles dejaba grupos demasiado pequeños.
#
# De las seis respuestas posibles se conservan las tres relacionadas con el
# mercado laboral y se descartan "Estudiante", "Jubilado" y "Prefiere no
# decirlo", que no informan sobre tener o no empleo.
desarrolladores <- read_csv("datasets/cuestionario_desarrolladores.csv") |>
  filter(!is.na(nivel_estudios)) |>
  filter(!is.na(situacion_laboral)) |>
  filter(situacion_laboral != "Prefiere no decirlo") |>
  filter(situacion_laboral != "Estudiante") |>
  filter(situacion_laboral != "Jubilado")

## Orden de los niveles de estudios: el de la escala de titulación ------------

desarrolladores <- desarrolladores |>
  mutate(nivel_estudios = factor(
    nivel_estudios,
    levels = c("Primaria", "Secundaria", "Ciclo formativo superior",
               "Otros", "Universitarios sin titular", "Grado",
               "Máster", "Doctorado o título profesional")
  ))

## Orden de la situación laboral: por legibilidad de la figura ----------------

# situacion_laboral es nominal, así que su orden no viene dado por los datos,
# sino por la percepción: en un diagrama de barras apiladas solo los segmentos
# pegados a los bordes se comparan con precisión de una barra a otra. Situar
# "Empleado" y "Desempleado" en los extremos de levels los lleva a los
# márgenes izquierdo y derecho, y deja "Autónomo" en el centro.
desarrolladores <- desarrolladores |>
  mutate(situacion_laboral = factor(
    situacion_laboral,
    levels = c("Desempleado", "Autónomo", "Empleado")
  ))

## Barras apiladas normalizadas al 100 % --------------------------------------

# Los grupos son de tamaños muy dispares (18 600 graduados frente a 393
# personas con estudios primarios), de modo que los recuentos absolutos
# impedirían compararlos. position = "fill" convierte cada barra en
# proporciones y equipara los grupos (Sección 2.7).
desarrolladores_sit_lab_nivel_estudios <- desarrolladores |>
  ggplot(aes(fill = situacion_laboral, y = nivel_estudios)) +
  geom_bar(position = "fill") +
  scale_fill_manual(values = c(ROJO, AZUL, AMARILLO)) +
  scale_x_continuous(labels = label_percent()) +
  labs(
    x = "%Encuestados",
    y = "Nivel de estudios",
    fill = "Situación laboral"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

guardar_grafica(desarrolladores_sit_lab_nivel_estudios,
                "graficas/desarrolladores_sit_lab_nivel_estudios.pdf", 1, 0.4)


# Ejercicio 2.7: Reducción de la dimensionalidad ------------------------------

# Título completo en el curso: "Reducción de la dimensionalidad con la
# diferencia de estaturas".
#
# Se sustituyen dos variables (estatura del hijo y del padre) por una sola
# variable sintética, su diferencia, de modo que lo que exigía un diagrama de
# dispersión cabe ahora en una curva de densidad.
galton_hijos <- read_csv("datasets/galton.csv") |>
  filter(sexo == "hombre")

galton_hijos <- galton_hijos |>
  mutate(diferencia = estatura - estatura_padre)

## Diagrama de densidad de la nueva variable ----------------------------------

# geom_vline() marca el cero, que es la referencia que da sentido a la figura:
# la curva resulta unimodal, casi simétrica y centrada ahí, señal de que el
# hijo promedio no difiere de su padre.
#
# Lo que se gana es la lectura inmediata de cuánto varía la estatura entre
# generaciones; lo que se pierde es la escala absoluta, y con ella la
# regresión a la media: una diferencia de -5 cm cuenta igual para un padre de
# 1.60 m que para uno de 1.90 m.
galton_reducido <- galton_hijos |>
  ggplot(aes(x = diferencia)) +
  geom_density(color = AZUL, fill = AZUL, alpha = 1/4) +
  geom_vline(xintercept = 0, color = ROJO, linetype = "dashed") +
  scale_x_continuous(n.breaks = 10) +
  labs(
    x = "Diferencia estatura hijo - estatura padre (metros)",
    y = "Densidad"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

guardar_grafica(galton_reducido, "graficas/galton_reducido.pdf", 1, 0.3)


# Ejercicio 2.8: La IA ante tareas complejas ----------------------------------

# Se descartan quienes no respondieron y quienes eligieron la sexta opción,
# "No la usa para tareas complejas o no lo sabe", porque no expresa una
# valoración del rendimiento.
#
# El apartado b) aparece antes que el a) porque el orden de los niveles
# debe fijarse antes de dibujar el diagrama.
desarrolladores <- read_csv("datasets/cuestionario_desarrolladores.csv") |>
  filter(!is.na(ia_tareas_complejas)) |>
  filter(ia_tareas_complejas != "No la usa para tareas complejas o no lo sabe")

## b) Orden de las categorías: el de la escala de valoración ------------------

# ia_tareas_complejas es ordinal. Reordenar las barras por frecuencia con
# fct_reorder(), como se hizo en la Sección 2.4.3, destruiría aquí la escala e
# intercalaría "Muy buena" entre valoraciones desfavorables. Al importarse
# como texto, ggplot2 la ordenaría alfabéticamente, así que hay que declarar
# los niveles explícitamente.
desarrolladores <- desarrolladores |>
  mutate(ia_tareas_complejas = factor(
    ia_tareas_complejas,
    levels = c("Muy mala", "Mala", "Ni buena ni mala", "Buena, sin más",
               "Muy buena")
  ))

## a) Diagrama de barras horizontal -------------------------------------------

# Para una sola variable categórica, el diagrama de barras es la opción
# natural; se descarta el de tarta porque los ángulos se comparan peor y
# carece de una línea base que refleje el orden de la escala. Las barras van
# en horizontal para que las etiquetas no se solapen y, como el eje y crece
# hacia arriba, "Muy mala" queda abajo y "Muy buena", arriba.
ia_tareas_complejas <- desarrolladores |>
  ggplot(aes(y = ia_tareas_complejas)) +
  geom_bar(fill = AZUL, width = 0.5) +
  labs(
    x = "#Desarrolladores",
    y = NULL
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

guardar_grafica(ia_tareas_complejas, "graficas/ia_tareas_complejas.pdf",
                0.7, 0.3)


# Ejercicio 2.9: Visualización mixta con densidades marginales ----------------

# La figura se construye en dos etapas: primero el diagrama de dispersión, que
# en lugar de mostrarse se asigna a una variable, y después la llamada a
# ggMarginal(), que le añade una densidad en cada margen.
galton <- read_csv("datasets/galton.csv")

## Etapa 1: el diagrama de dispersión -----------------------------------------

# legend.position = "left" traslada la leyenda al lado izquierdo para dejar
# despejado el margen derecho, que es donde después se dibujará la densidad de
# la variable del eje y.
galton_ddispersion <- galton |>
  ggplot(aes(x = estatura_padre, y = estatura)) +
  geom_point(aes(color = sexo), alpha = 1/4) +
  scale_color_manual(values = c(AZUL, ROJO)) +
  scale_x_continuous(n.breaks = 10) +
  scale_y_continuous(n.breaks = 10) +
  labs(
    x = "Estatura padre (metros)",
    y = "Estatura hijo (metros)",
    color = "Sexo"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1),
        legend.position = "left")

# Este paso intermedio se guarda aparte porque el enunciado lo muestra como
# pista, aunque la figura no llega a incluirse en el curso.
guardar_grafica(galton_ddispersion,
                "graficas/galton_hijos_padres_ddispersion_left.pdf",
                0.7, 0.7)

## Etapa 2: los márgenes con ggMarginal() -------------------------------------

# ggExtra no forma parte de tidyverse; paquetes_y_constantes/paquetes.R ya lo
# instala y lo carga, pero la llamada explícita a library() se conserva porque
# así aparece en el solucionario.
library("ggExtra")

# type = "density" elige la representación marginal, y groupColour y groupFill
# propagan a los márgenes la agrupación por sexo declarada en el aes() del
# diagrama de dispersión; sin ellos, cada margen dibujaría una única curva que
# fundiría ambos sexos.
#
# El objeto devuelto es de clase ggExtraPlot, no de ggplot2, de modo que ya no
# admite añadirle capas con +: cualquier ajuste debe hacerse antes, sobre
# galton_ddispersion.
galton_mixto_densidad <- ggMarginal(
  galton_ddispersion,
  type = "density",
  groupColour = TRUE, groupFill = TRUE
)

guardar_grafica(galton_mixto_densidad, "graficas/galton_mixto_densidad.pdf",
                0.7, 0.7)


# Ejercicio 2.10: Visualización mixta con cajas marginales --------------------

# Sobre el mismo diagrama de dispersión del ejercicio anterior solo cambia el
# valor de type.
#
# El cambio gana en precisión y pierde en detalle: las cajas dan de forma
# inmediata la mediana y los cuartiles de cada grupo, pero ocultan la forma de
# la distribución, que las densidades sí revelan.
galton_mixto_caja <- ggMarginal(
  galton_ddispersion,
  type = "boxplot",
  groupColour = TRUE, groupFill = TRUE
)

guardar_grafica(galton_mixto_caja, "graficas/galton_mixto_caja.pdf", 0.7, 0.7)
