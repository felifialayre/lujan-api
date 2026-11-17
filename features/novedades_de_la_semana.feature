# language: es
Característica: US07 - Novedades de la semana
  Como cliente
  Quiero preguntar qué hay de nuevo
  Para enterarme de lo último que hay para ver

  Antecedentes:
    Dado que hoy es "2026-11-15"

  Regla: Si hay contenidos cargados en los últimos 7 días, se le muestran al cliente con su título, tipo y género
    @wip
    Escenario: NS1 - Se muestra una película cargada en los últimos 7 días
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película "Matrix" de género "Ciencia ficción" cargada el "2026-11-12"
      Cuando el cliente consulta las novedades
      Entonces se le muestra la novedad "Matrix" de tipo "Película" y género "Ciencia ficción"
    @wip
    Escenario: NS2 - No se muestra una película cargada hace más de 7 días
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película "Matrix" de género "Ciencia ficción" cargada el "2026-11-12"
      Y existe la película "Alien" de género "Terror" cargada el "2026-11-01"
      Cuando el cliente consulta las novedades
      Entonces se le muestra la novedad "Matrix" de tipo "Película" y género "Ciencia ficción"
      Y no se le muestra la novedad "Alien"
    @wip
    Escenario: NS3 - Se muestra una película cargada hace exactamente 7 días
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película "Up" de género "Animación" cargada el "2026-11-08"
      Cuando el cliente consulta las novedades
      Entonces se le muestra la novedad "Up" de tipo "Película" y género "Animación"
    @wip
    Escenario: NS4 - Se muestran todas las novedades de los últimos 7 días
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película "Matrix" de género "Ciencia ficción" cargada el "2026-11-12"
      Y existe la serie "Dark" de género "Misterio" cargada el "2026-11-14" con 2 temporadas de 5 capítulos
      Y existe la película "Up" de género "Animación" cargada el "2026-11-15"
      Cuando el cliente consulta las novedades
      Entonces se le muestran 3 novedades
      Y se le muestra la novedad "Matrix" de tipo "Película" y género "Ciencia ficción"
      Y se le muestra la novedad "Dark" de tipo "Serie" y género "Misterio"
      Y se le muestra la novedad "Up" de tipo "Película" y género "Animación"
    @wip
    Escenario: NS5 - Se muestra una serie cargada en los últimos 7 días
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la serie "Dark" de género "Misterio" cargada el "2026-11-12" con 2 temporadas de 5 capítulos
      Cuando el cliente consulta las novedades
      Entonces se le muestra 1 novedad
      Y se le muestra la novedad "Dark" de tipo "Serie" y género "Misterio"
    @wip
    Escenario: NS6 - Se muestra una miniserie cargada en los últimos 7 días
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la serie "Gambito de dama" de género "Drama" cargada el "2026-11-12" con 1 temporada de 7 capítulos
      Cuando el cliente consulta las novedades
      Entonces se le muestra 1 novedad
      Y se le muestra la novedad "Gambito de dama" de tipo "Miniserie" y género "Drama"

  Regla: Un capítulo agregado en los últimos 7 días a una serie o miniserie cuenta como novedad de la (mini)serie
    @wip
    Escenario: NS7 - Se muestra como novedad una serie a la que se le agregó un capítulo en los últimos 7 días
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la serie "Dark" de género "Misterio" cargada el "2026-10-20" con 2 temporadas de 5 capítulos
      Y se le agregó a la serie "Dark" el capítulo "cap-nuevo" en la temporada 2 el "2026-11-13"
      Cuando el cliente consulta las novedades
      Entonces se le muestra 1 novedad
      Y se le muestra la novedad "Dark" de tipo "Serie" y género "Misterio"
      Y no se le muestra la novedad "cap-nuevo"
    @wip
    Escenario: NS8 - No se muestra una serie sin capítulos nuevos en los últimos 7 días
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la serie "Dark" de género "Misterio" cargada el "2026-10-20" con 2 temporadas de 5 capítulos
      Y existe la película "Matrix" de género "Ciencia ficción" cargada el "2026-11-12"
      Cuando el cliente consulta las novedades
      Entonces se le muestra 1 novedad
      Y se le muestra la novedad "Matrix" de tipo "Película" y género "Ciencia ficción"
      Y no se le muestra la novedad "Dark"

  Regla: Si no hay contenidos cargados en los últimos 7 días, se le muestra el contenido más reciente del catálogo
    @wip
    Escenario: NS9 - Solo hay contenidos cargados hace más de 7 días y se muestra el más reciente
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película "Alien" de género "Terror" cargada el "2026-11-01"
      Y existe la serie "Dark" de género "Misterio" cargada el "2026-10-20" con 2 temporadas de 5 capítulos
      Cuando el cliente consulta las novedades
      Entonces se le muestra 1 novedad
      Y se le muestra la novedad "Alien" de tipo "Película" y género "Terror"
      Y no se le muestra la novedad "Dark"

  Regla: Si el catálogo está vacío no hay nada para mostrar y se le informa al cliente
    @wip
    Escenario: NS10 - No hay ningún contenido cargado y se informa que no hay novedades
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y no hay contenidos cargados
      Cuando el cliente consulta las novedades
      Entonces se le informa "No hay nada cargado"
      Y no se le muestran novedades

  Regla: Un cliente no registrado no puede consultar novedades: se le pide que se registre primero
    @wip
    Escenario: NS11 - Un cliente no registrado consulta las novedades y se le pide que se registre
      Dado que el usuario no está registrado en el sistema
      Y existe la película "Matrix" de género "Ciencia ficción" cargada el "2026-11-12"
      Cuando el cliente consulta las novedades
      Entonces se le pide que se registre
      Y no se le muestran novedades

  Regla: Cada novedad se le ofrece al cliente como una opción que puede elegir para ver más detalles
    @wip
    Escenario: NS12 - Cada novedad se puede elegir para ver sus detalles
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y existe la película "Matrix" de género "Ciencia ficción" cargada el "2026-11-12"
      Y existe la serie "Dark" de género "Misterio" cargada el "2026-11-14" con 2 temporadas de 5 capítulos
      Cuando el cliente consulta las novedades
      Entonces puede elegir la novedad "Matrix" para ver sus detalles
      Y puede elegir la novedad "Dark" para ver sus detalles
