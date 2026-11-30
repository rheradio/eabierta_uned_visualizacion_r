# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  BLOQUE 3. EJERCICIOS DE AUTOEVALUACIÓN
#
#  "Visualización avanzada de datos estadísticos con R"
#  Curso de Enseñanza Abierta, UNED
#  R. Heradio Gil
#
#  Este fichero recoge el código de los diez ejercicios de autoevaluación del
#  Bloque 3 (Sección 3.10). El código del bloque propiamente dicho está en 03.R.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  CÓMO NAVEGAR ENTRE EL CURSO Y ESTE FICHERO
#
#  Cada ejercicio del curso aparece en dos lugares
#    * El enunciado, en la Sección 3.10 del Bloque 3.
#    * La solución, en el Apéndice A (Solucionario), Sección A.3.
#
#  Del curso al código
#    Cada comentario de sección reproduce el número y el título del ejercicio:
#    para localizar el código del Ejercicio 3.4, basta con buscar aquí
#    "Ejercicio 3.4". Dentro de cada ejercicio, los subapartados llevan la
#    misma letra que en el enunciado.
#
#  Del código al curso
#    El número que encabeza cada fragmento es el del ejercicio, de modo que el
#    enunciado y la solución se localizan por ese mismo número en los dos
#    lugares indicados arriba. La solución del Apéndice A es donde se comentan
#    los resultados; los comentarios de este fichero solo los resumen.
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
#      3.1       Los salarios más altos y más bajos
#      3.2       Del operador $ a mutate()
#      3.3       Un subconjunto manejable de columnas
#      3.4       ¿Influye la titulación en el salario?
#      3.5       Variabilidad muestral
#      3.6       ¿De qué total estamos hablando?
#      3.7       ¿Está ordenada esta tabla?
#      3.8       De ancho a largo y vuelta
#      3.9       Los salarios más altos de cada país
#      3.10      Una celda, varios lenguajes
#
#    Datos que se leen
#      datasets/cuestionario_desarrolladores.csv ... Ejercicios 3.1 y 3.3 a
#                                                    3.10
#      datasets/medicos_por_100mil_habitantes.csv .. Ejercicio 3.2
#
#    Figuras que se generan
#      Ninguna.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


# Preparación del entorno -----------------------------------------------------

# Instala (solo la primera vez) y carga los paquetes del curso, y define las
# constantes compartidas por todo el código.
source("paquetes_y_constantes/paquetes.R")
source("paquetes_y_constantes/constantes.R")

# Casi todos los ejercicios parten del cuestionario completo, así que se lee
# una sola vez.
cuestionario <- read_csv("datasets/cuestionario_desarrolladores.csv")


# Ejercicio 3.1: Los salarios más altos y más bajos ---------------------------

# Mismo subconjunto que en los ejercicios del Bloque 2: 555 encuestados.
espanoles <- cuestionario |>
  filter(pais == "España", !is.na(salario_declarado), moneda == "EUR (euro)")

## a) Las cinco retribuciones más altas ---------------------------------------

# slice_max() da directamente los extremos: no hace falta ordenar antes la
# tabla con arrange().
espanoles |>
  select(rol, anios_experiencia, salario_declarado) |>
  slice_max(salario_declarado, n = 5)

## b) Las cinco más bajas -----------------------------------------------------

# Salen ocho filas y no cinco, porque slice_min() conserva los empates y ocho
# encuestados declaran 0 euros. No son retribuciones bajas, sino ausencias
# disfrazadas de número: cinco de los ocho son estudiantes y otro, un jubilado.
espanoles |>
  select(rol, anios_experiencia, salario_declarado) |>
  slice_min(salario_declarado, n = 5)

## c) Las más altas con más de diez años de experiencia -----------------------

# Otro empate, ahora en los 200000 euros de dos desarrolladores back end: seis
# filas en lugar de cinco. Siguen cuatro de los cinco salarios del apartado a);
# solo cae el del front end con siete años de experiencia.
espanoles |>
  filter(anios_experiencia > 10) |>
  select(rol, anios_experiencia, salario_declarado) |>
  slice_max(salario_declarado, n = 5)


# Ejercicio 3.2: Del operador $ a mutate() ------------------------------------

## Versión original con el operador $ -----------------------------------------

medicos <- read_csv("datasets/medicos_por_100mil_habitantes.csv")
medicos$mediana <- median(medicos$num_medicos)
medicos$desviacion <- medicos$num_medicos - medicos$mediana
medicos$por_encima <- medicos$num_medicos > medicos$mediana
medicos$comunidad_o_ciudad_autonoma <- factor(medicos$comunidad_o_ciudad_autonoma)

## a) La misma transformación en una sola tubería -----------------------------

# mutate() evalúa sus argumentos en orden: desviacion y por_encima pueden usar
# la columna mediana, creada justo antes en la misma llamada.
medicos <- read_csv("datasets/medicos_por_100mil_habitantes.csv") |>
  mutate(
    comunidad_o_ciudad_autonoma = factor(comunidad_o_ciudad_autonoma),
    mediana = median(num_medicos),
    desviacion = num_medicos - mediana,
    por_encima = num_medicos > mediana
  )

## b) Los tres territorios con mayor desviación positiva ----------------------

# Madrid, Aragón y País Vasco.
medicos |>
  arrange(desc(desviacion)) |>
  slice_head(n = 3) |>
  select(comunidad_o_ciudad_autonoma, num_medicos, desviacion)


# Ejercicio 3.3: Un subconjunto manejable de columnas -------------------------

## a) Columnas sobre agentes de IA --------------------------------------------

# 18 columnas: el identificador y 17 que empiezan por "ia_agentes".

cuestionario |> 
  select(id, starts_with("ia_agentes")) |> 
  ncol()

## b) Columnas numéricas ------------------------------------------------------

# 53, las mismas que anuncia read_csv() como dbl; id ya es una de ellas.
cuestionario |> 
  select(id, where(is.numeric)) |> 
  ncol()

## c) Renombrado con rename() y con select() ----------------------------------

# rename() conserva todas las columnas del tibble que recibe.
cuestionario |>
  select(id, anios_experiencia, anios_programando, satisfaccion_laboral) |>
  rename(
    experiencia = anios_experiencia,
    programando = anios_programando,
    satisfaccion = satisfaccion_laboral
  )

# select() escoge y renombra a la vez, y descarta todo lo que no se nombre.
cuestionario |>
  select(
    id,
    experiencia = anios_experiencia,
    programando = anios_programando,
    satisfaccion = satisfaccion_laboral
  )


# Ejercicio 3.4: ¿Influye la titulación en el salario? ------------------------

# Los cuatro apartados en una sola tubería. El ungroup() no cambia el resultado
# aquí, porque se agrupa por una sola variable, pero deja claro que el
# porcentaje se calcula sobre el total.
cuestionario |>
  filter(!is.na(nivel_estudios)) |>
  group_by(nivel_estudios) |>
  summarize(
    salario_mediano = median(salario_anual_usd, na.rm = TRUE),
    n = n()
  ) |>
  ungroup() |>
  mutate(porcentaje = 100 * n / sum(n)) |>
  arrange(desc(salario_mediano))


# Ejercicio 3.5: Variabilidad muestral ----------------------------------------

## a) Muestra aleatoria de 500 encuestados ------------------------------------

set.seed(2027)
muestra <- cuestionario |>
  select(pais, edad, salario_anual_usd) |>
  slice_sample(n = 500)

## b) Mediana de la muestra y del cuestionario completo -----------------------

median(muestra$salario_anual_usd, na.rm = TRUE)       
median(cuestionario$salario_anual_usd, na.rm = TRUE)  

## c) Tres semillas más -------------------------------------------------------

# Cada semilla da una muestra distinta y, con ella, una mediana distinta.
for (semilla in c(1, 7, 42)) {
  set.seed(semilla)
  muestra <- cuestionario |> slice_sample(n = 500)
  cat("Semilla", semilla, ":", median(muestra$salario_anual_usd, na.rm = TRUE), "\n")
}

## d) Las 500 primeras filas --------------------------------------------------

# 83 694: más lejos del valor completo que cualquiera de las muestras
# aleatorias. El orden del fichero no es aleatorio.
primeras <- cuestionario |> slice_head(n = 500)
median(primeras$salario_anual_usd, na.rm = TRUE)


# Ejercicio 3.6: ¿De qué total estamos hablando? ------------------------------

## a) Código original ---------------------------------------------------------

# summarize() deja la salida agrupada por pais y avisa de ello: el porcentaje
# se calcula dentro de cada país.
paises <- cuestionario |>
  filter(pais %in% c("Alemania", "España", "Francia", "Italia")) |>
  filter(!is.na(trabajo_remoto)) |>
  group_by(pais, trabajo_remoto) |>
  summarize(n = n()) |>
  mutate(porcentaje = 100 * n / sum(n)) |>
  arrange(desc(porcentaje))

sum(paises$porcentaje)

## b) Las dos correcciones ----------------------------------------------------

# Porcentaje sobre el total de los cuatro países: se desagrupa antes.
paises <- cuestionario |>
  filter(pais %in% c("Alemania", "España", "Francia", "Italia")) |>
  filter(!is.na(trabajo_remoto)) |>
  group_by(pais, trabajo_remoto) |>
  summarize(n = n()) |>
  ungroup() |> 
  mutate(porcentaje = 100 * n / sum(n)) |>
  arrange(desc(porcentaje))

# Comprobación: ahora suma 100.
sum(paises$porcentaje)

# Ejercicio 3.7: ¿Está ordenada esta tabla? -----------------------------------

## Cifras de las tres tablas del enunciado ------------------------------------

# El ejercicio es conceptual; este fragmento solo obtiene los recuentos con los
# que se construyeron las tablas (a), (b) y (c).
uso_ia <- cuestionario |>
  filter(
    pais %in% c("España", "Francia"),
    ia_uso %in% c("Sí, a diario", "No, y no piensa usarlas")
  ) |>
  count(pais, ia_uso)

# Tabla (b): la forma ordenada.
uso_ia

# Tabla (a): formato ancho, obtenido a partir de la ordenada.
tabla_a <- uso_ia |>
  pivot_wider(names_from = ia_uso, values_from = n)

# De (a) a (b)
# Tabla (a): formato ancho, obtenido a partir de la ordenada.
tabla_a |> 
  pivot_longer(cols = !pais, names_to = "ia_uso", values_to = "n") 

# Ejercicio 3.8: De ancho a largo y vuelta ------------------------------------

## a) Las quince columnas de satisfacción -------------------------------------

# 16 columnas: el identificador y las quince de satisfacción. La numeración
# salta del 11 al 13 y llega hasta el 16: no existe el factor 12.
factores <- cuestionario |>
  select(id, starts_with("satisfaccion_factor_"))

## b) Formato largo -----------------------------------------------------------

# 374 145 filas. La columna factor es de texto, porque sale de los nombres.
# values_drop_na = TRUE descarta las celdas vacías de quienes no respondieron;
# sin él salen 737 865 filas y la mediana del apartado c) es NA en los quince
# factores.
factores_largo <- factores |>
  pivot_longer(
    cols = !id,
    names_to = "factor",
    values_to = "puesto",
    names_prefix = "satisfaccion_factor_",
    values_drop_na = TRUE
  )

## c) Puesto mediano de cada factor ---------------------------------------------

# Un puesto más bajo es una valoración mejor, así que se ordena de menor a
# mayor. El factor 2 es el mejor valorado (puesto mediano 4) y el 15, el peor
# (puesto mediano 15).
medianas <- factores_largo |>
  group_by(factor) |>
  summarize(puesto_mediano = median(puesto, na.rm = TRUE)) |>
  arrange(puesto_mediano)


## d) De vuelta al formato ancho ----------------------------------------------

# Una sola fila con quince columnas: cómoda de leer, inútil para seguir
# analizando.
medianas |>
  pivot_wider(
    names_from = factor,
    values_from = puesto_mediano
  )


# Ejercicio 3.9: Los salarios más altos de cada país ---------------------------

tres_paises <- cuestionario |>
  filter(pais %in% c("España", "Francia", "Portugal"),
         !is.na(salario_anual_usd)) |>
  select(id, pais, rol, salario_anual_usd)

## a) Los tres salarios más altos de cada país ---------------------------------

# Salen diez filas y no nueve: slice_max() conserva los empates, y en Portugal
# el tercer salario más alto (290037 dólares) lo declaran dos personas.
tres_paises |>
  group_by(pais) |>
  slice_max(salario_anual_usd, n = 3)

# Con with_ties = FALSE se obtienen exactamente tres filas por país.
tres_paises |>
  group_by(pais) |>
  slice_max(salario_anual_usd, n = 3, with_ties = FALSE)

## b) Sin agrupar --------------------------------------------------------------

# Los tres salarios más altos del conjunto: dos de Francia y uno de Portugal.
tres_paises |>
  slice_max(salario_anual_usd, n = 3)

## c) Por encima de la mediana de cada país ------------------------------------

# Agrupado, cada encuestado se compara con la mediana de su país: 276, 513 y
# 108 encuestados.
tres_paises |>
  group_by(pais) |>
  filter(salario_anual_usd > median(salario_anual_usd)) |>
  summarize(n = n())

# Sin agrupar, todos se comparan con la mediana conjunta: 276, 514 y 105.
tres_paises |>
  filter(salario_anual_usd > median(salario_anual_usd)) |>
  group_by(pais) |>
  summarize(n = n())

# Las medianas de cada país explican la diferencia. En España, seis personas
# declaran justo la mediana, por lo que el recuento no llega a la mitad.
tres_paises |>
  group_by(pais) |>
  summarize(mediana = median(salario_anual_usd), n = n())


# Ejercicio 3.10: Una celda, varios lenguajes ----------------------------------

## a) Una fila por encuestado y lenguaje ---------------------------------------

# Antes de separar: 2225 filas, una por encuestado.
lenguajes_por_encuestado <- cuestionario |>
  filter(pais %in% c("España", "Francia", "Portugal"),
         !is.na(lenguajes_usados)) |>
  select(id, pais, lenguajes_usados)

lenguajes_por_encuestado |> count(pais)

# Después: 13526 filas, una por combinación de encuestado y lenguaje.
lenguajes <- lenguajes_por_encuestado |>
  separate_longer_delim(lenguajes_usados, delim = ";")

lenguajes

## b) Tabla de doble entrada ---------------------------------------------------

# count() deja la tabla ordenada; pivot_wider() la ensancha para presentarla.
menciones <- lenguajes |>
  count(lenguajes_usados, pais) |>
  pivot_wider(names_from = pais, values_from = n) |>
  arrange(desc(España))

menciones

## c) El único NA de la tabla --------------------------------------------------

# Ningún encuestado portugués menciona Mojo: el NA es un cero.
menciones |> filter(is.na(Portugal))

lenguajes |>
  count(lenguajes_usados, pais) |>
  pivot_wider(names_from = pais, values_from = n, values_fill = 0) |>
  filter(lenguajes_usados == "Mojo")

## d) Menciones frente a encuestados -------------------------------------------

# La columna de España suma 3867 menciones, pero solo hay 662 encuestados:
# cada persona declara 5.84 lenguajes de media.
sum(menciones$España)

# Porcentaje de encuestados españoles que usan Python (60.0 %) y, para
# comparar, porcentaje de menciones que corresponden a Python (10.3 %).
100 * 397 / 662
100 * 397 / sum(menciones$España)
