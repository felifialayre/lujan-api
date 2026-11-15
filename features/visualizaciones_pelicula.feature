# language: es
Característica: Registro de visualizaciones
  Como Netflix
  Quiero informar que un usuario del bot visualizó un contenido visualizable
  Para que el servicio pueda pedirle su opinión

  Regla: Se registra la visualización de una película existente de un usuario registrado en el bot
    Escenario: RV1 - Se informa que un usuario registrado visualizó una película existente
      Dado que el usuario con mail "juan@gmail.com" está registrado en el bot
      Y existe la película con identificador "pel-001"
      Cuando la plataforma informa que el usuario con mail "juan@gmail.com" visualizó el contenido "pel-001"
      Entonces la operación es exitosa

  Regla: No se registra la visualización de una película inexistente
    Escenario: RV2 - Se informa que un usuario registrado visualizó una película inexistente
      Dado que el usuario con mail "juan@gmail.com" está registrado en el bot
      Y no existe un visualizable con identificador "pel-999"
      Cuando la plataforma informa que el usuario con mail "juan@gmail.com" visualizó el contenido "pel-999"
      Entonces la operación falla por visualizable inexistente

  Regla: No se registra la visualización de un usuario no registrado en el bot
    Escenario: RV3 - Se informa que un usuario no registrado visualizó una película existente
      Dado que no existe un usuario registrado con el mail "desconocido@hotmail.com"
      Y existe la película con identificador "pel-001"
      Cuando la plataforma informa que el usuario con mail "desconocido@hotmail.com" visualizó el contenido "pel-001"
      Entonces la operación falla por usuario no registrado

    Escenario: RV4 - Se informa una película inexistente de un usuario no registrado
      Dado que no existe un usuario registrado con el mail "desconocido@hotmail.com"
      Y no existe un visualizable con identificador "pel-999"
      Cuando la plataforma informa que el usuario con mail "desconocido@hotmail.com" visualizó el contenido "pel-999"
      Entonces la operación falla por usuario no registrado

  @wip
  Regla: Se registra la visualización de un capítulo existente de un usuario registrado en el bot
    Escenario: RV5 - Se informa que un usuario registrado visualizó un capítulo existente
      Dado que el usuario con mail "juan@gmail.com" está registrado en el bot
      Y que existe la serie con identificador "ser-001" que tiene 1 capítulos con identificador "cap-001-01" en la temporada 1
      Cuando la plataforma informa que el usuario con mail "juan@gmail.com" visualizó el contenido "cap-001-01"
      Entonces la operación es exitosa

  @wip
  Regla: No se registra la visualización de un usuario no registrado en el bot
    Escenario: RV6 - Se informa que un usuario no registrado visualizó un capítulo existente
      Dado que no existe un usuario registrado con el mail "desconocido@hotmail.com"
      Y que existe la serie con identificador "ser-001" que tiene 1 capítulos con identificador "cap-001-01" en la temporada 1
      Cuando la plataforma informa que el usuario con mail "desconocido@hotmail.com" visualizó el contenido "cap-001-01"
      Entonces la operación falla por usuario no registrado
