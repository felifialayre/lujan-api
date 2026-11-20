# language: es
Característica: US32 - La base de datos se mantiene activa
  Como equipo de operaciones
  Quiero un endpoint de health que consulte la base de datos
  Para que evitar que se suspenda por inactividad

  Regla: Si la base responde, devuelve 200; si falla, devuelve 503 con un error genérico

    @wip
    Escenario: BA1 - Si la base de datos está disponible, se informa
      Dado que la base de datos está disponible
      Cuando pido el estado
      Entonces devuelve ok

    @wip
    Escenario: BA2 - Si la base de datos no está disponible, se informa
      Dado que la base de datos no está disponible
      Cuando pido el estado
      Entonces devuelve error
