# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  BLOQUE 3. TRANSFORMACIÓN DE DATOS
#
#  "Visualización avanzada de datos estadísticos con R"
#  Curso de Enseñanza Abierta, UNED
#  R. Heradio Gil
#
#  Este fichero recoge el código del Bloque 3. El de los ejercicios de
#  autoevaluación (Sección 3.10) se encuentra en 03_ejercicios.R.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  CÓMO NAVEGAR ENTRE EL CURSO Y ESTE FICHERO
#
#  Del curso al código
#    Cada comentario de sección reproduce el número y el título de la sección
#    del curso a la que corresponde. Para localizar el código de la Sección
#    3.4.2 del curso, basta con buscar aquí "3.4.2 Resumen de grupos".
#
#  Del código al curso
#    Los títulos numerados remiten a la sección del curso que lleva ese
#    número, cuyo enunciado reproducen (abreviado cuando es muy largo); los
#    títulos sin número describen un paso interno de la sección numerada que
#    los precede. Cuando un fragmento genera una figura del curso, su título
#    termina con la referencia entre corchetes, por ejemplo [Figura 3.2], y el
#    comentario que abre el fragmento indica la etiqueta LaTeX de la figura
#    (fig:03-split-apply-combine). Buscando esa etiqueta en
#    bloque_3/03_transformacion_datos/tema.tex se llega al
#    punto exacto del texto que explica el código.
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
#      3.1    Los verbos de dplyr
#      3.2    Verbos sobre filas
#      3.3    Verbos sobre columnas ....................... Figura 3.1
#      3.4    Verbos sobre grupos ......................... Figura 3.2
#      3.5    Poner en orden los datos con tidyr .......... Figura 3.3
#      3.6    Alargar una tabla con pivot_longer() ........ Figura 3.6
#      3.7    Ensanchar una tabla con pivot_wider() ....... Figura 3.9
#
#    Datos que se leen
#      datasets/cuestionario_desarrolladores.csv .. encuesta a desarrolladores
#                                                   (Stack Overflow 2025)
#      datasets/medicos_por_100mil_habitantes.csv . médicos por cada cien mil
#                                                   habitantes y territorio
#
#    Figuras que se generan
#      graficas/select_vs_dolar.pdf ....... Figura 3.1
#      graficas/split_apply_combine.pdf ... Figura 3.2
#      graficas/datos_ordenados.pdf ....... Figura 3.3
#      graficas/pivot_longer.pdf .......... Figura 3.6
#      graficas/pivot_wider.pdf ........... Figura 3.9
#      graficas/dplyr_verbos.pdf .......... sin uso: su \begin{figure} está
#                                           comentado en tema.tex
#
#    Las Figuras 3.4, 3.5, 3.7 y 3.8 del curso (impacto, impacto_largo,
#    beneficios_largo y beneficios_ancho) no se generan aquí.
#
#    Las figuras de este fichero son esquemas: tablas dibujadas como rejillas
#    de celdas para explicar qué hace cada verbo. No representan datos, sino
#    mecánica, y por eso se construyen con geom_tile() y geom_text() en lugar
#    de con los geom_ habituales del Bloque 2.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Preparación del entorno -----------------------------------------------------

source("paquetes_y_constantes/paquetes.R")
source("paquetes_y_constantes/constantes.R")

# Utilidades para dibujar los esquemas ----------------------------------------
#
# Los seis esquemas del bloque son tablas dibujadas como rejillas de celdas. En
# lugar de repetir el mismo geom_tile()/geom_text() seis veces, se definen aquí
# unos pocos ayudantes: esquema() construye el data frame de celdas a partir de
# una matriz de texto, capa_tabla() lo convierte en las capas de ggplot2 que lo
# pintan, flecha(), rotulo() y muestra() añaden las anotaciones, y lienzo() y
# guardar_esquema() fijan el tamaño del dibujo.

## Medidas en centímetros -----------------------------------------------------

# Las coordenadas de los esquemas son centímetros sobre el papel: lienzo() crea
# un lienzo de ancho × alto cm sin márgenes y guardar_esquema() guarda el PDF
# con ese mismo tamaño. El curso inserta cada PDF a su tamaño natural, así que
# los textos se imprimen con el cuerpo con el que se dibujan y el ancho de cada
# columna puede elegirse sabiendo cuánto ocupa su texto más largo.
ANCHO_TEXTO <- 16   # ancho de la caja de texto del curso
TAM <- 9.46 / .pt   # cuerpo de todos los textos: 9.46 pt, el mismo del bloque
PASO <- 0.6         # distancia entre los centros de dos filas de una tabla

## Colores --------------------------------------------------------------------

# Solo se usan los seis colores del curso. Las celdas llevan versiones claras
# de esos colores, sobre las que el texto en negro se lee con claridad. Se
# obtienen mezclando el color con blanco, igual que azul!30 en LaTeX, y no con
# transparencias: así el PDF no contiene ningún objeto translúcido y ningún
# visor puede alterar el color del texto.
tinte <- function(color, proporcion) {
  m <- proporcion * col2rgb(color) + (1 - proporcion) * 255
  rgb(m[1], m[2], m[3], maxColorValue = 255)
}

VACIO <- tinte(GRIS, 0.10)
ID <- tinte(AZUL, 0.30)
NOM <- tinte(AMARILLO, 0.40)
VAL <- tinte(ROJO, 0.25)
HUECO <- tinte(GRIS, 0.30)

# El texto neutro va en negro, como el del curso: en GRIS parecería atenuado.
TEXTO <- "black"

## Matriz de texto -> data frame de celdas ------------------------------------

# La primera fila de la matriz es la cabecera. (x0, y0) sitúa la esquina
# superior izquierda de la tabla; "anchos" da el ancho de cada columna, e
# "y_fila" permite colocar las filas a otras alturas, medidas desde y0, para
# separar fragmentos.
esquema <- function(m, x0 = 0, y0 = 0, resalte = NULL,
                    anchos = rep(1, ncol(m)), y_fila = NULL, cabecera = TRUE) {
  centros <- cumsum(anchos) - anchos / 2
  if (is.null(y_fila)) y_fila <- -PASO * (seq_len(nrow(m)) - 0.5)
  d <- expand.grid(fila = seq_len(nrow(m)), col = seq_len(ncol(m)))
  d$texto <- m[cbind(d$fila, d$col)]
  d$x <- x0 + centros[d$col]
  d$y <- y0 + y_fila[d$fila]
  d$ancho <- anchos[d$col] - 0.1
  d$cabecera <- cabecera & d$fila == 1
  d$resalte <- if (is.null(resalte)) "" else resalte[cbind(d$fila, d$col)]
  d
}

## Celdas -> capas de ggplot2 -------------------------------------------------

# "colores" asocia a cada valor de resalte su color de relleno; las celdas sin
# resaltar quedan en VACIO. El relleno se guarda ya como color, y lienzo() lo
# pinta tal cual con scale_fill_identity().
capa_tabla <- function(d, colores = character()) {
  d$relleno <- ifelse(d$resalte == "", VACIO, colores[d$resalte])
  list(
    geom_tile(
      data = d,
      aes(x = x, y = y, fill = relleno, width = ancho),
      height = PASO - 0.1
    ),
    geom_text(
      data = d,
      aes(x = x, y = y, label = texto,
          fontface = ifelse(cabecera, "bold", "plain")),
      size = TAM, colour = TEXTO
    )
  )
}

## Anotaciones ----------------------------------------------------------------

flecha <- function(x, y, xend, yend, color = GRIS) {
  annotate("segment", x = x, y = y, xend = xend, yend = yend,
           colour = color, linewidth = 0.5,
           arrow = arrow(length = unit(0.18, "cm"), type = "closed"))
}

# Con hjust = 0 el texto empieza en x; con hjust = 0.5 queda centrado en x.
rotulo <- function(x, y, texto, color = TEXTO, cara = "plain", hjust = 0.5) {
  annotate("text", x = x, y = y, label = texto, size = TAM, colour = color,
           fontface = cara, hjust = hjust, lineheight = 1.1)
}

# Igual que rotulo(), pero en la fuente de \ttfamily del curso y en negrita,
# como los nombres de función del código.
rotulo_codigo <- function(x, y, texto, color = TEXTO, cara = "bold",
                          hjust = 0.5) {
  annotate("text", x = x, y = y, label = texto, size = TAM, colour = color,
           fontface = cara, hjust = hjust, lineheight = 1.1,
           family = FUENTE_CODIGO)
}

# Cuadrado de color para las leyendas dibujadas a mano.
muestra <- function(x, y, color) {
  annotate("tile", x = x, y = y, width = 0.45, height = 0.45, fill = color)
}

## Lienzo y guardado ----------------------------------------------------------

# En un esquema las coordenadas no son magnitudes, así que no se dibujan ejes.
lienzo <- function(ancho, alto) {
  list(
    scale_fill_identity(),
    coord_fixed(xlim = c(0, ancho), ylim = c(-alto, 0), expand = FALSE),
    theme(
      axis.text = element_blank(),
      axis.title = element_blank(),
      axis.ticks = element_blank(),
      axis.ticks.length = unit(0, "pt"),
      panel.grid = element_blank(),
      plot.margin = margin(0, 0, 0, 0)
    )
  )
}

guardar_esquema <- function(grafica, archivo, ancho, alto) {
  guardar_grafica(grafica, archivo, ancho / ANCHO_TEXTO, alto / ancho)
}

# Lectura del cuestionario ----------------------------------------------------

# El cuestionario a desarrolladores es el mismo del Bloque 2, pero ahora se usa
# entero: 49 191 filas y 162 columnas. El curso lo lee dentro de la Sección
# 3.2.1; aquí se lee una sola vez, al principio.
cuestionario <- read_csv("datasets/cuestionario_desarrolladores.csv")

nrow(cuestionario)
ncol(cuestionario)

# 3.1 Los verbos de dplyr -----------------------------------------------------

## Anatomía de una tubería de dplyr [sin uso en el curso] ---------------------

# Etiqueta LaTeX de la figura: fig:03-dplyr-verbos.
#
# Los verbos se agrupan según la parte del tibble sobre la que actúan: filas,
# columnas o grupos de filas. La misma tabla diminuta se dibuja tres veces,
# resaltando en cada caso lo que el grupo de verbos toca.
TABLA_VERBOS <- rbind(
  c("id",  "pais",    "salario"),
  c("61",  "España",  "58000"),
  c("88",  "Francia", "72000"),
  c("120", "España",  "36000"),
  c("127", "Francia", "91000")
)
ANCHOS_VERBOS <- c(1.1, 1.7, 1.6)

# Cada panel es una tabla con su subtítulo encima y sus verbos debajo; x0 es su
# borde izquierdo.
panel_verbos <- function(x0, resalte, colores, verbos, color_verbos,
                         subtitulo) {
  list(
    rotulo(x0, -0.25, subtitulo, cara = "bold", hjust = 0),
    capa_tabla(
      esquema(TABLA_VERBOS, x0 = x0, y0 = -0.6, resalte = resalte,
              anchos = ANCHOS_VERBOS),
      colores
    ),
    rotulo_codigo(x0 + sum(ANCHOS_VERBOS) / 2, -4.25, verbos,
                  color = color_verbos)
  )
}

# Un color distinto para cada fila, en (a), y para cada columna, en (b).
PAL_UNIDADES <- c(u1 = ID, u2 = VAL, u3 = NOM, u4 = tinte(VERDE, 0.30))

# (a) Filas: filter() escoge filas enteras, arrange() las reordena. Cada fila
# de datos lleva su color, porque estos verbos la tratan como una unidad.
resalte_filas <- matrix("", nrow(TABLA_VERBOS), ncol(TABLA_VERBOS))
resalte_filas[2:5, ] <- c("u1", "u2", "u3", "u4")
verbos_filas <- panel_verbos(
  0, resalte_filas, PAL_UNIDADES,
  "filter()  arrange()\nslice_sample()", AZUL,
  "(a) Verbos de filas"
)

# (b) Columnas: mutate() las crea, select() las escoge, rename() las renombra.
# Cada columna, con su cabecera, lleva su color.
resalte_columnas <- matrix("", nrow(TABLA_VERBOS), ncol(TABLA_VERBOS))
resalte_columnas[] <- rep(c("u1", "u2", "u3"), each = nrow(TABLA_VERBOS))
verbos_columnas <- panel_verbos(
  5.8, resalte_columnas, PAL_UNIDADES,
  "mutate()  select()\nrename()", ROJO,
  "(b) Verbos de columnas"
)

# (c) Grupos: group_by() reparte las filas en fragmentos y summarize() resume cada
# fragmento en una sola fila.
resalte_grupos <- matrix("", nrow(TABLA_VERBOS), ncol(TABLA_VERBOS))
resalte_grupos[c(2, 4), ] <- "g1"
resalte_grupos[c(3, 5), ] <- "g2"
verbos_grupos <- panel_verbos(
  11.6, resalte_grupos, c(g1 = ID, g2 = NOM),
  "group_by()\nsummarize()", MARRON,
  "(c) Verbos de grupos"
)

dplyr_verbos <- ggplot() +
  verbos_filas +
  verbos_columnas +
  verbos_grupos +
  lienzo(ANCHO_TEXTO, 4.8)

guardar_esquema(dplyr_verbos, "graficas/dplyr_verbos.pdf", ANCHO_TEXTO, 4.8)

# 3.2 Verbos sobre filas ------------------------------------------------------

## 3.2.1 Selección de filas con filter() --------------------------------------

# Mismo subconjunto que en los ejercicios del Bloque 2: quienes residen en
# España, declararon su salario y lo declararon en euros. Son 555 encuestados.
# El curso vuelve a leer aquí el cuestionario; en este fichero ya se leyó al
# principio.
espanoles <- cuestionario |>
  filter(pais == "España", !is.na(salario_declarado), moneda == "EUR (euro)")

nrow(espanoles)

# Las comas equivalen a unir las condiciones con &, y también a encadenar un
# filter() por condición: los tres tibbles son idénticos.
espanoles_a <- cuestionario |>
  filter(pais == "España" & !is.na(salario_declarado) & moneda == "EUR (euro)")

espanoles_b <- cuestionario |>
  filter(pais == "España") |>
  filter(!is.na(salario_declarado)) |>
  filter(moneda == "EUR (euro)")

identical(espanoles, espanoles_a)
identical(espanoles, espanoles_b)

# Con | cada alternativa repite la comparación completa; %in% nombra la columna
# una sola vez. Las dos tuberías seleccionan las mismas 2406 filas.
cuestionario |>
  filter(pais == "España" | pais == "Francia" | pais == "Portugal")

cuestionario |>
  filter(pais %in% c("España", "Francia", "Portugal"))

## 3.2.2 Ordenación de filas con arrange() ------------------------------------

# arrange() no descarta ninguna fila: solo cambia el orden en que aparecen.
espanoles |> arrange(desc(salario_declarado))

# Ordenando de menor a mayor reaparecen los ceros que el Ejercicio 2.1 ya había
# identificado como ausencias disfrazadas de número. En el curso se muestra
# sobre salarios, la versión reducida a cuatro columnas de la Sección 3.3.2.
salarios <- espanoles |>
  select(id, rol, anios_experiencia, salario_declarado)
salarios |> arrange(salario_declarado)

# Con varias columnas, la segunda deshace los empates de la primera.
espanoles |> arrange(rol, desc(salario_declarado))

## 3.2.3 Extracción de filas con slice_*() ------------------------------------

# El fichero de médicos del Bloque 2 tiene 19 filas y 2 columnas, así que los
# resultados se ven completos en la consola.
medicos <- read_csv("datasets/medicos_por_100mil_habitantes.csv")

# slice_head() y slice_tail() respetan el orden del fichero (el del INE).
# El argumento n debe nombrarse: slice_head(3) produce un error.
medicos |> slice_head(n = 3)
medicos |> slice_tail(n = 2)

# Tras arrange(), las primeras filas son las de valores extremos...
medicos |>
  arrange(desc(num_medicos)) |>
  slice_head(n = 3)

# ...que slice_max() y slice_min() obtienen en un solo paso. Si hubiera
# empates en el corte, los conservarían; with_ties = FALSE lo evita.
medicos |> slice_max(num_medicos, n = 3)
medicos |> slice_min(num_medicos, n = 3)

### Muestras aleatorias con slice_sample() ------------------------------------

# set.seed() fija el punto de partida de la secuencia pseudoaleatoria. La
# segunda muestra continúa la secuencia y sale distinta; al volver a fijar la
# semilla, la tercera repite la primera.
set.seed(2025)
medicos |> slice_sample(n = 3)
medicos |> slice_sample(n = 3)
set.seed(2025)
medicos |> slice_sample(n = 3)

# prop: 19 * 0.25 = 4.75 filas, que se redondean hacia abajo a 4.
set.seed(2025)
medicos |> slice_sample(prop = 0.25)

# Sin reemplazamiento no se pueden obtener más filas de las que hay: n = 25
# devuelve las 19 filas barajadas, sin avisar.
medicos |> slice_sample(n = 25)

# Con reemplazamiento, una fila puede salir varias veces (aquí, la Comunidad
# de Madrid).
set.seed(2025)
medicos |> slice_sample(n = 6, replace = TRUE)

# 3.3 Verbos sobre columnas ---------------------------------------------------

## 3.3.1 Creación de columnas con mutate() ------------------------------------

# El idioma de R base que se usó en la Sección 2.4.3 repite el nombre del
# tibble tres veces por columna y no se puede encadenar.
medicos <- read_csv("datasets/medicos_por_100mil_habitantes.csv")
medicos$comunidad_o_ciudad_autonoma <- factor(medicos$comunidad_o_ciudad_autonoma)
medicos$por_mil <- medicos$num_medicos / 100

# La misma transformación con mutate(): una sola mención del tibble y una
# tubería que se puede seguir alargando.
medicos <- read_csv("datasets/medicos_por_100mil_habitantes.csv") |>
  mutate(
    comunidad_o_ciudad_autonoma = factor(comunidad_o_ciudad_autonoma),
    por_mil = num_medicos / 100
  )

# mutate() añade las columnas nuevas a la derecha; .before y .after las
# colocan donde interese y .keep controla qué se conserva.
espanoles |>
  mutate(salario_mensual = salario_declarado / 12, .keep = "used")

## 3.3.2 Selección de columnas con select() -----------------------------------

# De 162 columnas a cuatro.
salarios <- espanoles |>
  select(id, rol, anios_experiencia, salario_declarado)

salarios

# Los ayudantes evitan enumerar columnas una a una.
espanoles |> select(id, starts_with("salario"))

# Rango con : y negación con !.
espanoles |> select(id:nivel_estudios)
espanoles |> select(!starts_with("respaldo_tecnologia"))
espanoles |> select(where(is.numeric))

### select() frente a $ [Figura 3.1] ------------------------------------------

# Etiqueta LaTeX de la figura: fig:03-select-vs-dolar.
#
# El operador $ extrae una columna y la devuelve suelta, como vector; select()
# se queda con un subconjunto de columnas y devuelve siempre un tibble, aunque
# ese subconjunto tenga una sola columna.
class(espanoles$salario_declarado)
class(espanoles |> select(salario_declarado))

TABLA_SELECT <- rbind(
  c("id",  "pais",    "salario"),
  c("61",  "España",  "58000"),
  c("88",  "Francia", "72000"),
  c("120", "España",  "36000"),
  c("127", "Francia", "91000")
)
resalte_select <- matrix("", nrow(TABLA_SELECT), ncol(TABLA_SELECT))
resalte_select[, 3] <- "s"
ANCHOS_SELECT <- c(1.1, 1.7, 1.6)

# y0 es el borde superior de la tabla.
tabla_origen <- function(y0) {
  capa_tabla(
    esquema(TABLA_SELECT, y0 = y0, resalte = resalte_select,
            anchos = ANCHOS_SELECT),
    c(s = ID)
  )
}

# Los subtítulos combinan la letra del panel, en la fuente del texto, con el
# código, en la de \ttfamily; el código empieza a 0.62 cm, tras "(b) ".
# (a) $ devuelve un vector: se pierde el nombre de la columna y el marco.
select_dolar <- list(
  rotulo(0, -0.25, "(a)", cara = "bold", hjust = 0),
  rotulo_codigo(0.62, -0.25, "espanoles$salario", hjust = 0),
  tabla_origen(-0.6),
  flecha(4.65, -2.1, 5.75, -2.1),
  rotulo_codigo(6.0, -1.85, "[1] 58000 72000 36000 91000", color = AZUL,
                cara = "plain", hjust = 0),
  rotulo(6.0, -2.35, "un vector de 555 números", cara = "italic", hjust = 0)
)

# (b) select() devuelve un tibble, con su cabecera y sus 555 filas.
SALIDA_SELECT <- rbind(c("salario"), c("58000"), c("72000"), c("36000"),
                       c("91000"))
select_tibble <- list(
  rotulo(0, -4.25, "(b)", cara = "bold", hjust = 0),
  rotulo_codigo(0.62, -4.25, "espanoles |> select(salario)", hjust = 0),
  tabla_origen(-4.6),
  flecha(4.65, -6.1, 5.75, -6.1),
  capa_tabla(
    esquema(SALIDA_SELECT, x0 = 6.0, y0 = -4.6,
            resalte = matrix("s", nrow(SALIDA_SELECT), 1), anchos = 1.6),
    c(s = ID)
  ),
  rotulo(8.0, -6.1, "un tibble\nde 555 × 1", cara = "italic", hjust = 0)
)

select_vs_dolar <- ggplot() +
  select_dolar +
  select_tibble +
  lienzo(12, 7.7)

guardar_esquema(select_vs_dolar, "graficas/select_vs_dolar.pdf", 12, 7.7)

## 3.3.3 Renombrado de columnas con rename() ----------------------------------

# rename() conserva todas las columnas y cambia el nombre de las indicadas.
salarios |> rename(salario = salario_declarado, experiencia = anios_experiencia)

# 3.4 Verbos sobre grupos -----------------------------------------------------

# Se dejan fuera quienes no contestaron a la pregunta y la categoría residual
# "A tu elección", que no indica una modalidad concreta de trabajo.
modalidades <- cuestionario |>
  filter(!is.na(trabajo_remoto), trabajo_remoto != "A tu elección")

## 3.4.1 Creación de grupos con group_by() ------------------------------------

# group_by() no cambia ni una celda: solo anota en el tibble cómo hay que
# repartir sus filas. La marca aparece como "# Groups:" al imprimirlo.
modalidades |>
  select(id, trabajo_remoto, salario_anual_usd) |>
  group_by(trabajo_remoto)

## 3.4.2 Resumen de grupos con summarize() ------------------------------------

# Sin na.rm = TRUE, un solo valor ausente contamina el resultado entero.
modalidades |>
  summarize(salario_mediano = median(salario_anual_usd))

# Una fila por grupo, con la mediana y el tamaño de cada uno.
modalidades |>
  group_by(trabajo_remoto) |>
  summarize(
    salario_mediano = median(salario_anual_usd, na.rm = TRUE),
    n = n()
  )

### Dividir, aplicar y combinar [Figura 3.2] ----------------------------------

# Etiqueta LaTeX de la figura: fig:03-split-apply-combine.
#
# group_by() divide, summarize() aplica el cálculo a cada fragmento y reúne los
# resultados en una tabla con una fila por grupo.
PAL_GRUPOS <- c(pres = VAL, hib = NOM, rem = ID)
ANCHOS_GRUPOS <- c(3.05, 1.85)
ANCHOS_BLOQUES <- c(2.1, 1.4)

GRUPOS_ORIGEN <- rbind(
  c("trabajo_remoto", "salario"),
  c("Remoto",         "61256"),
  c("Presencial",     "46406"),
  c("Híbrido",        "72958"),
  c("Remoto",         "88492"),
  c("Presencial",     "31000"),
  c("Híbrido",        "80966")
)
resalte_origen <- matrix("", 7, 2)
resalte_origen[c(2, 5), ] <- "rem"
resalte_origen[c(3, 6), ] <- "pres"
resalte_origen[c(4, 7), ] <- "hib"

# Las mismas filas, ya repartidas. Los huecos entre fragmentos son lo que hace
# visible que se trata de tres grupos independientes, y dejan sitio al rótulo
# de las flechas de aplicar, que no cabe entre las tablas.
GRUPOS_BLOQUES <- rbind(
  c("Presencial", "46406"), c("Presencial", "31000"),
  c("Híbrido",    "72958"), c("Híbrido",    "80966"),
  c("Remoto",     "61256"), c("Remoto",     "88492")
)
resalte_bloques <- matrix(
  rep(c("pres", "pres", "hib", "hib", "rem", "rem"), 2), 6, 2
)
y_bloques <- c(-1.7, -2.3, -3.7, -4.3, -5.7, -6.3)

GRUPOS_RESULTADO <- rbind(
  c("trabajo_remoto", "mediana"),
  c("Presencial",     "46406"),
  c("Híbrido",        "76962"),
  c("Remoto",         "74874")
)
resalte_resultado <- matrix("", 4, 2)
resalte_resultado[2, ] <- "pres"
resalte_resultado[3, ] <- "hib"
resalte_resultado[4, ] <- "rem"

# Cada fila de la tabla resultado queda a la altura del centro de su fragmento.
split_apply_combine <- ggplot() +
  rotulo_codigo(0, -0.25,
                "group_by(trabajo_remoto) |> summarize(mediana = median(salario))",
                hjust = 0) +
  capa_tabla(
    esquema(GRUPOS_ORIGEN, y0 = -1.9, resalte = resalte_origen,
            anchos = ANCHOS_GRUPOS),
    PAL_GRUPOS
  ) +
  flecha(5.05, -4.0, 6.3, -4.0, color = AZUL) +
  rotulo(5.675, -3.6, "dividir", color = AZUL, cara = "italic") +
  capa_tabla(
    esquema(GRUPOS_BLOQUES, x0 = 6.45, resalte = resalte_bloques,
            anchos = ANCHOS_BLOQUES, y_fila = y_bloques, cabecera = FALSE),
    PAL_GRUPOS
  ) +
  flecha(10.1, -2.0, 10.95, -2.0, color = AZUL) +
  flecha(10.1, -4.0, 10.95, -4.0, color = AZUL) +
  flecha(10.1, -6.0, 10.95, -6.0, color = AZUL) +
  # "aplicar" y "median()" van en fuentes distintas; juntos ocupan unos 3 cm,
  # centrados sobre el hueco entre los fragmentos y la tabla resultado.
  rotulo(9.0, -3.0, "aplicar", color = AZUL, cara = "italic", hjust = 0) +
  rotulo_codigo(10.28, -3.0, "median()", color = AZUL, hjust = 0) +
  capa_tabla(
    esquema(GRUPOS_RESULTADO, x0 = 11.1, resalte = resalte_resultado,
            anchos = ANCHOS_GRUPOS, y_fila = c(-1.4, -2.0, -4.0, -6.0)),
    PAL_GRUPOS
  ) +
  rotulo(13.55, -0.75, "combinar", color = AZUL, cara = "italic") +
  lienzo(ANCHO_TEXTO, 6.65)

guardar_esquema(split_apply_combine, "graficas/split_apply_combine.pdf",
                ANCHO_TEXTO, 6.65)

## 3.4.3 Agrupación por varias variables --------------------------------------

# Con dos variables de agrupación, summarize() devuelve una fila por cada
# combinación observada y avisa de que ha quitado una capa de agrupación.
modalidades |>
  group_by(edad, trabajo_remoto) |>
  summarize(n = n())

# .groups dice explícitamente qué agrupación debe quedar, y silencia el aviso.
reparto <- modalidades |>
  group_by(edad, trabajo_remoto) |>
  summarize(n = n(), .groups = "drop_last")

## 3.4.4 Disolución de grupos con ungroup() -----------------------------------

# reparto sigue agrupado por edad, así que sum(n) suma dentro de cada intervalo
# de edad: las proporciones salen respecto del grupo de edad.
reparto |> mutate(proporcion = n / sum(n))

# Tras ungroup(), sum(n) suma sobre las 28 filas: las proporciones salen
# respecto del total.
reparto |>
  ungroup() |>
  mutate(proporcion = n / sum(n))

# .by agrupa una sola operación y no deja marca de agrupación en la salida, así
# que no hace falta acordarse de deshacerla.
modalidades |>
  summarize(n = n(), .by = c(edad, trabajo_remoto))

# 3.5 Poner en orden los datos con tidyr --------------------------------------

## Las tres reglas [Figura 3.3] -----------------------------------------------

# Etiqueta LaTeX de la figura: fig:03-datos-ordenados.
#
# La misma tabla resaltada de tres maneras, una por regla.
TABLA_ORDENADA <- rbind(
  c("trabajo_remoto", "encuestados", "mediana"),
  c("Presencial",     "6042",        "46406"),
  c("Híbrido",        "12563",       "76962"),
  c("Remoto",         "10931",       "88492")
)
ANCHOS_ORDENADA <- c(3.2, 2.6, 1.9)
PAL_ORDENADA <- c(a = ID, b = VAL, c = NOM)

# Las tres tablas no caben en paralelo, así que cada regla ocupa una franja:
# el rótulo a la izquierda y la tabla a la derecha. y0 es el borde superior de
# la franja.
panel_ordenada <- function(y0, resalte, subtitulo) {
  list(
    rotulo(0, y0 - 2 * PASO, subtitulo, cara = "bold", hjust = 0),
    capa_tabla(
      esquema(TABLA_ORDENADA, x0 = 4.3, y0 = y0, resalte = resalte,
              anchos = ANCHOS_ORDENADA),
      PAL_ORDENADA
    )
  )
}

# Regla 1: cada columna guarda una variable y solo una.
regla_variables <- matrix("", 4, 3)
regla_variables[2:4, 1] <- "a"
regla_variables[2:4, 2] <- "b"
regla_variables[2:4, 3] <- "c"

# Regla 2: cada fila guarda una observación, aquí una modalidad de trabajo.
regla_observaciones <- matrix("", 4, 3)
regla_observaciones[2, ] <- "a"
regla_observaciones[3, ] <- "b"
regla_observaciones[4, ] <- "c"

# Regla 3: cada celda guarda un único valor, ni una lista ni un texto compuesto.
regla_valores <- matrix("", 4, 3)
regla_valores[2:4, ] <- matrix(c("a", "b", "c", "c", "a", "b", "b", "c", "a"),
                               3, 3)

datos_ordenados <- ggplot() +
  panel_ordenada(0,    regla_variables,     "(a) Cada variable,\nuna columna") +
  panel_ordenada(-2.8, regla_observaciones, "(b) Cada observación,\nuna fila") +
  panel_ordenada(-5.6, regla_valores,       "(c) Cada valor,\nuna celda") +
  lienzo(12, 8)

guardar_esquema(datos_ordenados, "graficas/datos_ordenados.pdf", 12, 8)

# 3.6 Alargar una tabla con pivot_longer() ------------------------------------

# Las cinco columnas ia_agentes_impacto_* guardan en su NOMBRE el valor de una
# variable, el grado de acuerdo, así que incumplen la primera regla. Se
# conservan los 6 687 encuestados que marcaron algún beneficio en la categoría
# "muy de acuerdo", para que la tabla no esté casi vacía.
impacto <- cuestionario |>
  select(id, starts_with("ia_agentes_impacto_")) |>
  filter(!is.na(ia_agentes_impacto_muy_de_acuerdo))

impacto

# cols dice qué columnas se pivotan, names_to cómo se llamará la variable que
# recoge sus nombres y values_to la que recoge sus celdas.
impacto_largo <- impacto |>
  pivot_longer(
    cols = !id,
    names_to = "grado_de_acuerdo",
    values_to = "beneficios",
    names_prefix = "ia_agentes_impacto_",
    values_drop_na = TRUE
  )

impacto_largo

# Cada celda sigue guardando varias etiquetas separadas por ";", es decir,
# varios valores: queda por cumplir la tercera regla.
beneficios <- impacto_largo |>
  separate_longer_delim(beneficios, delim = ";")

beneficios

## Mecánica del alargado [Figura 3.6] -----------------------------------------

# Etiqueta LaTeX de la figura: fig:03-pivot-longer.
LONGER_ANCHA <- rbind(
  c("id", "muy_de_acuerdo", "de_acuerdo"),
  c("6",  "Automatización", "Productividad"),
  c("11", "Productividad",  "Aprendizaje")
)
resalte_longer_ancha <- matrix("", 3, 3)
resalte_longer_ancha[2:3, 1] <- "id"
resalte_longer_ancha[1, 2:3] <- "nom"
resalte_longer_ancha[2:3, 2:3] <- "val"

LONGER_LARGA <- rbind(
  c("id", "grado_de_acuerdo", "beneficio"),
  c("6",  "muy_de_acuerdo",   "Automatización"),
  c("6",  "de_acuerdo",       "Productividad"),
  c("11", "muy_de_acuerdo",   "Productividad"),
  c("11", "de_acuerdo",       "Aprendizaje")
)
resalte_longer_larga <- matrix("", 5, 3)
resalte_longer_larga[2:5, 1] <- "id"
resalte_longer_larga[2:5, 2] <- "nom"
resalte_longer_larga[2:5, 3] <- "val"

PAL_PIVOT <- c(id = ID, nom = NOM, val = VAL, hueco = HUECO)

# Las dos tablas no caben en paralelo: la ancha va arriba, la larga debajo y, a
# su derecha, una leyenda asocia cada color con lo que le ocurre a esa parte de
# la tabla.
pivot_longer_fig <- ggplot() +
  rotulo(0.3, -0.25, "formato ancho", cara = "italic", hjust = 0) +
  capa_tabla(
    esquema(LONGER_ANCHA, x0 = 0.3, y0 = -0.55, resalte = resalte_longer_ancha,
            anchos = c(1.1, 3.4, 2.9)),
    PAL_PIVOT
  ) +
  flecha(4.0, -2.55, 4.0, -3.45, color = AZUL) +
  rotulo_codigo(4.25, -3.0, "pivot_longer()", color = AZUL, hjust = 0) +
  rotulo(0, -3.85, "formato largo", cara = "italic", hjust = 0) +
  capa_tabla(
    esquema(LONGER_LARGA, y0 = -4.15, resalte = resalte_longer_larga,
            anchos = c(1.1, 3.6, 3.3)),
    PAL_PIVOT
  ) +
  muestra(8.85, -2.2, ID) +
  rotulo(9.3, -2.2,
         "la columna que no se pivota se\nrepite una vez por columna pivotada",
         hjust = 0) +
  muestra(8.85, -3.6, NOM) +
  rotulo(9.3, -3.6,
         "cada nombre de columna pasa a\nser un valor de la nueva variable",
         hjust = 0) +
  muestra(8.85, -5.0, VAL) +
  rotulo(9.3, -5.0,
         "cada celda se desenrolla en\nuna fila de la columna de valores",
         hjust = 0) +
  lienzo(ANCHO_TEXTO, 7.25)

guardar_esquema(pivot_longer_fig, "graficas/pivot_longer.pdf", ANCHO_TEXTO,
                7.25)

# 3.7 Ensanchar una tabla con pivot_wider() -----------------------------------

# count(x) abrevia group_by(x) |> summarize(n = n()). names_from aporta las
# cabeceras nuevas y values_from el contenido de las celdas; el resto de
# columnas identifican la fila. El resultado es la Tabla 3.1.
beneficios |>
  count(beneficios, grado_de_acuerdo) |>
  pivot_wider(names_from = grado_de_acuerdo, values_from = n)

## Mecánica del ensanchado [Figura 3.9] ---------------------------------------

# Etiqueta LaTeX de la figura: fig:03-pivot-wider.
WIDER_LARGA <- rbind(
  c("beneficio",     "grado_de_acuerdo", "n"),
  c("Productividad", "muy_de_acuerdo",   "3538"),
  c("Productividad", "de_acuerdo",       "2565"),
  c("Aprendizaje",   "muy_de_acuerdo",   "3428")
)
resalte_wider_larga <- matrix("", 4, 3)
resalte_wider_larga[2:4, 1] <- "id"
resalte_wider_larga[2:4, 2] <- "nom"
resalte_wider_larga[2:4, 3] <- "val"

WIDER_ANCHA <- rbind(
  c("beneficio",     "muy_de_acuerdo", "de_acuerdo"),
  c("Productividad", "3538",           "2565"),
  c("Aprendizaje",   "3428",           "NA")
)
resalte_wider_ancha <- matrix("", 3, 3)
resalte_wider_ancha[2:3, 1] <- "id"
resalte_wider_ancha[1, 2:3] <- "nom"
resalte_wider_ancha[2:3, 2:3] <- "val"
resalte_wider_ancha[3, 3] <- "hueco"

# Misma disposición que en la Figura 3.6: la tabla larga arriba, la ancha
# debajo y la leyenda a la derecha. La flecha gris señala el hueco.
pivot_wider_fig <- ggplot() +
  rotulo(0.45, -0.25, "formato largo", cara = "italic", hjust = 0) +
  capa_tabla(
    esquema(WIDER_LARGA, x0 = 0.45, y0 = -0.55, resalte = resalte_wider_larga,
            anchos = c(2.9, 3.6, 1.3)),
    PAL_PIVOT
  ) +
  flecha(4.35, -3.15, 4.35, -4.05, color = AZUL) +
  rotulo_codigo(4.6, -3.6, "pivot_wider()", color = AZUL, hjust = 0) +
  rotulo(0, -4.45, "formato ancho", cara = "italic", hjust = 0) +
  capa_tabla(
    esquema(WIDER_ANCHA, y0 = -4.75, resalte = resalte_wider_ancha,
            anchos = c(2.9, 3.4, 2.4)),
    PAL_PIVOT
  ) +
  muestra(9.6, -0.95, ID) +
  rotulo_codigo(10.05, -0.76, "id_cols", hjust = 0) +
  rotulo(10.05, -1.14, "identifica cada fila", hjust = 0) +
  muestra(9.6, -2.05, NOM) +
  rotulo_codigo(10.05, -1.86, "names_from", hjust = 0) +
  rotulo(10.05, -2.24, "da las nuevas cabeceras", hjust = 0) +
  muestra(9.6, -3.15, VAL) +
  rotulo_codigo(10.05, -2.96, "values_from", hjust = 0) +
  rotulo(10.05, -3.34, "rellena las celdas", hjust = 0) +
  flecha(9.85, -6.25, 8.8, -6.25) +
  # La nota ocupa tres líneas, separadas 0.42 cm y centradas en la flecha. La
  # tercera mezcla código y texto, así que se compone por piezas.
  rotulo(10.05, -5.83, "ninguna fila de la tabla larga", hjust = 0) +
  rotulo(10.05, -6.25, "lleva ese par de valores:", hjust = 0) +
  rotulo_codigo(10.05, -6.67, "pivot_wider()", cara = "plain", hjust = 0) +
  rotulo(12.92, -6.67, "escribe", hjust = 0) +
  rotulo_codigo(14.22, -6.67, "NA", cara = "plain", hjust = 0) +
  lienzo(ANCHO_TEXTO, 7.0)

guardar_esquema(pivot_wider_fig, "graficas/pivot_wider.pdf", ANCHO_TEXTO, 7.0)
