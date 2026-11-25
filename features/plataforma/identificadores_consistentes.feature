# language: es
Característica: TS26 - Nombres de identificadores consistentes en la API
  Como Netflix
  Quiero que cada identificador diga a qué se refiere
  Para integrarme sin tener que adivinar qué representa cada campo

  Regla: El identificador de una película se llama id_contenido_visualizable, porque es un contenido y un visualizable
    Escenario: NI1 - Alta de película
      Cuando envío la película "Matrix" con id_contenido_visualizable "matrix", año "1999" y género "Ciencia ficción"
      Entonces el alta se da exitosamente
      Y la respuesta informa la película registrada con id_contenido_visualizable "matrix"
      Y la respuesta no informa el campo "id"

    Escenario: NI2 - Rechazo en el lote de películas
      Dado un lote con la película válida con id_contenido_visualizable "matrix" y la película con id_contenido_visualizable "alien" sin el campo "titulo"
      Cuando envío el lote
      Entonces la respuesta informa como rechazada la película con id_contenido_visualizable "alien"
      Y el motivo del rechazo es campos faltantes
    @wip
    Escenario: NI3 - Consulta de película
      Dado que existe la película con id_contenido_visualizable "matrix"
      Cuando consulto la película con id_contenido_visualizable "matrix"
      Entonces la respuesta informa la película con id_contenido_visualizable "matrix"
      Y la respuesta no informa el campo "id"

  Regla: El identificador de una serie se llama id_contenido y el de sus capítulos id_visualizable
    @wip
    Escenario: NI4 - Alta de serie
      Cuando envío la serie "Dark" con id_contenido "dark" y una temporada 1 con el capítulo con id_visualizable "dark-1x01"
      Entonces el alta se da exitosamente
      Y la respuesta informa la serie con id_contenido "dark"
      Y la respuesta no informa el campo "id"
    @wip
    Escenario: NI5 - Consulta de serie
      Dado que existe la serie con id_contenido "dark" con el capítulo con id_visualizable "dark-1x01" en la temporada 1
      Cuando consulto la serie con id_contenido "dark"
      Entonces la respuesta informa la serie con id_contenido "dark"
      Y la temporada 1 informa el capítulo con id_visualizable "dark-1x01"
    @wip
    Escenario: NI6 - Agregar capítulo a una serie
      Dado que existe la serie con id_contenido "dark" con el capítulo con id_visualizable "dark-1x01" en la temporada 1
      Cuando agrego a la temporada 1 de la serie con id_contenido "dark" el capítulo con id_visualizable "dark-1x02"
      Entonces el alta se da exitosamente
      Y la respuesta informa el capítulo con id_visualizable "dark-1x02"

  Regla: El identificador de una miniserie se llama id_contenido y el de sus capítulos id_visualizable
    @wip
    Escenario: NI7 - Alta de miniserie
      Cuando envío la miniserie "Chernobyl" con id_contenido "chernobyl" y el capítulo con id_visualizable "chernobyl-01"
      Entonces el alta se da exitosamente
      Y la respuesta informa la miniserie con id_contenido "chernobyl"
      Y la respuesta no informa el campo "id"
    @wip
    Escenario: NI8 - Consulta de miniserie
      Dado que existe la miniserie con id_contenido "chernobyl" con el capítulo con id_visualizable "chernobyl-01"
      Cuando consulto la miniserie con id_contenido "chernobyl"
      Entonces la respuesta informa la miniserie con id_contenido "chernobyl"
      Y la respuesta informa el capítulo con id_visualizable "chernobyl-01"
    @wip
    Escenario: NI9 - Agregar capítulo a una miniserie
      Dado que existe la miniserie con id_contenido "chernobyl" con el capítulo con id_visualizable "chernobyl-01"
      Cuando agrego a la miniserie con id_contenido "chernobyl" el capítulo con id_visualizable "chernobyl-02"
      Entonces el alta se da exitosamente
      Y la respuesta informa el capítulo con id_visualizable "chernobyl-02"

  Regla: Al registrar una visualización, lo visualizado se envía y se informa como id_visualizable

    Antecedentes:
      Dado que el cliente con mail "juan@gmail.com" está registrado
    @wip
    Esquema del escenario: NI10 - Registrar visualización
      Dado que existe <visualizable> con <campo> "<identificador>"
      Cuando la plataforma informa que el cliente con mail "juan@gmail.com" visualizó el id_visualizable "<identificador>"
      Entonces la operación es exitosa
      Y la respuesta informa el visualizable con id_visualizable "<identificador>"

      Ejemplos:
        | visualizable                 | campo                     | identificador |
        | la película                  | id_contenido_visualizable | matrix        |
        | el capítulo de una serie     | id_visualizable           | dark-1x01     |
        | el capítulo de una miniserie | id_visualizable           | chernobyl-01  |

  Regla: El identificador de una visualización se llama id_visualizacion

    Antecedentes:
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y que existe la película con id_contenido_visualizable "matrix"
    @wip
    Escenario: NI11 - Visualización registrada
      Cuando la plataforma informa que el cliente con mail "juan@gmail.com" visualizó el id_visualizable "matrix"
      Entonces la respuesta informa la visualización con su id_visualizacion
      Y la respuesta no informa el campo "id"
    @wip
    Escenario: NI12 - Calificar una visualización
      Dado que la plataforma informó que el cliente con mail "juan@gmail.com" visualizó el id_visualizable "matrix"
      Cuando el cliente califica con 4 esa visualización
      Entonces la respuesta informa la calificación con el id_visualizacion de esa visualización

  Regla: Cuando puede ser una película, una serie o una miniserie, el identificador se llama id_contenido
    @wip
    Escenario: NI13 - Novedades
      Dado que hoy es "2026-11-15"
      Y que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película con id_contenido_visualizable "matrix" cargada el "2026-11-12"
      Y existe la serie con id_contenido "dark" cargada el "2026-11-13"
      Y existe la miniserie con id_contenido "chernobyl" cargada el "2026-11-14"
      Cuando el cliente con mail "juan@gmail.com" consulta las novedades
      Entonces cada novedad se informa con su id_contenido
      Y las novedades incluyen los id_contenido "matrix", "dark" y "chernobyl"
    @wip
    Escenario: NI14 - Likes semanales
      Dado que hoy es "2026-11-17"
      Y que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película con id_contenido_visualizable "matrix"
      Y que el cliente con mail "juan@gmail.com" calificó con 4 el contenido con id_contenido "matrix"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe contiene un registro con id_contenido "matrix" con 1 like, 0 dislikes y 0 neutrales
      Y ningún registro informa el campo "contenido"
    @wip
    Escenario: NI15 - Agregar a mi lista
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película con id_contenido_visualizable "matrix"
      Cuando el cliente con mail "juan@gmail.com" agrega a su lista el id_contenido "matrix"
      Entonces se agrega a su lista
      Y su lista informa el contenido con id_contenido "matrix"
    @wip
    Escenario: NI16 - Sugerencias
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película con id_contenido_visualizable "matrix"
      Cuando el cliente con mail "juan@gmail.com" pide sugerencias
      Entonces cada sugerencia se informa con su id_contenido
      Y las sugerencias incluyen el id_contenido "matrix"
    @wip
    Escenario: NI17 - Detalle de contenido
      Dado que existe la película con id_contenido_visualizable "matrix"
      Cuando consulto el detalle del contenido con id_contenido "matrix"
      Entonces el detalle informa el contenido con id_contenido "matrix"

  Regla: El identificador de un usuario se llama id_usuario
    @wip
    Escenario: NI18 - Alta de usuario
      Cuando se registra el cliente con mail "juan@gmail.com" y chat_id 123
      Entonces la respuesta informa el usuario con su id_usuario
      Y la respuesta no informa el campo "id"

  Regla: Los nombres viejos ya no se aceptan
    @wip
    Escenario: NI19 - Nombre viejo
      Cuando envío la película "Matrix" con el campo "identificador" en lugar de "id_contenido_visualizable"
      Entonces el alta falla
      Y el error indica que hay campos faltantes
