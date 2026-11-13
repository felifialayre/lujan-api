# language: es
Característica: US13 - Calificar visualizables
  Como cliente
  Quiero calificar los visualizables que veo o decidir no hacerlo
  Para que el servicio sepa si me gustó el contenido

  Antecedentes:
    Dado que el cliente con mail "juan@gmail.com" está registrado
    Y existe la película con identificador "pel-001"

  Regla: Las opciones válidas de calificación son números enteros entre 1 y 5, o la opción de no calificar
    @wip
    Escenario: C1 - Calificación exitosa dentro del rango
      Dado que el cliente finalizó la visualización del contenido "pel-001"
      Y se le solicita calificar el contenido del 1 al 5 o no calificar
      Cuando el cliente elige la opción "4"
      Entonces la calificación se registra de forma exitosa
    @wip
    Escenario: C2 - El cliente decide no calificar
      Dado que el cliente finalizó la visualización del contenido "pel-001"
      Y se le solicita calificar el contenido del 1 al 5 o no calificar
      Cuando el cliente elige la opción "No calificar"
      Entonces la calificación se descarta

    @wip
    Regla: Rechazo ante respuestas inválidas y reintento de solicitud

    Esquema del escenario: C3 - El cliente responde con una opción inválida
      Dado que el cliente finalizó la visualización del contenido "pel-001"
      Cuando el cliente responde con la opción inválida "<respuesta>"
      Entonces la respuesta es rechazada por opción inválida
      Y se le vuelve a solicitar calificar el contenido del 1 al 5 o no calificar
      Y el contenido sigue pendiente de calificación

      Ejemplos:
        | respuesta  |
        | le pongo 5 |
        | 0          |
        | 6          |
        | excelente  |

  Regla: El cliente puede cambiar su respuesta y se conserva la última
    @wip
    Esquema del escenario: C4 - El cliente cambia su respuesta
      Dado que el cliente finalizó la visualización del contenido "pel-001"
      Y el cliente elige la opción "<primera>"
      Cuando el cliente elige la opción "<segunda>"
      Entonces la respuesta se registra de forma exitosa
      Y queda registrada la opción "<segunda>"

      Ejemplos:
        | primera      | segunda      |
        | 4            | 2            |
        | 4            | No calificar |
        | No calificar | 5            |

    @wip
    Regla: Una vez que el cliente eligió una opción no se le vuelve a pedir calificar el contenido

    Esquema del escenario: C5 - No se vuelve a pedir calificación al volver a ver el contenido
      Dado que el cliente finalizó la visualización del contenido "pel-001"
      Y el cliente elige la opción "<primera>"
      Cuando el cliente finaliza nuevamente la visualización del contenido "pel-001"
      Entonces no se le vuelve a solicitar calificar el contenido

      Ejemplos:
        | primera      |
        | 4            |
        | No calificar |
