# language: es
Característica: Registro de visualizaciones de películas
  Como Netflix
  Quiero informar que un usuario del bot visualizó una película (visualizable)
  Para que el servicio pueda pedirle su opinión

  Regla: Se registra la visualización de una película existente de un usuario registrado en el bot
    Escenario: RV1 - Se informa que un usuario registrado visualizó una película existente
      Dado que el usuario con mail "juan@gmail.com" está registrado en el bot
      Y existe la película con identificador "pel-001"
      Cuando la plataforma informa que el usuario con mail "juan@gmail.com" visualizó el contenido "pel-001"
      Entonces la operación es exitosa
  @wip
  Regla: No se registra la visualización de una película inexistente
    Escenario: RV2 - Se informa que un usuario registrado visualizó una película inexistente
      Dado que el usuario con mail "juan@gmail.com" está registrado en el bot
      Y no existe una película con identificador "pel-999"
      Cuando la plataforma informa que el usuario con mail "juan@gmail.com" visualizó el contenido "pel-999"
      Entonces la operación falla por pelicula inexistente

  Regla: No se registra la visualización de un usuario no registrado en el bot
    @wip
    Escenario: RV3 - Se informa que un usuario no registrado visualizó una película existente
      Dado que no existe un usuario registrado con el mail "desconocido@hotmail.com"
      Y existe la película con identificador "pel-001"
      Cuando la plataforma informa que el usuario con mail "desconocido@hotmail.com" visualizó el contenido "pel-001"
      Entonces la operación falla por usuario no registrado

    @wip
    Escenario: RV4 - Se informa una película inexistente de un usuario no registrado
      Dado que no existe un usuario registrado con el mail "desconocido@hotmail.com"
      Y no existe una película con identificador "pel-999"
      Cuando la plataforma informa que el usuario con mail "desconocido@hotmail.com" visualizó el contenido "pel-999"
      Entonces la operación falla por usuario no registrado
