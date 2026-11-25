# language: es
Característica: TS26 - Nombres de identificadores consistentes en la API
  Como Netflix
  Quiero que cada identificador diga a qué se refiere
  Para integrarme sin tener que adivinar qué representa cada campo

  Regla: El identificador de una película se llama id_pelicula
    @wip
    Escenario: NI1 - Alta de película
      Cuando envío la película "Matrix" con id_pelicula "matrix", año "1999" y género "Ciencia ficción"
      Entonces el alta se da exitosamente
      Y la respuesta informa la película registrada con id_pelicula "matrix"
    @wip
    Escenario: NI2 - Rechazo en el lote de películas
      Dado un lote con la película válida con id_pelicula "matrix" y la película con id_pelicula "alien" sin el campo "titulo"
      Cuando envío el lote
      Entonces la respuesta informa como rechazada la película con id_pelicula "alien"
      Y el motivo del rechazo es campos faltantes
    @wip
    Escenario: NI3 - Consulta de película
      Dado que existe la película con id_pelicula "matrix"
      Cuando consulto la película con id_pelicula "matrix"
      Entonces la respuesta informa la película con id_pelicula "matrix"

  Regla: El identificador de una serie se llama id_serie y el de sus capítulos id_capitulo
    @wip
    Escenario: NI4 - Alta de serie
      Cuando envío la serie "Dark" con id_serie "dark" y una temporada 1 con el capítulo con id_capitulo "dark-1x01"
      Entonces el alta se da exitosamente
      Y la respuesta informa la serie con id_serie "dark"
    @wip
    Escenario: NI5 - Consulta de serie
      Dado que existe la serie con id_serie "dark" con el capítulo con id_capitulo "dark-1x01" en la temporada 1
      Cuando consulto la serie con id_serie "dark"
      Entonces la respuesta informa la serie con id_serie "dark"
      Y la temporada 1 informa el capítulo con id_capitulo "dark-1x01"
    @wip
    Escenario: NI6 - Agregar capítulo a una serie
      Dado que existe la serie con id_serie "dark" con el capítulo con id_capitulo "dark-1x01" en la temporada 1
      Cuando agrego a la temporada 1 de la serie con id_serie "dark" el capítulo con id_capitulo "dark-1x02"
      Entonces el alta se da exitosamente
      Y la respuesta informa el capítulo con id_capitulo "dark-1x02"

  Regla: El identificador de una miniserie se llama id_miniserie y el de sus capítulos id_capitulo
    @wip
    Escenario: NI7 - Alta de miniserie
      Cuando envío la miniserie "Chernobyl" con id_miniserie "chernobyl" y el capítulo con id_capitulo "chernobyl-01"
      Entonces el alta se da exitosamente
      Y la respuesta informa la miniserie con id_miniserie "chernobyl"
    @wip
    Escenario: NI8 - Consulta de miniserie
      Dado que existe la miniserie con id_miniserie "chernobyl" con el capítulo con id_capitulo "chernobyl-01"
      Cuando consulto la miniserie con id_miniserie "chernobyl"
      Entonces la respuesta informa la miniserie con id_miniserie "chernobyl"
      Y la respuesta informa el capítulo con id_capitulo "chernobyl-01"
    @wip
    Escenario: NI9 - Agregar capítulo a una miniserie
      Dado que existe la miniserie con id_miniserie "chernobyl" con el capítulo con id_capitulo "chernobyl-01"
      Cuando agrego a la miniserie con id_miniserie "chernobyl" el capítulo con id_capitulo "chernobyl-02"
      Entonces el alta se da exitosamente
      Y la respuesta informa el capítulo con id_capitulo "chernobyl-02"

  Regla: Al registrar una visualización, lo visualizado se envía como id_visualizable y se informa con su identificador propio

    Antecedentes:
      Dado que el cliente con mail "juan@..." está registrado
    @wip
    Esquema del escenario: NI10 - Registrar visualización
      Dado que existe <visualizable> con <campo> "<identificador>"
      Cuando la plataforma informa que el cliente con mail "juan@..." visualizó el id_visualizable "<identificador>"
      Entonces la operación es exitosa
      Y la respuesta informa el visualizable con <campo> "<identificador>"

      Ejemplos:
        | visualizable                 | campo       | identificador |
        | la película                  | id_pelicula | matrix        |
        | el capítulo de una serie     | id_capitulo | dark-1x01     |
        | el capítulo de una miniserie | id_capitulo | chernobyl-01  |

  Regla: Cuando puede ser una película, una serie o una miniserie, el identificador se llama id_contenido
    @wip
    Escenario: NI11 - Novedades
      Dado que hoy es "2026-11-15"
      Y que el cliente con mail "juan@..." está registrado
      Y existe la película con id_pelicula "matrix" cargada el "2026-11-12"
      Y existe la serie con id_serie "dark" cargada el "2026-11-13"
      Y existe la miniserie con id_miniserie "chernobyl" cargada el "2026-11-14"
      Cuando el cliente con mail "juan@..." consulta las novedades
      Entonces cada novedad se informa con su id_contenido
      Y las novedades incluyen los id_contenido "matrix", "dark" y "chernobyl"
    @wip
    Escenario: NI12 - Likes semanales
      Dado que hoy es "2026-11-17"
      Y que el cliente con mail "juan@..." está registrado
      Y existe la película con id_pelicula "matrix"
      Y que el cliente con mail "juan@..." calificó con 4 el contenido con id_contenido "matrix"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe contiene un registro con id_contenido "matrix" con 1 like, 0 dislikes y 0 neutrales
      Y ningún registro informa el campo "contenido"

  Regla: Los nombres viejos ya no se aceptan
    @wip
    Escenario: NI13 - Nombre viejo
      Cuando envío la película "Matrix" con el campo "identificador" en lugar de "id_pelicula"
      Entonces el alta falla
      Y el error indica que hay campos faltantes
