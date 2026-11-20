# language: es
Característica: US30 - Eliminar botón de no calificar
  Como cliente que está por calificar
  Quiero que se me dé la opción de calificarlo del 1 al 5
  Para calificar cuando quiera, sin tener que descartar la calificación de forma explícita

  Antecedentes:
    Dado que el cliente con mail "juan@gmail.com" está registrado
    Y existe la película con identificador "pel-001"

  Regla: Las únicas opciones válidas son los números enteros del 1 al 5

    @wip
    Escenario: E1 - Se solicita calificar y solo aparecen las opciones del 1 al 5
      Cuando el cliente finaliza la visualización del contenido "pel-001"
      Entonces se le solicita calificar el contenido del 1 al 5

  Regla: Un contenido pendiente se puede calificar en cualquier momento posterior

    @wip
    Escenario: E2 - El cliente no responde y califica más tarde exitosamente
      Dado que el cliente finalizó la visualización del contenido "pel-001"
      Y el cliente no responde el pedido de calificación
      Cuando el cliente elige la opción "4"
      Entonces la calificación se registra de forma exitosa

  Regla: Si el cliente no responde, el contenido queda pendiente de calificación sin límite de tiempo

    @wip
    Escenario: E3 - Si se pide calificar y el cliente no responde, se asume que no quiso calificar
      Dado que el cliente finalizó la visualización del contenido "pel-001"
      Cuando el cliente no responde el pedido de calificación
      Entonces el contenido sigue pendiente de calificación
      Y no se le vuelve a solicitar calificar el contenido

  Regla: Una vez calificado, no se le vuelve a pedir calificación aunque vuelva a ver el contenido

    @wip
    Escenario: E4 - No se vuelve a pedir calificación de un contenido ya calificado
      Dado que el cliente finalizó la visualización del contenido "pel-001"
      Y el cliente elige la opción "4"
      Cuando el cliente finaliza nuevamente la visualización del contenido "pel-001"
      Entonces no se le vuelve a solicitar calificar el contenido
