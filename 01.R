# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  BLOQUE 1. PRIMEROS PASOS CON R/RSTUDIO
#
#  "Visualización avanzada de datos estadísticos con R"
#  Curso de Enseñanza Abierta, UNED
#  R. Heradio Gil
#
#  Este fichero recoge el código de los ejemplos del Bloque 1 que se escriben
#  en el panel de edición: el del Ejemplo 1.1 y el de las Secciones 1.11 a
#  1.16. No incluye las instrucciones que el bloque escribe directamente en la
#  consola (Secciones 1.3 a 1.10), ni las plantillas de sintaxis, ni los
#  ficheros dados.R y ejemplo_uso.R de la Sección 1.13.2. El código de los
#  ejercicios de autoevaluación (Sección 1.19) se encuentra en
#  01_ejercicios.R.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  CÓMO NAVEGAR ENTRE EL CURSO Y ESTE FICHERO
#
#  Del curso al código
#    Cada comentario de sección reproduce el número y el título de la sección
#    del curso a la que corresponde. Para localizar el código de la Sección
#    1.14.2 del curso, basta con buscar aquí "1.14.2 Tipo factor".
#
#  Del código al curso
#    Los títulos numerados remiten a la sección del curso que lleva ese
#    número, cuyo enunciado reproducen (abreviado cuando es muy largo); los
#    títulos sin número describen un paso interno de la sección numerada que
#    los precede. Cuando un fragmento genera una figura o una tabla del curso,
#    su título termina con la referencia entre corchetes, por
#    ejemplo [Figura 1.1].
#
#  Con RStudio
#    El menú de navegación de la esquina inferior izquierda del panel de
#    edición, y el índice del documento (Ctrl+Shift+O; en macOS,
#    Cmd+Shift+O), muestran el árbol de secciones de este fichero y saltan a
#    cualquiera de ellas con un solo clic (Sección 1.13.4).
#
#  Resultados aleatorios
#    Antes de cada fragmento que usa el azar se fija la semilla con set.seed(),
#    de modo que los resultados coinciden con los del curso.
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
#
#  CONTENIDO
#
#    Secciones del curso con código en este fichero
#      1.1    Motivación .......................... Tabla 1.1 y Figura 1.1
#      1.11   Definición de nuestras propias funciones
#      1.12   Encadenamiento de llamadas a funciones
#      1.14   Datos cuantitativos y cualitativos
#      1.15   Estructuras de selección e iteración
#      1.16   Los tibbles ......................... Figura 1.13
#
#    Datos que se leen
#      datasets/beisbol.csv ........ estadísticas de bateo de la temporada
#                                    2025 (base de datos de Lahman)
#
#    Figuras que se generan
#      graficas/beisbol_ddispersion.pdf ...... Figura 1.1
#
#    Ficheros que se escriben
#      beisbol_exportado.csv ................. Sección 1.16.5
#
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~


# Preparación del entorno -----------------------------------------------------

# Las dos llamadas siguientes abren todos los ficheros de código del curso
# (Sección 1.13.3). La primera instala, solo la primera vez, los paquetes
# necesarios y los carga; la segunda define las constantes compartidas por
# todo el código: los colores (AZUL, ROJO, ...), las formas de los puntos
# (CIRCULO_HUECO, ...) y la función guardar_grafica().
source("paquetes_y_constantes/paquetes.R")
source("paquetes_y_constantes/constantes.R")


# 1.1 Motivación --------------------------------------------------------------

# Ejemplo 1.1, "Recreación de Moneyball" (ej:01-moneyball): buscamos a
# los mejores bateadores de la temporada 2025.
#
# Este es el único fragmento del bloque que utiliza herramientas de los Bloques 2 y
# 3, así que no hace falta entenderlo todavía: por ahora solo interesan sus
# resultados, la Tabla 1.1 y la Figura 1.1.

## Obtención de los datos a partir de la base de datos de Lahman --------------

# datasets/beisbol.csv procede de la tabla Batting del paquete Lahman
# (versión 14.0-0). Para cada jugador, suma los imparables (H) y los turnos
# oficiales al bate (AB) de todos los equipos en los que jugó en 2025, y
# calcula su promedio de bateo, H / AB. Cuando un jugador no tuvo ningún
# turno al bate, la proporción 0/0 no está definida y se guarda como NA.
#
# El código siguiente regenera el fichero. Está comentado porque necesita el
# paquete Lahman, que no forma parte de paquetes.R: para ejecutarlo, instale
# el paquete y quite las almohadillas. Cambiando yearID se obtienen los datos
# de otra temporada.
#
# install.packages("Lahman")
# Lahman::Batting |>
#   filter(yearID == 2025) |>
#   summarize(H = sum(H), AB = sum(AB), .by = playerID) |>
#   mutate(proporcion_exitos = if_else(AB == 0, NA, H / AB)) |>
#   select(
#     identificador_jugador = playerID,
#     proporcion_exitos,
#     oportunidades_batear = AB
#   ) |>
#   write_csv("datasets/beisbol.csv")

## Carga de los datos ---------------------------------------------------------

estadisticas_beisbol <- read_csv("datasets/beisbol.csv")

## Los cinco jugadores con mayor porcentaje de éxito [Tabla 1.1] --------------

# Etiqueta LaTeX: tab:01-beisbol.
#
# Ordenamos de mayor a menor porcentaje de éxito y nos quedamos con los cinco
# primeros. El resultado es engañoso: encabeza la lista un jugador que acertó
# el 100 % de las veces... porque solo tuvo una oportunidad de batear.
mejores_jugadores_aparentemente <- estadisticas_beisbol |>
  arrange(desc(proporcion_exitos)) |>
  head(5)
print(mejores_jugadores_aparentemente)

## Éxito según el número de oportunidades [Figura 1.1] ------------------------

# Etiqueta LaTeX: fig:01-beisbol.
#
# Cada punto del diagrama de dispersión es uno de los 673 jugadores que
# tuvieron alguna oportunidad de batear; filter() descarta a los demás, cuya
# proporción de éxitos es NA. Los cinco jugadores "mejores" de la Tabla 1.1
# se resaltan en rojo con un círculo hueco y se etiquetan con
# geom_label_repel(), que separa las etiquetas para que no se solapen. La
# semilla (seed = 1) hace que las coloque siempre en el mismo sitio, e
# ylim = c(0.4, NA) las mantiene por encima de la nube de puntos. La figura
# muestra que los porcentajes extremos corresponden siempre a jugadores con
# pocas oportunidades de bateo.
#
# guardar_grafica() está definida en paquetes_y_constantes/constantes.R y
# recibe la gráfica, el fichero de salida y dos proporciones: la anchura
# respecto al ancho de página del curso y la altura respecto a esa anchura.
beisbol_ddispersion <- estadisticas_beisbol |>
  filter(!is.na(proporcion_exitos)) |>
  ggplot(aes(x = oportunidades_batear, y = proporcion_exitos)) +
  geom_point(color = AZUL, size = 1, alpha = 1/2) +
  geom_point(
    data = mejores_jugadores_aparentemente,
    color = ROJO, shape = CIRCULO_HUECO, size = 2
  ) +
  geom_label_repel(
    data = mejores_jugadores_aparentemente,
    aes(label = identificador_jugador),
    color = ROJO, size = 3, nudge_x = 250, ylim = c(0.4, NA), seed = 1
  ) +
  scale_x_continuous(n.breaks = 8) +
  scale_y_continuous(
    limits = c(0, 1), breaks = seq(0, 1, 0.2), labels = label_percent()
  ) +
  labs(
    x = "Oportunidades para batear",
    y = "Porcentaje de éxitos"
  ) +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))
guardar_grafica(beisbol_ddispersion, "graficas/beisbol_ddispersion.pdf",
                0.5, 0.8)

## Éxito medio de los jugadores con más de 200 oportunidades ------------------

# Entre quienes batearon más de 200 veces, los porcentajes se sitúan casi
# siempre entre el 20 y el 30 %, muy lejos de las cifras de la Tabla 1.1: la
# variabilidad de una proporción disminuye al aumentar el número de
# observaciones, una consecuencia de la ley de los grandes números.
estadisticas_beisbol |>
  filter(oportunidades_batear > 200) |>
  summarize(proporcion_media = mean(proporcion_exitos))


# 1.11 Definición de nuestras propias funciones -------------------------------

## Función sin argumentos -----------------------------------------------------

# El vector dado, que representa las seis caras de un dado, se viene usando
# desde la Sección 1.9 para ilustrar la función sample().
dado <- 1:6

# La simulación del lanzamiento de dos dados queda encapsulada en una
# función. La última instrucción del cuerpo, sum(dados), es el valor que la
# función devuelve.
tirar_dos_dados <- function() {
  dados <- sample(dado, size = 2, replace = TRUE)
  sum(dados)
}

# Cada llamada simula un nuevo lanzamiento. Con la semilla 1 se obtienen los
# mismos resultados que en el curso: 5 y 3.
set.seed(1)
tirar_dos_dados()
tirar_dos_dados()

# Sin paréntesis, R muestra el código de la función en lugar de ejecutarla.
tirar_dos_dados

### La última línea del cuerpo no debe ser una asignación ---------------------

# Si la última línea es una asignación, la función devuelve el valor
# asignado, pero de forma invisible: la llamada no imprime nada, aunque el
# valor puede guardarse en una variable.
tirar_dos_dados_mal <- function() {
  dados <- sample(dado, size = 2, replace = TRUE)
  resultado <- sum(dados)   # el valor se devuelve, pero no se imprime
}
set.seed(1)
tirar_dos_dados_mal()           # no imprime nada
suma <- tirar_dos_dados_mal()   # guarda el valor devuelto
suma

## Función con argumentos -----------------------------------------------------

# La primera versión de tirar_dos_dados() depende de la variable dado,
# definida fuera de la función: en una sesión nueva, sin dado, daría el error
# "object 'dado' not found". Con el argumento caras, cuyo valor por defecto es
# 1:6, la función recibe los datos que necesita: sigue simulando un dado
# estándar si no se indica nada, pero admite dados de cualquier número de
# caras.
tirar_dos_dados <- function(caras = 1:6) {
  dados <- sample(caras, size = 2, replace = TRUE)
  sum(dados)
}

set.seed(1)
tirar_dos_dados()               # dados de 6 caras (valor por defecto)
tirar_dos_dados(caras = 1:12)   # dados de 12 caras
tirar_dos_dados(caras = 1:20)   # dados de 20 caras


# 1.12 Encadenamiento de llamadas a funciones ---------------------------------

# Las tres formas siguientes calculan lo mismo, la raíz cuadrada de la suma
# de 1:3 redondeada a dos decimales, y solo se diferencian en su legibilidad.

## 1.12.1 Anidamiento de llamadas ---------------------------------------------

# Compacto, pero se lee de dentro hacia afuera, en orden inverso al de
# ejecución.
resultado <- round(sqrt(sum(1:3)), digits = 2)

## 1.12.2 Almacenamiento de resultados intermedios ----------------------------

# Se lee en el orden de ejecución, a costa de nombrar variables que no
# interesan por sí mismas.
total <- sum(1:3)
raiz <- sqrt(total)
resultado <- round(raiz, digits = 2)

## 1.12.3 Uso de tuberías -----------------------------------------------------

# El operador |> pasa el resultado de la izquierda como primer argumento de
# la función de la derecha: se lee en orden de ejecución y sin variables
# intermedias. Es la forma que se usará en el resto del curso.
resultado <- 1:3 |>
  sum() |>
  sqrt() |>
  round(digits = 2)


# 1.14 Datos cuantitativos y cualitativos -------------------------------------

## 1.14.1 Tipo logical --------------------------------------------------------

# Las comparaciones producen vectores logical y están vectorizadas: cada
# elemento se compara por separado.
3 < 5
3 == 5
3 != 5

dado <- 1:6
dado > 3
dado == 3

### Comparación de números reales ---------------------------------------------

# La mayoría de las fracciones decimales (incluso 0.1) no se pueden
# representar exactamente en base 2, así que los números reales no deben
# compararse con ==. near() admite una pequeña tolerancia.
0.1 + 0.2 == 0.3
x <- c(1/49 * 49, sqrt(2)^2)
x == c(1, 2)
print(x, digits = 16)
near(0.1 + 0.2, 0.3)
near(x, c(1, 2))

### 1.14.1.1 Álgebra de Boole -------------------------------------------------

x <- c(2, 5, 10, 15, 20)
x > 4 & x < 12   # valores entre 4 y 12
x < 4 | x > 12   # valores menores que 4 o mayores que 12
!(x > 10)        # valores que no superan 10 (equivalente a x <= 10)

# Cuando interviene algún NA, el resultado solo es NA si depende del valor
# desconocido.
TRUE | NA    # basta con que uno de los operandos sea TRUE
FALSE & NA   # basta con que uno de los operandos sea FALSE
TRUE & NA    # depende del valor desconocido

### 1.14.1.2 Coerción aritmética ----------------------------------------------

# Al aplicar una función aritmética a un vector logical, R convierte cada
# elemento a integer (TRUE pasa a 1 y FALSE a 0). Gracias a ello, sum()
# cuenta cuántos valores satisfacen una condición.
notas <- c(3, 5.5, 0, 10, 9, 6)
aprobados <- notas >= 5
aprobados
sum(aprobados)                         # Número de aprobados
sum(aprobados) * 100 / length(notas)   # Porcentaje de aprobados

### 1.14.1.3 Transformaciones condicionales con if_else() ---------------------

# dosis registra las cantidades de medicamento administradas a un paciente.
# Los valores negativos delatan errores de registro, así que if_else() los
# reemplaza por NA y deja intactos los registros válidos.
dosis <- c(0.25, 0.5, 0.35, -0.25, 0.25, -0.5, 0.75)
dosis <- if_else(dosis < 0, NA, dosis)
dosis

## 1.14.2 Tipo factor ---------------------------------------------------------

# Registrar los meses como texto acarrea dos problemas. El primero es que
# sort() los ordena alfabéticamente, no cronológicamente.
nacimientos <- c("dic", "abr", "ene", "mar")
sort(nacimientos)

### Pérdida de integridad de los datos ----------------------------------------

# El segundo problema es que R no puede verificar los valores introducidos:
# "ene", "Ene" y "enero" se aceptan sin error, de modo que un mismo mes queda
# representado por tres cadenas distintas.
c("dic", "abr", "ene", "mar", "Ene", "enero")

### Los factores resuelven el primer problema y limitan el segundo ------------

# sort() respeta el orden de los niveles indicados en levels, en lugar del
# orden alfabético.
meses <- c("ene", "feb", "mar", "abr", "may", "jun",
           "jul", "ago", "sep", "oct", "nov", "dic")
nacimientos <- factor(c("dic", "abr", "ene", "mar"), levels = meses)
nacimientos
sort(nacimientos)

# levels() devuelve el conjunto completo de niveles del factor.
levels(nacimientos)

# Todo valor que no pertenezca a los niveles se convierte en NA sin ningún
# aviso, de modo que un error de escritura se transforma en un valor
# ausente. Para detectarlo, compruebe sum(is.na(...)) o utilice fct(), de
# tidyverse, que da un error si encuentra un valor que no está entre los
# niveles.
factor(c("ene", "Enero", "mar"), levels = meses)

# Los factores no siguen la jerarquía de coerción de la Sección 1.6.5: al
# combinarlos con valores de otro tipo, R conserva sus códigos numéricos, no
# sus etiquetas.
c(factor("cara"), "cruz")

### 1.14.2.1 Reordenación de niveles con fct_reorder() y fct_rev() ------------

# temperatura recoge la temperatura media de los meses de nacimientos, en el
# mismo orden en que aparecen: diciembre 5 °C, abril 15 °C, enero 4 °C y
# marzo 11 °C. fct_reorder() calcula, para cada nivel, la mediana de sus
# temperaturas y ordena los niveles de menor a mayor; los niveles sin datos
# quedan al final, en su orden original. Ambos vectores deben tener la misma
# longitud.
temperatura <- c(5, 15, 4, 11)
nacimientos <- fct_reorder(nacimientos, temperatura)
sort(nacimientos)

# fct_rev() invierte el orden de los niveles.
sort(fct_rev(nacimientos))


# 1.15 Estructuras de selección e iteración -----------------------------------

## 1.15.1 Sentencias if/else --------------------------------------------------

# Un if sin else: solo cuando la condición es TRUE se ejecuta el fragmento entre
# llaves. En cualquier caso, la función devuelve x.
valor_absoluto <- function(x) {
  if (x < 0) {
    x <- x * -1
  }
  x
}
valor_absoluto(-3)
valor_absoluto(5)

# R ya incluye esta función, abs(), que además funciona con vectores.
abs(c(-1, 2))

# Encadenando else if se cubren varias alternativas excluyentes, que se
# comprueban en orden hasta que una resulta TRUE.
clasificar_nota <- function(nota) {
  if (nota >= 9) {
    "sobresaliente"
  } else if (nota >= 7) {
    "notable"
  } else if (nota >= 5) {
    "aprobado"
  } else {
    "suspenso"
  }
}
clasificar_nota(8.5)
clasificar_nota(4.2)

### La condición de if/else debe ser un escalar -------------------------------

x <- TRUE
y <- FALSE
if (x | y) {
  print("ok")
}

# Con dos elementos, x | y es un vector de longitud 2 y el if produce el
# error "the condition has length > 1". Las líneas del if están comentadas
# para que el fichero pueda ejecutarse completo con Source; quite las
# almohadillas para comprobarlo. Lo mismo ocurre con valor_absoluto(c(-1, 2)).
x <- c(TRUE, TRUE)
y <- c(FALSE, FALSE)
x | y
# if (x | y) {
#   print("ok")
# }

## 1.15.2 Bucles for ----------------------------------------------------------

# En cada iteración, la variable del bucle toma el valor siguiente del vector
# que se recorre.
for (i in 5:10) {
  print(i)
}

### Simulación de 50 lanzamientos de un dado ----------------------------------

# Conviene reservar de antemano el vector de resultados con vector(), en
# lugar de hacerlo crecer lanzamiento a lanzamiento: R tendría que copiarlo
# entero cada vez (ver el Ejercicio 1.10, en 01_ejercicios.R).
dado <- 1:6
NUM_LANZAMIENTOS <- 50
resultados <- vector("integer", NUM_LANZAMIENTOS)
set.seed(1)
for (i in 1:NUM_LANZAMIENTOS) {
  resultados[i] <- sample(dado, size = 1)
}
resultados

### Recuento de seises --------------------------------------------------------

# Recorriendo los resultados con un for y contando con un if: 9 seises.
seises <- 0
for (i in 1:NUM_LANZAMIENTOS) {
  if (resultados[i] == 6) {
    seises <- seises + 1
  }
}
seises

# El mismo recuento, sin bucle: resultados == 6 produce un vector logical y
# sum() lo coerciona a 0 y 1 (Sección 1.14.1.2). Más corto, más rápido y más
# fácil de leer.
sum(resultados == 6)

# Para recorrer las posiciones de un vector, seq_along() es más segura que
# 1:length(): si el vector está vacío, 1:length() produce 1 0, mientras que
# seq_along() no genera ninguna posición.
1:length(integer(0))
seq_along(integer(0))

## 1.15.3 Repetición de expresiones con replicate() ---------------------------

# replicate(n, expr) evalúa n veces la expresión expr y reúne los resultados
# en un vector.
replicate(5, 1 + 1)

### Simulación de 50 lanzamientos de un dado, sin bucle -----------------------

# El mismo experimento de la Sección 1.15.2, en una sola línea: no hace falta
# inicializar el vector de resultados ni manejar índices. Con la misma
# semilla, el resultado coincide con el del bucle.
set.seed(1)
resultados <- replicate(NUM_LANZAMIENTOS, sample(dado, size = 1))
resultados

### Repetición de una función propia ------------------------------------------

# Cada llamada a tirar_dos_dados() (Sección 1.11) simula un único lanzamiento
# de dos dados; replicate() la repite diez veces.
set.seed(1)
replicate(10, tirar_dos_dados())

### Proporción de dobles al lanzar dos dados ----------------------------------

# Cuando el experimento requiere varias instrucciones, estas se escriben entre
# llaves. Al igual que en una función, el resultado de cada repetición es el
# valor de la última expresión: aquí, TRUE si ambos dados muestran el mismo
# número y FALSE en caso contrario.
NUM_SIMULACIONES <- 10000
set.seed(1)
dobles <- replicate(NUM_SIMULACIONES, {
  dados <- sample(dado, size = 2, replace = TRUE)
  dados[1] == dados[2]
})

# Por la ley de los grandes números, la proporción de dobles se aproxima a su
# probabilidad, 1/6 (0.1667).
sum(dobles) / NUM_SIMULACIONES

### Diferencia entre rep() y replicate() --------------------------------------

# rep() (Sección 1.6.3) evalúa la expresión una sola vez y repite su
# resultado; replicate() vuelve a evaluarla en cada repetición.
set.seed(1)
rep(sample(dado, size = 1), 5)
replicate(5, sample(dado, size = 1))


# 1.16 Los tibbles ------------------------------------------------------------

## 1.16.1 Importación de datos con read_csv() ---------------------------------

# read_csv() lee un fichero de texto con valores separados por comas y
# devuelve un tibble: una tabla cuyas columnas son vectores.
estadisticas_beisbol <- read_csv("datasets/beisbol.csv")

# Escribir su nombre en la consola muestra las diez primeras filas (porque
# tiene más de 20), el número total de filas y el tipo de cada columna.
estadisticas_beisbol

# View() abre el tibble completo en una pestaña del panel de edición, con
# filtros y ordenación interactivos [Figura 1.13, fig:01-ver-tibble].
View(estadisticas_beisbol)

## 1.16.2 Número de filas de un tibble ----------------------------------------

# nrow() es, para un tibble, el equivalente de length() para un vector.
nrow(estadisticas_beisbol)

## 1.16.3 El operador $ -------------------------------------------------------

# $ extrae una columna del tibble y la devuelve como vector, lo que permite
# aplicarle cualquier función. Como el vector tiene 1470 elementos, head()
# imprime solo los doce primeros.
head(estadisticas_beisbol$identificador_jugador, 12)

# Multiplicamos por 100 para pasar de proporciones (entre 0 y 1) a
# porcentajes (entre 0 y 100). La columna contiene valores ausentes, de modo
# que es preciso usar na.rm = TRUE (Sección 1.9.4).
max(estadisticas_beisbol$proporcion_exitos, na.rm = TRUE) * 100

## 1.16.4 Selección de filas con filter() -------------------------------------

# filter() conserva las filas que cumplen la condición. print(n = 5) imprime
# solo las cinco primeras.
estadisticas_beisbol |>
  filter(oportunidades_batear > 500) |>
  print(n = 5)

# Varias llamadas sucesivas a filter() equivalen a unir sus condiciones con
# &. La primera descarta los jugadores sin datos válidos en la proporción de
# éxitos; la segunda se queda con los que tuvieron menos de diez
# oportunidades. Sin la primera, el resultado incluiría además a los 797
# jugadores que no tuvieron ninguna oportunidad.
estadisticas_beisbol |>
  filter(!is.na(proporcion_exitos)) |>
  filter(oportunidades_batear < 10) |>
  print(n = 5)

## 1.16.5 Exportación de datos con write_csv() --------------------------------

# write_csv() guarda un tibble en un fichero CSV. Al no indicar ninguna
# carpeta, el fichero se crea en el directorio de trabajo, es decir, en la
# raíz del proyecto, y no se mezcla con los datos originales de datasets/.
write_csv(estadisticas_beisbol, "beisbol_exportado.csv")

## 1.16.6 Construcción de un tibble a partir de vectores ----------------------

# tibble() agrupa varios vectores de la misma longitud en una tabla, tomando
# como nombre de cada columna el del vector correspondiente.
estatura <- c(1.65, 1.70, 1.82, 1.69, 1.61, 1.57)
peso <- c(70, 73, 90, 68, 58, 62)
nombre <- c("Ana", "Luis", "Marta", "Pedro", "Sara", "Iván")
medidas <- tibble(nombre, estatura, peso)
medidas
