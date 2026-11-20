# language: es
Característica: US13 - Calificar visualizables
  Como cliente
  Quiero calificar los visualizables que veo
  Para que el servicio sepa si me gustó el contenido

  Antecedentes:
    Dado que el cliente con mail "juan@gmail.com" está registrado
    Y existe la película con identificador "pel-001"

  Regla: Las opciones válidas de calificación son números enteros entre 1 y 5

    Escenario: C1 - Calificación exitosa dentro del rango
      Dado que el cliente finalizó la visualización del contenido "pel-001"
      Y se le solicita calificar el contenido del 1 al 5
      Cuando el cliente elige la opción "4"
      Entonces la calificación se registra de forma exitosa

  Regla: Rechazo ante respuestas inválidas y reintento de solicitud

    Esquema del escenario: C3 - El cliente responde con una opción inválida
      Dado que el cliente finalizó la visualización del contenido "pel-001"
      Cuando el cliente responde con la opción inválida "<respuesta>"
      Entonces la respuesta es rechazada por opción inválida
      Y se le vuelve a solicitar calificar el contenido del 1 al 5
      Y el contenido sigue pendiente de calificación

      Ejemplos:
        | respuesta  |
        | le pongo 5 |
        | 0          |
        | 6          |
        | excelente  |

  Regla: El cliente puede cambiar su calificación y se conserva la última

    Escenario: C4 - El cliente cambia su calificación
      Dado que el cliente finalizó la visualización del contenido "pel-001"
      Y el cliente elige la opción "4"
      Cuando el cliente elige la opción "2"
      Entonces la calificación se registra de forma exitosa
