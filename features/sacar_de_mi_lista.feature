# language: es
Característica: US25 - Sacar de mi lista
  Como cliente
  Quiero poder sacar un ítem de mi lista
  Para que mi lista tenga solo lo que todavía me interesa

  Antecedentes:
    Dado que soy un cliente registrado
    Y que existe la película con identificador "pel-001"
    Y que existe la serie con identificador "ser-001" que tiene 9 capítulos en la temporada 1

  Regla: Al sacar un ítem, deja de aparecer en la lista y el resto queda igual

    @wip
    Escenario: SL1 - Saco un ítem y el resto de mi lista queda igual
      Dado que "pel-001" ya está en mi lista
      Y que "ser-001" ya está en mi lista
      Cuando saco "pel-001" de mi lista
      Entonces mi lista tiene solo "ser-001"

    @wip
    Escenario: SL2 - Saco el único ítem de mi lista y queda vacía
      Dado que "pel-001" ya está en mi lista
      Cuando saco "pel-001" de mi lista
      Entonces mi lista queda vacía

    @wip
    Escenario: SL3 - Saco un contenido que no estaba en mi lista y la operación es exitosa
      Dado que "ser-001" ya está en mi lista
      Cuando saco "pel-001" de mi lista
      Entonces la operación de sacar es exitosa
      Y mi lista tiene solo "ser-001"

  Regla: Solo un cliente registrado puede sacar ítems de su lista

    @wip
    Escenario: SL4 - Un cliente no registrado intenta sacar un ítem y se rechaza
      Cuando un cliente no registrado saca "pel-001" de su lista
      Entonces la operación falla por usuario no registrado

  Regla: Un contenido que se sacó se puede volver a agregar

    @wip
    Escenario: SL5 - Vuelvo a agregar un contenido que saqué
      Dado que "pel-001" ya está en mi lista
      Y que saqué "pel-001" de mi lista
      Cuando agrego "pel-001" a mi lista
      Entonces "pel-001" se agrega a mi lista
