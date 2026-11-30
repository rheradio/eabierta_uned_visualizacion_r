# Fuentes de las gráficas -------------------------------------------------

# Las figuras del curso se componen con la fuente Carlito, la misma del
# texto de los apuntes. Con CURSO <- TRUE, se carga mediante el paquete
# showtext, siempre que este y la fuente estén instalados en el equipo. Si no
# lo están, se muestra un aviso y las gráficas usan la fuente por defecto,
# sin que el código se detenga.
CURSO <- TRUE
fuente_carlito <- CURSO &&
  requireNamespace("showtext", quietly = TRUE) &&
  tryCatch({
    sysfonts::font_add(family = "Carlito", regular = "Carlito-Regular.ttf",
                       bold = "Carlito-Bold.ttf", italic = "Carlito-Italic.ttf",
                       bolditalic = "Carlito-BoldItalic.ttf")
    TRUE
  }, error = function(e) FALSE)
if (fuente_carlito) {
  showtext::showtext_auto()
  theme_set(theme_minimal(base_size = 9.46, base_family = "Carlito"))
} else {
  if (CURSO) {
    message("No se encuentra la fuente Carlito con la que se compusieron ",
            "las figuras del curso: las gráficas usarán la fuente por ",
            "defecto.")
  }
  theme_set(theme_minimal(base_size = 9.46))
}
# Fuente del código que aparece dentro de las gráficas
FUENTE_CODIGO <- "mono"

# Colores -----------------------------------------------------------------
AZUL <- "#3C74EB"
ROJO <- "#EA2A31"
AMARILLO <- "#EBC12A"
VERDE <- "#009245"
MARRON <- "#994D4D"
GRIS <- "#51546B"
COLORES <- c(AZUL, ROJO, AMARILLO, VERDE, MARRON, GRIS)

# Formas de puntos --------------------------------------------------------
CIRCULO <- 21
CIRCULO_HUECO <- 1
CUADRADO <- 22
CUADRADO_HUECO <- 0
TRIANGULO <- 24
TRIANGULO_HUECO <- 2
TRIANGULO_INV <- 25
TRIANGULO_INV_HUECO <- 6
FORMAS_RELLENAS <- c(TRIANGULO, TRIANGULO_INV)
FORMAS_HUECAS <- c(TRIANGULO_HUECO, TRIANGULO_INV_HUECO)

# Guardar gráfica ---------------------------------------------------------

# Guarda la gráfica en un PDF con las medidas del curso. Si la carpeta de
# destino (p. ej., graficas/) no existe, la crea.
guardar_grafica <- function(grafica, archivo, prop_ancho_pagina = 1,
                            prop_altura = 0.62) {
  tw <- 455.24411 / 72.27 # 6.299 pulgadas = 16 cm
  ancho <- prop_ancho_pagina * tw
  dir.create(dirname(archivo), showWarnings = FALSE, recursive = TRUE)
  ggsave(archivo, grafica, width = ancho, height = prop_altura * ancho,
         units = "in", device = cairo_pdf)
}

