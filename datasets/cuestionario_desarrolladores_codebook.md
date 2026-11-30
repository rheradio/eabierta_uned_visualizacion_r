# Cuestionario a desarrolladores: diccionario de variables

`cuestionario_desarrolladores.csv` es la traducción al castellano de la
*Stack Overflow Annual Developer Survey 2025* (`developer_survey.csv`),
con las variables categóricas estandarizadas para facilitar su análisis.

- **Observaciones**: 49.191
- **Variables**: 162 (las 172 del original menos 10 de texto libre)
- **Codificación**: UTF-8, separador `,`, ausencias como campo vacío
- **Licencia del original**: ODbL (Open Database License)

Para cargarlo en R con los factores ya declarados:

```r
source("cargar_cuestionario_desarrolladores.R")
cuestionario <- cargar_cuestionario_desarrolladores()
```

## Criterios de traducción y estandarización

1. **Nombres de variable** en `snake_case`, en castellano y sin acentos.
   El prefijo `so_` se refiere siempre a Stack Overflow; el sistema
   operativo se nombra `sistema_operativo_*`. El prefijo `ia_` se refiere
   a la inteligencia artificial.
2. **Etiquetas categóricas** traducidas y abreviadas: se conserva el
   significado, pero no la literalidad del enunciado original, que a
   menudo ocupaba una frase entera y resultaba inservible en una tabla o
   en el eje de una gráfica.
3. **Ausencias**: el original codifica los datos que faltan con la cadena
   `NA`; aquí se dejan como campo vacío, que es lo que `read_csv()`
   interpreta como ausencia.
4. **Preguntas de respuesta múltiple**: cada respuesta es un conjunto de
   etiquetas separadas por `;`. Para analizarlas hay que pasar la variable
   a formato largo con `separate_longer_delim(variable, delim = ";")`.
5. **Nombres de tecnologías** (Python, PostgreSQL, AWS…): son marcas y se
   conservan intactos. Solo se ha traducido la parte descriptiva de unos
   pocos, como `Gemini (Pro, razonamiento)` o `.NET 8 o superior`.
6. **Países**: nombre corto en castellano. Esto unifica etiquetas que el
   original duplicaba, y que sin corregir parten en dos la frecuencia de
   un mismo país: «South Korea» y «Republic of Korea» pasan a ser Corea
   del Sur; «North Korea» y «Democratic People's Republic of Korea»,
   Corea del Norte; «Moldova» y «Republic of Moldova», Moldavia. Los 177
   valores del original quedan así en 174 países.
7. **Divisas**: `código ISO (nombre en castellano)`, p. ej. `EUR (euro)`.
   El original mezclaba tabuladores y espacios como separador.
8. **Variables ordinales**: el CSV guarda solo etiquetas, porque un CSV no
   puede almacenar el orden de un factor. Ese orden está declarado en
   `cargar_cuestionario_desarrolladores.R`.

## Variables descartadas

Se han eliminado las 10 variables de respuesta abierta, cuyo contenido
son textos libres en inglés (una redacción distinta por persona, hasta
175.000 caracteres en un solo caso) que no es posible traducir ni
categorizar de forma automática:

| Variable original | Contenido |
|---|---|
| `AIOpen` | Opinión abierta sobre el futuro del desarrollo con IA |
| `AIExplain` | Explicación abierta sobre el uso de la IA |
| `TechEndorse_13_TEXT` | Criterio propio para respaldar una tecnología |
| `TechOppose_15_TEXT` | Criterio propio para rechazar una tecnología |
| `JobSatPoints_15_TEXT` | Factor propio de satisfacción laboral |
| `SO_Actions_15_TEXT` | Acción propia realizada en Stack Overflow |
| `AIAgentKnowWrite` | Base de conocimiento no listada |
| `AIAgentOrchWrite` | Herramienta de orquestación no listada |
| `AIAgentObsWrite` | Herramienta de observabilidad no listada |
| `AIAgentExtWrite` | Agente externo no listado |

No se han eliminado, en cambio, las variables `*_otros` / `*_otras`: son
también respuestas libres, pero contienen nombres de tecnologías, no
prosa. Se conservan tal cual, sin normalizar (aparecen, por ejemplo,
`Copilot` y `copilot`), y conviene limpiarlas antes de usarlas.

## Tipos de variable

| Tipo | Nº | Descripción |
|---|---|---|
| Numérica | 53 | Se cargan como enteros o reales. |
| Ordinal | 15 | Factor con `ordered = TRUE`. |
| Nominal | 20 | Factor sin orden. |
| Multirrespuesta | 56 | Conjunto de etiquetas separadas por `;`. |
| Respuesta libre | 18 | Nombres de tecnologías sin normalizar. |

### Variables de ordenación

Las variables `respaldo_tecnologia_*`, `rechazo_tecnologia_*`,
`satisfaccion_factor_*` y `so_accion_*` guardan el **puesto** que la
persona asignó a cada elemento de una lista que había que ordenar. El
sufijo numérico es el del cuestionario original: Stack Overflow no
publicó a qué elemento corresponde cada número, así que el sufijo se
mantiene sin traducir para poder cotejarlo con el fichero de partida.

### Categorías residuales de las variables ordinales

Algunas variables ordinales incluyen una respuesta que no pertenece a la
escala («No lo sé», «Prefiere no decirlo»…). Al convertirlas en factor
ordenado esas respuestas pasan a `NA`, pero siguen guardadas en el CSV:

| Variable | Categoría residual |
|---|---|
| `edad` | «Prefiere no decirlo» |
| `nivel_estudios` | «Otros» |
| `tamanio_empresa` | «No sé» |
| `trabajo_remoto` | «A tu elección» |
| `so_antiguedad` | «No usa Stack Overflow» |
| `so_sentido_pertenencia` | «No sé» |
| `so_visita_tras_ia` | «No usa herramientas de IA» |
| `ia_sentimiento` | «No sé» |
| `ia_tareas_complejas` | «No la usa para tareas complejas o no lo sabe» |
| `ia_uso_agentes` | «No, solo en modo copiloto» |
| `ia_agentes_cambio_trabajo` | «No, ha cambiado algo por otros motivos», «No, ha cambiado mucho por otros motivos» |

## Variables

`Valores` es el número de categorías o valores distintos observados; en
las multirrespuesta, el número de etiquetas distintas, no el de
combinaciones. `Ausencias` es el porcentaje de respuestas vacías.

| # | Variable | Tipo | Valores | Ausencias | Descripción | Original |
|---|---|---|---|---|---|---|
| 1 | `id` | numérica | 49.191 | 0,0 % | Identificador anónimo de la respuesta. | `ResponseId` |
| 2 | `perfil` | nominal | 6 | 0,0 % | Relación de la persona con la programación. | `MainBranch` |
| 3 | `edad` | ordinal | 7 | 0,0 % | Intervalo de edad. | `Age` |
| 4 | `nivel_estudios` | ordinal | 8 | 2,1 % | Nivel de estudios más alto alcanzado. | `EdLevel` |
| 5 | `situacion_laboral` | nominal | 6 | 1,7 % | Situación laboral principal. | `Employment` |
| 6 | `situacion_laboral_adicional` | multirrespuesta | 9 | 8,8 % | Otras ocupaciones simultáneas. | `EmploymentAddl` |
| 7 | `anios_experiencia` | numérica | 72 | 12,8 % | Años de experiencia profesional programando. | `WorkExp` |
| 8 | `aprendio_algo_nuevo` | nominal | 3 | 4,7 % | Si aprendió técnicas o lenguajes nuevos el último año. | `LearnCodeChoose` |
| 9 | `medios_aprendizaje` | multirrespuesta | 13 | 31,8 % | Medios con los que aprende a programar. | `LearnCode` |
| 10 | `aprendizaje_ia` | nominal | 5 | 8,1 % | Si lo que aprendió el último año tenía que ver con la IA. | `LearnCodeAI` |
| 11 | `medios_aprendizaje_ia` | multirrespuesta | 13 | 42,6 % | Medios con los que aprendió a usar herramientas de IA. | `AILearnHow` |
| 12 | `anios_programando` | numérica | 78 | 12,5 % | Años programando, incluida la formación. | `YearsCode` |
| 13 | `rol` | nominal | 32 | 11,2 % | Puesto o rol profesional. | `DevType` |
| 14 | `tamanio_empresa` | ordinal | 9 | 30,5 % | Número de empleados de la organización. | `OrgSize` |
| 15 | `tipo_puesto` | nominal | 2 | 32,4 % | Puesto técnico o de responsabilidad sobre personas. | `ICorPM` |
| 16 | `trabajo_remoto` | ordinal | 5 | 31,3 % | Modalidad de trabajo. | `RemoteWork` |
| 17 | `influencia_compra` | nominal | 5 | 23,9 % | Influencia en la compra de tecnología en su organización. | `PurchaseInfluence` |
| 18 | `contexto_eleccion_tecnologia` | nominal | 3 | 23,7 % | Contexto en el que eligió la última tecnología. | `TechEndorseIntro` |
| 19 | `respaldo_tecnologia_1` | numérica | 14 | 26,9 % | Puesto asignado al criterio 1 al respaldar una tecnología. | `TechEndorse_1` |
| 20 | `respaldo_tecnologia_2` | numérica | 14 | 26,9 % | Puesto asignado al criterio 2 al respaldar una tecnología. | `TechEndorse_2` |
| 21 | `respaldo_tecnologia_3` | numérica | 14 | 26,9 % | Puesto asignado al criterio 3 al respaldar una tecnología. | `TechEndorse_3` |
| 22 | `respaldo_tecnologia_4` | numérica | 14 | 26,9 % | Puesto asignado al criterio 4 al respaldar una tecnología. | `TechEndorse_4` |
| 23 | `respaldo_tecnologia_5` | numérica | 14 | 26,9 % | Puesto asignado al criterio 5 al respaldar una tecnología. | `TechEndorse_5` |
| 24 | `respaldo_tecnologia_6` | numérica | 14 | 26,9 % | Puesto asignado al criterio 6 al respaldar una tecnología. | `TechEndorse_6` |
| 25 | `respaldo_tecnologia_7` | numérica | 14 | 26,9 % | Puesto asignado al criterio 7 al respaldar una tecnología. | `TechEndorse_7` |
| 26 | `respaldo_tecnologia_8` | numérica | 14 | 26,9 % | Puesto asignado al criterio 8 al respaldar una tecnología. | `TechEndorse_8` |
| 27 | `respaldo_tecnologia_9` | numérica | 14 | 26,9 % | Puesto asignado al criterio 9 al respaldar una tecnología. | `TechEndorse_9` |
| 28 | `respaldo_tecnologia_13` | numérica | 14 | 26,9 % | Puesto asignado al criterio 13 al respaldar una tecnología. | `TechEndorse_13` |
| 29 | `rechazo_tecnologia_1` | numérica | 15 | 30,4 % | Puesto asignado al criterio 1 al rechazar una tecnología. | `TechOppose_1` |
| 30 | `rechazo_tecnologia_2` | numérica | 15 | 30,4 % | Puesto asignado al criterio 2 al rechazar una tecnología. | `TechOppose_2` |
| 31 | `rechazo_tecnologia_3` | numérica | 15 | 30,4 % | Puesto asignado al criterio 3 al rechazar una tecnología. | `TechOppose_3` |
| 32 | `rechazo_tecnologia_5` | numérica | 15 | 30,4 % | Puesto asignado al criterio 5 al rechazar una tecnología. | `TechOppose_5` |
| 33 | `rechazo_tecnologia_7` | numérica | 15 | 30,4 % | Puesto asignado al criterio 7 al rechazar una tecnología. | `TechOppose_7` |
| 34 | `rechazo_tecnologia_9` | numérica | 15 | 30,4 % | Puesto asignado al criterio 9 al rechazar una tecnología. | `TechOppose_9` |
| 35 | `rechazo_tecnologia_11` | numérica | 14 | 30,4 % | Puesto asignado al criterio 11 al rechazar una tecnología. | `TechOppose_11` |
| 36 | `rechazo_tecnologia_13` | numérica | 15 | 30,4 % | Puesto asignado al criterio 13 al rechazar una tecnología. | `TechOppose_13` |
| 37 | `rechazo_tecnologia_16` | numérica | 15 | 30,4 % | Puesto asignado al criterio 16 al rechazar una tecnología. | `TechOppose_16` |
| 38 | `rechazo_tecnologia_15` | numérica | 16 | 30,4 % | Puesto asignado al criterio 15 al rechazar una tecnología. | `TechOppose_15` |
| 39 | `sector` | nominal | 15 | 31,6 % | Sector de actividad de la organización. | `Industry` |
| 40 | `satisfaccion_factor_1` | numérica | 15 | 49,3 % | Puesto asignado al factor 1 de satisfacción laboral. | `JobSatPoints_1` |
| 41 | `satisfaccion_factor_2` | numérica | 15 | 49,3 % | Puesto asignado al factor 2 de satisfacción laboral. | `JobSatPoints_2` |
| 42 | `satisfaccion_factor_3` | numérica | 15 | 49,3 % | Puesto asignado al factor 3 de satisfacción laboral. | `JobSatPoints_3` |
| 43 | `satisfaccion_factor_4` | numérica | 15 | 49,3 % | Puesto asignado al factor 4 de satisfacción laboral. | `JobSatPoints_4` |
| 44 | `satisfaccion_factor_5` | numérica | 15 | 49,3 % | Puesto asignado al factor 5 de satisfacción laboral. | `JobSatPoints_5` |
| 45 | `satisfaccion_factor_6` | numérica | 15 | 49,3 % | Puesto asignado al factor 6 de satisfacción laboral. | `JobSatPoints_6` |
| 46 | `satisfaccion_factor_7` | numérica | 15 | 49,3 % | Puesto asignado al factor 7 de satisfacción laboral. | `JobSatPoints_7` |
| 47 | `satisfaccion_factor_8` | numérica | 15 | 49,3 % | Puesto asignado al factor 8 de satisfacción laboral. | `JobSatPoints_8` |
| 48 | `satisfaccion_factor_9` | numérica | 15 | 49,3 % | Puesto asignado al factor 9 de satisfacción laboral. | `JobSatPoints_9` |
| 49 | `satisfaccion_factor_10` | numérica | 15 | 49,3 % | Puesto asignado al factor 10 de satisfacción laboral. | `JobSatPoints_10` |
| 50 | `satisfaccion_factor_11` | numérica | 15 | 49,3 % | Puesto asignado al factor 11 de satisfacción laboral. | `JobSatPoints_11` |
| 51 | `satisfaccion_factor_13` | numérica | 15 | 49,3 % | Puesto asignado al factor 13 de satisfacción laboral. | `JobSatPoints_13` |
| 52 | `satisfaccion_factor_14` | numérica | 15 | 49,3 % | Puesto asignado al factor 14 de satisfacción laboral. | `JobSatPoints_14` |
| 53 | `satisfaccion_factor_15` | numérica | 15 | 49,3 % | Puesto asignado al factor 15 de satisfacción laboral. | `JobSatPoints_15` |
| 54 | `satisfaccion_factor_16` | numérica | 15 | 49,3 % | Puesto asignado al factor 16 de satisfacción laboral. | `JobSatPoints_16` |
| 55 | `ia_amenaza_empleo` | nominal | 3 | 26,7 % | Si percibe la IA como una amenaza para su empleo. | `AIThreat` |
| 56 | `cambio_carrera` | nominal | 5 | 27,8 % | Planteamiento o cambio de carrera profesional. | `NewRole` |
| 57 | `num_herramientas_trabajo` | numérica | 114 | 43,9 % | Número de herramientas que usa en el trabajo. | `ToolCountWork` |
| 58 | `num_herramientas_personal` | numérica | 87 | 48,0 % | Número de herramientas que usa a título personal. | `ToolCountPersonal` |
| 59 | `pais` | nominal | 174 | 28,0 % | País de residencia. | `Country` |
| 60 | `moneda` | nominal | 142 | 28,0 % | Divisa en la que declara su salario (código ISO 4217). | `Currency` |
| 61 | `salario_declarado` | numérica | 2.678 | 49,5 % | Salario anual declarado, en la divisa de «moneda». | `CompTotal` |
| 62 | `responde_lenguajes` | nominal | 2 | 34,5 % | Si contestó al bloque de preguntas correspondiente. | `LanguageChoice` |
| 63 | `lenguajes_usados` | multirrespuesta | 42 | 35,6 % | Lenguajes de programación que ha usado. | `LanguageHaveWorkedWith` |
| 64 | `lenguajes_deseados` | multirrespuesta | 42 | 45,0 % | Lenguajes de programación que le gustaría usar. | `LanguageWantToWorkWith` |
| 65 | `lenguajes_admirados` | multirrespuesta | 42 | 52,3 % | Lenguajes de programación que admira. | `LanguageAdmired` |
| 66 | `lenguajes_usados_otros` | libre | 1.897 | 91,9 % | Respuesta libre: Lenguajes de programación que ha usado y no figuraban en la lista. | `LanguagesHaveEntry` |
| 67 | `lenguajes_deseados_otros` | libre | 1.413 | 93,6 % | Respuesta libre: Lenguajes de programación que le gustaría usar y no figuraban en la lista. | `LanguagesWantEntry` |
| 68 | `responde_bbdd` | nominal | 2 | 35,6 % | Si contestó al bloque de preguntas correspondiente. | `DatabaseChoice` |
| 69 | `bbdd_usadas` | multirrespuesta | 30 | 48,1 % | Sistemas de bases de datos que ha usado. | `DatabaseHaveWorkedWith` |
| 70 | `bbdd_deseadas` | multirrespuesta | 30 | 59,9 % | Sistemas de bases de datos que le gustaría usar. | `DatabaseWantToWorkWith` |
| 71 | `bbdd_admiradas` | multirrespuesta | 30 | 64,8 % | Sistemas de bases de datos que admira. | `DatabaseAdmired` |
| 72 | `bbdd_usadas_otras` | libre | 1.130 | 95,6 % | Respuesta libre: Sistemas de bases de datos que ha usado y no figuraban en la lista. | `DatabaseHaveEntry` |
| 73 | `bbdd_deseadas_otras` | libre | 838 | 96,9 % | Respuesta libre: Sistemas de bases de datos que le gustaría usar y no figuraban en la lista. | `DatabaseWantEntry` |
| 74 | `responde_plataformas` | nominal | 2 | 36,4 % | Si contestó al bloque de preguntas correspondiente. | `PlatformChoice` |
| 75 | `plataformas_usadas` | multirrespuesta | 42 | 50,7 % | Plataformas, nubes y herramientas de construcción que ha usado. | `PlatformHaveWorkedWith` |
| 76 | `plataformas_deseadas` | multirrespuesta | 42 | 60,5 % | Plataformas, nubes y herramientas de construcción que le gustaría usar. | `PlatformWantToWorkWith` |
| 77 | `plataformas_admiradas` | multirrespuesta | 42 | 63,8 % | Plataformas, nubes y herramientas de construcción que admira. | `PlatformAdmired` |
| 78 | `plataformas_usadas_otras` | libre | 1.839 | 92,0 % | Respuesta libre: Plataformas, nubes y herramientas de construcción que ha usado y no figuraban en la lista. | `PlatformHaveEntry` |
| 79 | `plataformas_deseadas_otras` | libre | 1.392 | 93,7 % | Respuesta libre: Plataformas, nubes y herramientas de construcción que le gustaría usar y no figuraban en la lista. | `PlatformWantEntry` |
| 80 | `responde_frameworks_web` | nominal | 2 | 36,6 % | Si contestó al bloque de preguntas correspondiente. | `WebframeChoice` |
| 81 | `frameworks_web_usados` | multirrespuesta | 28 | 53,3 % | Frameworks web que ha usado. | `WebframeHaveWorkedWith` |
| 82 | `frameworks_web_deseados` | multirrespuesta | 28 | 64,1 % | Frameworks web que le gustaría usar. | `WebframeWantToWorkWith` |
| 83 | `frameworks_web_admirados` | multirrespuesta | 28 | 68,1 % | Frameworks web que admira. | `WebframeAdmired` |
| 84 | `frameworks_web_usados_otros` | libre | 1.678 | 93,3 % | Respuesta libre: Frameworks web que ha usado y no figuraban en la lista. | `WebframeHaveEntry` |
| 85 | `frameworks_web_deseados_otros` | libre | 1.372 | 94,6 % | Respuesta libre: Frameworks web que le gustaría usar y no figuraban en la lista. | `WebframeWantEntry` |
| 86 | `responde_entornos` | nominal | 2 | 36,8 % | Si contestó al bloque de preguntas correspondiente. | `DevEnvsChoice` |
| 87 | `entornos_usados` | multirrespuesta | 27 | 47,1 % | Entornos de desarrollo que ha usado. | `DevEnvsHaveWorkedWith` |
| 88 | `entornos_deseados` | multirrespuesta | 27 | 58,1 % | Entornos de desarrollo que le gustaría usar. | `DevEnvsWantToWorkWith` |
| 89 | `entornos_admirados` | multirrespuesta | 27 | 60,4 % | Entornos de desarrollo que admira. | `DevEnvsAdmired` |
| 90 | `entornos_usados_otros` | libre | 984 | 94,4 % | Respuesta libre: Entornos de desarrollo que ha usado y no figuraban en la lista. | `DevEnvHaveEntry` |
| 91 | `entornos_deseados_otros` | libre | 739 | 95,7 % | Respuesta libre: Entornos de desarrollo que le gustaría usar y no figuraban en la lista. | `DevEnvWantEntry` |
| 92 | `so_etiquetas_usadas` | multirrespuesta | 20 | 63,6 % | Tecnologías etiquetadas en stack overflow que ha usado. | `SOTagsHaveWorkedWith` |
| 93 | `so_etiquetas_deseadas` | multirrespuesta | 20 | 72,4 % | Tecnologías etiquetadas en stack overflow que le gustaría usar. | `SOTagsWantToWorkWith` |
| 94 | `so_etiquetas_admiradas` | multirrespuesta | 20 | 75,1 % | Tecnologías etiquetadas en stack overflow que admira. | `SOTagsAdmired` |
| 95 | `so_etiquetas_usadas_otras` | libre | 349 | 99,1 % | Respuesta libre: Tecnologías etiquetadas en stack overflow que ha usado y no figuraban en la lista. | `SOTagsHaveEntry` |
| 96 | `so_etiquetas_deseadas_otras` | libre | 325 | 99,1 % | Respuesta libre: Tecnologías etiquetadas en stack overflow que le gustaría usar y no figuraban en la lista. | `SOTagsWant Entry` |
| 97 | `sistema_operativo_personal` | multirrespuesta | 15 | 36,1 % | Sistemas operativos que usa a título personal. | `OpSysPersonal use` |
| 98 | `sistema_operativo_profesional` | multirrespuesta | 15 | 41,3 % | Sistemas operativos que usa en el trabajo. | `OpSysProfessional use` |
| 99 | `colaboracion_usada` | multirrespuesta | 25 | 39,3 % |  | `OfficeStackAsyncHaveWorkedWith` |
| 100 | `colaboracion_deseada` | multirrespuesta | 25 | 52,8 % |  | `OfficeStackAsyncWantToWorkWith` |
| 101 | `colaboracion_admirada` | multirrespuesta | 25 | 54,9 % |  | `OfficeStackAsyncAdmired` |
| 102 | `colaboracion_usada_otras` | libre | 1.199 | 94,7 % | Respuesta libre de la pregunta anterior. | `OfficeStackHaveEntry` |
| 103 | `colaboracion_deseada_otras` | libre | 811 | 96,7 % | Respuesta libre de la pregunta anterior. | `OfficeStackWantEntry` |
| 104 | `comunicacion_usada` | multirrespuesta | 18 | 38,9 % |  | `CommPlatformHaveWorkedWith` |
| 105 | `comunicacion_deseada` | multirrespuesta | 18 | 52,5 % |  | `CommPlatformWantToWorkWith` |
| 106 | `comunicacion_admirada` | multirrespuesta | 18 | 53,5 % |  | `CommPlatformAdmired` |
| 107 | `comunicacion_usada_otras` | libre | 677 | 97,0 % | Respuesta libre de la pregunta anterior. | `CommPlatformHaveEntr` |
| 108 | `comunicacion_deseada_otras` | libre | 584 | 97,6 % | Respuesta libre de la pregunta anterior. | `CommPlatformWantEntr` |
| 109 | `responde_modelos_ia` | nominal | 2 | 38,5 % | Si contestó al bloque de preguntas correspondiente. | `AIModelsChoice` |
| 110 | `modelos_ia_usados` | multirrespuesta | 17 | 66,9 % | Modelos de ia que ha usado. | `AIModelsHaveWorkedWith` |
| 111 | `modelos_ia_deseados` | multirrespuesta | 17 | 75,9 % | Modelos de ia que le gustaría usar. | `AIModelsWantToWorkWith` |
| 112 | `modelos_ia_admirados` | multirrespuesta | 17 | 77,1 % | Modelos de ia que admira. | `AIModelsAdmired` |
| 113 | `modelos_ia_usados_otros` | libre | 461 | 98,4 % | Respuesta libre: Modelos de ia que ha usado y no figuraban en la lista. | `AIModelsHaveEntry` |
| 114 | `modelos_ia_deseados_otros` | libre | 301 | 99,0 % | Respuesta libre: Modelos de ia que le gustaría usar y no figuraban en la lista. | `AIModelsWantEntry` |
| 115 | `so_tiene_cuenta` | nominal | 3 | 33,3 % | Si tiene cuenta en Stack Overflow. | `SOAccount` |
| 116 | `so_frecuencia_visita` | ordinal | 7 | 33,5 % | Frecuencia con la que visita Stack Overflow. | `SOVisitFreq` |
| 117 | `so_antiguedad` | ordinal | 7 | 33,7 % | Tiempo que lleva usando Stack Overflow. | `SODuration` |
| 118 | `so_frecuencia_participacion` | ordinal | 8 | 34,5 % | Frecuencia con la que participa en Stack Overflow. | `SOPartFreq` |
| 119 | `so_contenido_deseado` | multirrespuesta | 12 | 53,6 % | Contenidos que le gustaría encontrar en Stack Overflow. | `SO_Dev_Content` |
| 120 | `so_accion_1` | numérica | 15 | 46,6 % | Puesto asignado a la acción 1 realizada en Stack Overflow. | `SO_Actions_1` |
| 121 | `so_accion_16` | numérica | 10 | 50,5 % | Puesto asignado a la acción 16 realizada en Stack Overflow. | `SO_Actions_16` |
| 122 | `so_accion_3` | numérica | 15 | 46,6 % | Puesto asignado a la acción 3 realizada en Stack Overflow. | `SO_Actions_3` |
| 123 | `so_accion_4` | numérica | 15 | 46,6 % | Puesto asignado a la acción 4 realizada en Stack Overflow. | `SO_Actions_4` |
| 124 | `so_accion_5` | numérica | 15 | 46,6 % | Puesto asignado a la acción 5 realizada en Stack Overflow. | `SO_Actions_5` |
| 125 | `so_accion_6` | numérica | 15 | 46,6 % | Puesto asignado a la acción 6 realizada en Stack Overflow. | `SO_Actions_6` |
| 126 | `so_accion_9` | numérica | 15 | 46,6 % | Puesto asignado a la acción 9 realizada en Stack Overflow. | `SO_Actions_9` |
| 127 | `so_accion_7` | numérica | 15 | 46,6 % | Puesto asignado a la acción 7 realizada en Stack Overflow. | `SO_Actions_7` |
| 128 | `so_accion_10` | numérica | 15 | 46,6 % | Puesto asignado a la acción 10 realizada en Stack Overflow. | `SO_Actions_10` |
| 129 | `so_accion_15` | numérica | 15 | 46,6 % | Puesto asignado a la acción 15 realizada en Stack Overflow. | `SO_Actions_15` |
| 130 | `so_sentido_pertenencia` | ordinal | 6 | 35,5 % | Sentimiento de pertenencia a la comunidad de Stack Overflow. | `SOComm` |
| 131 | `so_visita_tras_ia` | ordinal | 5 | 37,4 % | Con qué frecuencia acude a Stack Overflow tras usar la IA. | `SOFriction` |
| 132 | `ia_uso` | ordinal | 5 | 31,5 % | Frecuencia de uso de herramientas de IA. | `AISelect` |
| 133 | `ia_sentimiento` | ordinal | 6 | 32,0 % | Actitud hacia las herramientas de IA. | `AISent` |
| 134 | `ia_confianza` | ordinal | 5 | 32,3 % | Confianza en la exactitud de lo que produce la IA. | `AIAcc` |
| 135 | `ia_tareas_complejas` | ordinal | 6 | 32,3 % | Valoración de la IA ante tareas complejas. | `AIComplex` |
| 136 | `ia_tarea_ahora_parcial` | multirrespuesta | 14 | 57,3 % | Tareas que hoy resuelve parcialmente con IA. | `AIToolCurrently partially AI` |
| 137 | `ia_tarea_descartada` | multirrespuesta | 14 | 48,4 % | Tareas en las que no piensa usar la IA. | `AIToolDon't plan to use AI for this task` |
| 138 | `ia_tarea_prevista_parcial` | multirrespuesta | 14 | 54,1 % | Tareas que prevé resolver parcialmente con IA. | `AIToolPlan to partially use AI` |
| 139 | `ia_tarea_prevista_mayoritaria` | multirrespuesta | 14 | 73,9 % | Tareas que prevé resolver mayoritariamente con IA. | `AIToolPlan to mostly use AI` |
| 140 | `ia_tarea_ahora_mayoritaria` | multirrespuesta | 14 | 77,2 % | Tareas que hoy resuelve mayoritariamente con IA. | `AIToolCurrently mostly AI` |
| 141 | `ia_frustraciones` | multirrespuesta | 7 | 35,9 % | Aspectos frustrantes del uso de la IA. | `AIFrustration` |
| 142 | `ia_uso_agentes` | ordinal | 6 | 35,1 % | Uso de agentes de IA en el trabajo. | `AIAgents` |
| 143 | `ia_agentes_cambio_trabajo` | ordinal | 5 | 35,6 % | Si los agentes han cambiado su forma de trabajar. | `AIAgentChange` |
| 144 | `ia_agentes_ambitos` | multirrespuesta | 10 | 75,0 % | Ámbitos en los que usa agentes de IA. | `AIAgent_Uses` |
| 145 | `ia_agentes_tareas` | multirrespuesta | 8 | 88,2 % | Tareas concretas que resuelve con agentes de IA. | `AgentUsesGeneral` |
| 146 | `ia_agentes_impacto_de_acuerdo` | multirrespuesta | 8 | 79,4 % | Beneficios de los agentes de IA con los que está de acuerdo. | `AIAgentImpactSomewhat agree` |
| 147 | `ia_agentes_impacto_neutral` | multirrespuesta | 8 | 80,3 % | Beneficios de los agentes de IA con los que está neutral. | `AIAgentImpactNeutral` |
| 148 | `ia_agentes_impacto_en_desacuerdo` | multirrespuesta | 8 | 88,2 % | Beneficios de los agentes de IA con los que está en desacuerdo. | `AIAgentImpactSomewhat disagree` |
| 149 | `ia_agentes_impacto_muy_de_acuerdo` | multirrespuesta | 8 | 86,4 % | Beneficios de los agentes de IA con los que está muy de acuerdo. | `AIAgentImpactStrongly agree` |
| 150 | `ia_agentes_impacto_muy_en_desacuerdo` | multirrespuesta | 8 | 92,3 % | Beneficios de los agentes de IA con los que está muy en desacuerdo. | `AIAgentImpactStrongly disagree` |
| 151 | `ia_agentes_retos_neutral` | multirrespuesta | 7 | 56,7 % | Retos de los agentes de IA con los que está neutral. | `AIAgentChallengesNeutral` |
| 152 | `ia_agentes_retos_en_desacuerdo` | multirrespuesta | 7 | 75,4 % | Retos de los agentes de IA con los que está en desacuerdo. | `AIAgentChallengesSomewhat disagree` |
| 153 | `ia_agentes_retos_muy_de_acuerdo` | multirrespuesta | 7 | 53,0 % | Retos de los agentes de IA con los que está muy de acuerdo. | `AIAgentChallengesStrongly agree` |
| 154 | `ia_agentes_retos_de_acuerdo` | multirrespuesta | 7 | 55,4 % | Retos de los agentes de IA con los que está de acuerdo. | `AIAgentChallengesSomewhat agree` |
| 155 | `ia_agentes_retos_muy_en_desacuerdo` | multirrespuesta | 7 | 81,1 % | Retos de los agentes de IA con los que está muy en desacuerdo. | `AIAgentChallengesStrongly disagree` |
| 156 | `ia_agentes_bases_conocimiento` | multirrespuesta | 16 | 93,1 % | Bases de conocimiento que usa con agentes. | `AIAgentKnowledge` |
| 157 | `ia_agentes_orquestacion` | multirrespuesta | 19 | 92,4 % | Herramientas de orquestación de agentes. | `AIAgentOrchestration` |
| 158 | `ia_agentes_observabilidad` | multirrespuesta | 16 | 94,5 % | Herramientas de observabilidad y seguridad de agentes. | `AIAgentObserveSecure` |
| 159 | `ia_agentes_externos` | multirrespuesta | 20 | 83,1 % | Agentes externos que utiliza. | `AIAgentExternal` |
| 160 | `ia_cuando_pedir_ayuda_humana` | multirrespuesta | 10 | 40,7 % | Situaciones en que prefiere ayuda de personas. | `AIHuman` |
| 161 | `salario_anual_usd` | numérica | 6.237 | 51,3 % | Salario anual convertido a dólares estadounidenses. | `ConvertedCompYearly` |
| 162 | `satisfaccion_laboral` | numérica | 11 | 45,8 % | Satisfacción laboral en una escala de 0 a 10. | `JobSat` |

## Categorías de cada variable ordinal y nominal

Las ordinales se listan de menor a mayor; las nominales, en el orden del
cuestionario. Entre paréntesis, el número de respuestas.

**`edad`** (ordinal)

1. 18 a 24 años (9.210)
2. 25 a 34 años (16.519)
3. 35 a 44 años (13.241)
4. 45 a 54 años (6.275)
5. 55 a 64 años (2.626)
6. 65 años o más (942)
- *residual*: Prefiere no decirlo (378)

**`nivel_estudios`** (ordinal)

1. Primaria (582)
2. Secundaria (3.631)
3. Universitarios sin titular (6.182)
4. Ciclo formativo superior (1.562)
5. Grado (20.278)
6. Máster (12.589)
7. Doctorado o título profesional (2.624)
- *residual*: Otros (701)

**`tamanio_empresa`** (ordinal)

1. Solo yo (1.763)
2. Menos de 20 empleados (5.600)
3. De 20 a 99 empleados (6.688)
4. De 100 a 499 empleados (6.109)
5. De 500 a 999 empleados (2.361)
6. De 1.000 a 4.999 empleados (4.156)
7. De 5.000 a 9.999 empleados (1.604)
8. 10.000 empleados o más (4.965)
- *residual*: No sé (932)

**`trabajo_remoto`** (ordinal)

1. Presencial (6.042)
2. Híbrido (más presencial) (6.732)
3. Híbrido (más flexible) (5.831)
4. Remoto (10.931)
- *residual*: A tu elección (4.244)

**`so_frecuencia_visita`** (ordinal)

1. Menos de una vez al año (936)
2. Menos de una vez cada 2 o 3 meses (1.342)
3. Mensualmente o menos (3.511)
4. Varias veces al mes o semanalmente (9.649)
5. Varias veces por semana (9.156)
6. A diario o casi (5.454)
7. Varias veces al día (2.662)

**`so_antiguedad`** (ordinal)

1. Menos de un año (868)
2. Entre 1 y 3 años (2.134)
3. Entre 3 y 5 años (4.009)
4. Entre 5 y 10 años (10.258)
5. Entre 10 y 15 años (10.777)
6. Más de 15 años (3.983)
- *residual*: No usa Stack Overflow (598)

**`so_frecuencia_participacion`** (ordinal)

1. Nunca ha participado (9.964)
2. Menos de una vez al año (12.067)
3. Menos de una vez cada 2 o 3 meses (4.589)
4. Mensualmente o menos (2.426)
5. Varias veces al mes o semanalmente (1.906)
6. Varias veces por semana (759)
7. A diario o casi (335)
8. Varias veces al día (182)

**`so_sentido_pertenencia`** (ordinal)

1. No, en absoluto (4.624)
2. No, no mucho (9.956)
3. Indiferente (6.400)
4. Sí, algo (7.392)
5. Sí, claramente (3.038)
- *residual*: No sé (296)

**`so_visita_tras_ia`** (ordinal)

1. Casi nunca (13.213)
2. Menos de la mitad de las veces (5.698)
3. La mitad de las veces (2.790)
4. Más de la mitad de las veces (2.295)
- *residual*: No usa herramientas de IA (6.791)

**`ia_uso`** (ordinal)

1. No, y no piensa usarlas (5.454)
2. No, pero piensa usarlas (1.797)
3. Sí, mensualmente o menos (4.628)
4. Sí, semanalmente (5.958)
5. Sí, a diario (15.883)

**`ia_sentimiento`** (ordinal)

1. Muy desfavorable (3.219)
2. Desfavorable (3.621)
3. Indiferente (5.880)
4. Favorable (12.311)
5. Muy favorable (7.677)
- *residual*: No sé (759)

**`ia_confianza`** (ordinal)

1. Desconfía mucho (6.533)
2. Desconfía algo (8.685)
3. Ni confía ni desconfía (7.162)
4. Confía algo (9.869)
5. Confía mucho (1.048)

**`ia_tareas_complejas`** (ordinal)

1. Muy mala (5.844)
2. Mala (7.328)
3. Ni buena ni mala (4.688)
4. Buena, sin más (8.384)
5. Muy buena (1.457)
- *residual*: No la usa para tareas complejas o no lo sabe (5.582)

**`ia_uso_agentes`** (ordinal)

1. No, y no piensa usarlos (12.082)
2. No, pero piensa usarlos (5.561)
3. Sí, mensualmente o menos (2.498)
4. Sí, semanalmente (2.868)
5. Sí, a diario (4.509)
- *residual*: No, solo en modo copiloto (4.401)

**`ia_agentes_cambio_trabajo`** (ordinal)

1. Nada o casi nada (13.097)
2. Sí, algo (11.171)
3. Sí, mucho (5.178)
- *residual*: No, ha cambiado algo por otros motivos (1.410)
- *residual*: No, ha cambiado mucho por otros motivos (822)

**`perfil`** (nominal)

- Desarrollador profesional (37.467)
- Programa ocasionalmente (4.894)
- Antiguo desarrollador profesional (1.325)
- Trabaja con desarrolladores (996)
- Programa por afición (1.924)
- Aprendiendo a programar (2.585)

**`situacion_laboral`** (nominal)

- Empleado (33.750)
- Autónomo (6.708)
- Estudiante (4.428)
- Desempleado (2.227)
- Jubilado (708)
- Prefiere no decirlo (518)

**`aprendio_algo_nuevo`** (nominal)

- Sí, empieza a programar o estudia (1.995)
- Sí, técnicas o lenguajes nuevos (32.362)
- No (12.501)

**`aprendizaje_ia`** (nominal)

- Sí, IA por motivos profesionales (16.403)
- Sí, IA por interés personal (14.027)
- No, otros temas por motivos profesionales (4.625)
- No, otros temas por interés personal (5.282)
- No aprendió nada el último año (4.864)

**`rol`** (nominal)

- Desarrollador full stack (12.351)
- Desarrollador back end (6.453)
- Desarrollador front end (1.974)
- Desarrollador de escritorio o empresarial (1.919)
- Desarrollador móvil (1.391)
- Desarrollador de sistemas embebidos (1.274)
- Desarrollador de videojuegos o gráficos (451)
- Desarrollador de QA o pruebas (343)
- Desarrollador de aplicaciones de IA (236)
- Arquitecto de software o soluciones (2.684)
- Ingeniero de IA o aprendizaje automático (677)
- Ingeniero DevOps (1.053)
- Ingeniero de infraestructura en la nube (441)
- Ingeniero de datos (770)
- Científico de datos (574)
- Científico aplicado (297)
- Investigador académico (1.131)
- Analista de datos o de negocio (351)
- Analista o ingeniero financiero (94)
- Administrador de bases de datos (175)
- Administrador de sistemas (480)
- Profesional de ciberseguridad (370)
- Ingeniero o analista de soporte (251)
- Profesional de UX o diseño de interfaces (115)
- Jefe de ingeniería (1.068)
- Jefe de proyecto (302)
- Jefe de producto (205)
- Alta dirección (528)
- Fundador de empresa (431)
- Estudiante (3.008)
- Jubilado (458)
- Otros (1.825)

**`tipo_puesto`** (nominal)

- Técnico (28.341)
- Responsable eq. (4.902)

**`influencia_compra`** (nominal)

- Sí, en una compra importante (7.430)
- Sí, en una compra menor (3.113)
- Sí, recomendó software libre que se adoptó (5.794)
- Sí, recomendó algo que no se adoptó (1.403)
- No (19.697)

**`contexto_eleccion_tecnologia`** (nominal)

- Trabajo (25.947)
- Proyecto personal (9.793)
- Estudios (1.816)

**`sector`** (nominal)

- Desarrollo de software (16.282)
- Diseño y servicios informáticos (894)
- Internet y telecomunicaciones (1.698)
- Fintech (1.690)
- Banca y servicios financieros (1.437)
- Seguros (434)
- Sanidad (1.397)
- Industria manufacturera (1.315)
- Energía (742)
- Transporte y logística (910)
- Comercio y servicios al consumidor (1.053)
- Medios y publicidad (773)
- Educación superior (1.167)
- Administración pública (1.183)
- Otros (2.667)

**`ia_amenaza_empleo`** (nominal)

- Sí (5.420)
- No (22.958)
- No sé (7.700)

**`cambio_carrera`** (nominal)

- No se lo ha planteado (16.205)
- Se lo ha planteado algo (10.233)
- Se lo ha planteado seriamente (5.253)
- Ha cambiado voluntariamente (3.111)
- Ha cambiado forzosamente (725)

**`so_tiene_cuenta`** (nominal)

- Sí (26.696)
- No (3.917)
- No lo recuerda (2.184)

