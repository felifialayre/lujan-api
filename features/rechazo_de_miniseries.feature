# language: es
Característica: US31 - Rechazar miniseries que superen su límite
  Como Netflix
  Quiero que se rechace el alta de una miniserie que tenga más de 8 capítulos
  Para que el catálogo no muestre como miniserie algo que en realidad es una serie

  Regla: Una miniserie tiene una sola temporada y 8 capítulos como máximo

    @wip
    Escenario: RM1 - Una miniserie con 1 capítulo se da de alta
      Dado una miniserie con identificador "min-001", título "Gambito de dama", año "2020" y género "Drama"
      Y con 1 capítulo
      Cuando envío la miniserie
      Entonces el alta de la miniserie se da exitosamente
      Y se identifica como "miniserie"

    @wip
    Escenario: RM2 - Una miniserie con 8 capítulos se da de alta
      Dado una miniserie con identificador "min-002", título "Chernobyl", año "2019" y género "Drama"
      Y con 8 capítulos
      Cuando envío la miniserie
      Entonces el alta de la miniserie se da exitosamente
      Y se identifica como "miniserie"

    @wip
    Escenario: RM3 - Una miniserie con 9 capítulos se rechaza
      Dado una miniserie con identificador "min-003", título "Contenido", año "2020" y género "Drama"
      Y con 9 capítulos
      Cuando envío la miniserie
      Entonces el alta de la miniserie falla por límite de miniserie superado
      Y la cantidad de miniseries dadas de alta es 0

  Regla: No se le puede agregar a una miniserie un capítulo que la haga superar el límite

    @wip
    Escenario: RM4 - Se agrega un capítulo a una miniserie que no llegó al límite
      Dado que existe la miniserie con identificador "min-004" que tiene 7 capítulos
      Cuando agrego a la miniserie "min-004" un capítulo nuevo
      Entonces el capítulo se da de alta exitosamente
      Y la miniserie "min-004" tiene 8 capítulos

    @wip
    Escenario: RM5 - No se puede agregar un capítulo a una miniserie que ya tiene 8
      Dado que existe la miniserie con identificador "min-005" que tiene 8 capítulos
      Cuando agrego a la miniserie "min-005" un capítulo nuevo
      Entonces el agregado del capítulo falla por límite de miniserie superado
      Y la miniserie "min-005" tiene 8 capítulos

  Regla: Lo que se da de alta como serie es siempre una serie

    @wip
    Escenario: RM6 - Una serie de una temporada y un capítulo sigue siendo serie
      Dado una serie con identificador "ser-006", título "Dark", año "2017" y género "Misterio"
      Y con la temporada 1, que tiene 1 capítulo
      Cuando envío la serie
      Entonces el alta de la serie se da exitosamente
      Y se identifica como "serie"

    @wip
    Escenario: RM7 - A una serie de una temporada con 8 capítulos se le agrega uno y sigue siendo serie
      Dado que existe la serie con identificador "ser-007" que tiene 8 capítulos en la temporada 1
      Cuando agrego a la serie "ser-007" un capítulo nuevo en la temporada 1
      Entonces el capítulo se da de alta exitosamente
      Y la serie "ser-007" se identifica como "serie"
