# language: es
Característica: US15 - Agregar a mi lista
  Como cliente
  Quiero agregar contenido a "mi lista"
  Para acordarme de verlo después

  Antecedentes:
    Dado que soy un cliente registrado

  Regla: El contenido agregable son películas, series y miniseries, no capítulos
    @wip
    Escenario: ML1 - Agrego una película a mi lista
      Dado que existe la película con identificador "pel-001"
      Cuando agrego "pel-001" a mi lista
      Entonces "pel-001" se agrega a mi lista
    @wip
    Escenario: ML2 - Agrego una serie a mi lista
      Dado que existe la serie con identificador "ser-001" que tiene 9 capítulos en la temporada 1
      Cuando agrego "ser-001" a mi lista
      Entonces "ser-001" se agrega a mi lista
    @wip
    Escenario: ML3 - Agrego una miniserie a mi lista
      Dado que existe la miniserie con identificador "min-001" que tiene 8 capítulos en la temporada 1
      Cuando agrego "min-001" a mi lista
      Entonces "min-001" se agrega a mi lista
    @wip
    Escenario: ML4 - No se puede agregar un capítulo a mi lista
      Dado que existe la serie con identificador "ser-001" que tiene 1 capítulos con identificador "cap-001-01" en la temporada 1
      Cuando agrego "cap-001-01" a mi lista
      Entonces se me avisa que el contenido no existe
      Y "cap-001-01" no se agrega a mi lista

  Regla: No se puede agregar a mi lista más de una vez el mismo ítem
    @wip
    Escenario: ML5 - Agrego un contenido que ya estaba en mi lista
      Dado que existe la película con identificador "pel-001"
      Y que "pel-001" ya está en mi lista
      Cuando agrego "pel-001" a mi lista
      Entonces se me avisa que el contenido ya estaba en mi lista
      Y "pel-001" está una sola vez en mi lista

  Regla: No se puede agregar a mi lista un contenido que no existe
    @wip
    Escenario: ML6 - Agrego un contenido que no existe
      Dado no hay contenidos cargados
      Cuando agrego "pel-999" a mi lista
      Entonces se me avisa que el contenido no existe
      Y "pel-999" no se agrega a mi lista

  Regla: Si ya vi el contenido, no se afecta mi lista
    @wip
    Escenario: ML7 - Agrego un contenido que ya vi
      Dado que existe la película con identificador "pel-001"
      Y que ya vi "pel-001"
      Cuando agrego "pel-001" a mi lista
      Entonces se me avisa que ya vi el contenido
      Y "pel-001" no se agrega a mi lista
