# language: es
Característica: US16 - Ver mi lista
  Como cliente
  Quiero ver mi lista
  Para saber qué ver

  Antecedentes:
    Dado que soy un cliente registrado

  Regla: Se muestran todos los elementos de la lista del usuario
    @wip
    Escenario: VL1 - Pido ver mi lista y están todos los ítems que agregué
      Dado que existe la película con identificador "pel-001"
      Y que existe la película con identificador "pel-002"
      Y que "pel-001" ya está en mi lista
      Y que "pel-002" ya está en mi lista
      Cuando pido ver mi lista
      Entonces veo "pel-001" y "pel-002" en mi lista

    @wip
    Escenario: VL2 - En mi lista veo películas, series y miniseries
      Dado que existe la película con identificador "pel-001"
      Y que existe la serie con identificador "ser-001" que tiene 9 capítulos en la temporada 1
      Y que existe la miniserie con identificador "min-001" que tiene 8 capítulos en la temporada 1
      Y que "pel-001" ya está en mi lista
      Y que "ser-001" ya está en mi lista
      Y que "min-001" ya está en mi lista
      Cuando pido ver mi lista
      Entonces veo "pel-001", "ser-001" y "min-001" en mi lista

  Regla: En mi lista solo veo lo que yo agregué
    @wip
    Escenario: VL3 - Lo que otro cliente agregó a su lista no está en la mía
      Dado que existe la película con identificador "pel-001"
      Y que existe la película con identificador "pel-002"
      Y que "pel-001" ya está en mi lista
      Y que otro cliente agregó "pel-002" a su lista
      Cuando pido ver mi lista
      Entonces veo "pel-001" en mi lista
      Y no veo "pel-002" en mi lista

  Regla: Si la lista está vacía, se le avisa al usuario
    @wip
    Escenario: VL4 - Pido ver mi lista y está vacía
      Dado que no hay nada en mi lista
      Cuando pido ver mi lista
      Entonces se me avisa que no hay nada en mi lista
