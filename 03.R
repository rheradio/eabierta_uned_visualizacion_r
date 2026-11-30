# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  BLOQUE 3. TRANSFORMACIÓN DE DATOS
#
#  "Visualización avanzada de datos estadísticos con R"
#  Curso de Enseñanza Abierta, UNED
#  R. Heradio Gil
#
#  Este fichero recoge el código del Bloque 3 que aparece impreso en el curso.
#  El de los ejercicios de autoevaluación (Sección 3.10) está en
#  03_ejercicios.R, y el que dibuja los esquemas del bloque, en
#  03_generacion_figuras.R.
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
#    los precede.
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
#      3.2    Verbos sobre filas
#      3.3    Verbos sobre columnas
#      3.4    Verbos sobre grupos
#      3.6    Alargar una tabla con pivot_longer()
#      3.7    Ensanchar una tabla con pivot_wider()
#
#    Las Secciones 3.1 (Los verbos de dplyr) y 3.5 (Poner en orden los datos
#    con tidyr) son de texto y figuras: no llevan código propio.
#
#    Datos que se leen
#      datasets/cuestionario_desarrolladores.csv .. encuesta a desarrolladores
#                                                   (Stack Overflow 2025)
#      datasets/medicos_por_100mil_habitantes.csv . médicos por cada cien mil
#                                                   habitantes y territorio
#
#    Figuras que se generan
#      Ninguna. Los esquemas del bloque se dibujan en
#      03_generacion_figuras.R.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Preparación del entorno -----------------------------------------------------

# Basta con los paquetes: las constantes de paquetes_y_constantes/constantes.R
# (colores, formas, tema y guardar_grafica) solo hacen falta para dibujar, y
# este fichero ya no dibuja nada.
source("paquetes_y_constantes/paquetes.R")

# Lectura del cuestionario ----------------------------------------------------

# El cuestionario a desarrolladores es el mismo del Bloque 2, pero ahora se usa
# entero: 49 191 filas y 162 columnas. El curso lo lee dentro de la Sección
# 3.2.1; aquí se lee una sola vez, al principio.
cuestionario <- read_csv("datasets/cuestionario_desarrolladores.csv")

nrow(cuestionario)
ncol(cuestionario)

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
espanoles |> arrange(desc(edad))

# Con varias columnas, la segunda deshace los empates de la primera.
espanoles |> arrange(edad, desc(salario_declarado))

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

# mutate() añade las columnas nuevas a la derecha; .before y .after las
# colocan donde interese y .keep controla qué se conserva.
espanoles |>
  mutate(salario_mensual = salario_declarado / 12, .keep = "used")

### ¿Por qué mutate() y no el operador $? -------------------------------------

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

### select() frente a $ -------------------------------------------------------

# El operador $ extrae una columna y la devuelve suelta, como vector; select()
# se queda con un subconjunto de columnas y devuelve siempre un tibble, aunque
# ese subconjunto tenga una sola columna.
class(espanoles$salario_declarado)
class(espanoles |> select(salario_declarado))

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

# Una fila por grupo, con la mediana y el tamaño de cada uno.
modalidades |>
  group_by(trabajo_remoto) |>
  summarize(
    salario_mediano = median(salario_anual_usd, na.rm = TRUE),
    n = n()
  )

# Sin na.rm = TRUE, un solo valor ausente contamina el resultado entero.
modalidades |>
  summarize(salario_mediano = median(salario_anual_usd))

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

# 3.7 Ensanchar una tabla con pivot_wider() -----------------------------------

# count(x) abrevia group_by(x) |> summarize(n = n()). names_from aporta las
# cabeceras nuevas y values_from el contenido de las celdas; el resto de
# columnas identifican la fila. El resultado es la Figura 3.8 del curso.
beneficios |>
  count(beneficios, grado_de_acuerdo) |>
  pivot_wider(names_from = grado_de_acuerdo, values_from = n)
