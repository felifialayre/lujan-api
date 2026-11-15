# language: es
Característica: US24 - Normalización de mails

  Regla: El mail de un cliente se registra normalizado
    @wip
    Escenario: N1 - Registro con un mail con mayúsculas
      Dado que el usuario no está registrado en el sistema
      Cuando ingreso el mail "Juan@Gmail.com"
      Y realizo la consulta de usuarios
      Entonces el usuario con email "juan@gmail.com" está en la lista
    @wip
    Escenario: N2 - Registro con un mail con espacios al inicio y al final
      Dado que el usuario no está registrado en el sistema
      Cuando ingreso el mail "  juan@gmail.com  "
      Y realizo la consulta de usuarios
      Entonces el usuario con email "juan@gmail.com" está en la lista
  Regla: El cliente se identifica por su mail sin importar mayúsculas ni espacios
    @wip
    Escenario: N3 - Visualización informada con el mail con mayúsculas
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película con identificador "pel-001"
      Cuando la plataforma informa que el usuario con mail "Juan@Gmail.com" visualizó el contenido "pel-001"
      Entonces la operación es exitosa
    @wip
    Escenario: N4 - Visualización informada con el mail con espacios al inicio y al final
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película con identificador "pel-001"
      Cuando la plataforma informa que el usuario con mail "  juan@gmail.com  " visualizó el contenido "pel-001"
      Entonces la operación es exitosa
