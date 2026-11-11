# language: es
Característica: US13 - Calificar visualizables
  Como cliente
  Quiero calificar los visualizables que veo o decidir no hacerlo
  Para que el servicio sepa si me gustó el contenido

  Regla: Las opciones válidas de calificación son números enteros entre 1 y 5, o la opción de no calificar
    @wip
    Escenario: C1 - Calificación exitosa dentro del rango
      Dado que Telegram es avisado que el usuario finalizó la visualización de un contenido
      Cuando el bot envía el menú con los botones del 1 al 5 y la opción de no calificar
      Y el usuario presiona el botón correspondiente a la opción "4"
      Entonces el bot responde con el mensaje "¡Calificación guardada! 🌟"
      Y la calificación se registra de forma exitosa

    @wip
    Escenario: C2 - Usuario decide no calificar
      Dado que Telegram es avisado que el usuario finalizó la visualización de un contenido
      Cuando el bot envía el menú con los botones del 1 al 5 y la opción de no calificar
      Y el usuario presiona el botón correspondiente a la opción "No calificar"
      Entonces el bot responde con el mensaje "¡Ok, sin problemas! 👍"
      Y la calificación se descarta

  Regla: Rechazo ante respuestas inválidas y reintento de solicitud
    @wip
    Escenario: C3 - Intento de calificación con mensaje de texto inválido
      Dado que el bot le solicitó una calificación del 1 al 5 o no calificar al usuario
      Cuando el usuario responde enviando un mensaje de texto
      Entonces el bot vuelve a preguntar
