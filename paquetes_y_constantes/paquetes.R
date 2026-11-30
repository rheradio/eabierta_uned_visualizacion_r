# Instala y carga los paquetes del curso ----------------------------------

# El código del curso necesita R 4.4.0 o posterior
if (getRversion() < "4.4.0") {
  stop("Este curso necesita R 4.4.0 o posterior. ",
       "Puede descargarlo de https://cloud.r-project.org/")
}

# Paquetes que se usan en el curso. El orden importa: cuando dos paquetes
# tienen funciones con el mismo nombre, prevalece la del que se carga después.
PAQUETES <- c(
  # Complementos de ggplot2
  "ggrepel", "patchwork", "ggridges", "scales", "ggExtra",
  # Núcleo del curso: gana todos los conflictos (filter, select...)
  "tidyverse"
)

# Obtén los paquetes que aún no se han instalado e instálalos
instalado <- vapply(PAQUETES, function(p) nzchar(system.file(package = p)),
                    logical(1))
if (any(!instalado)) {
  install.packages(PAQUETES[!instalado])
}

# El curso necesita dplyr 1.1.0 o posterior (.by, reframe(), join_by())
if (packageVersion("dplyr") < "1.1.0") {
  install.packages("dplyr")
}

# Carga todos los paquetes
invisible(lapply(PAQUETES, library, character.only = TRUE))

# Comprueba que las funciones homónimas que usa el curso son las previstas
stopifnot(identical(filter, dplyr::filter))
