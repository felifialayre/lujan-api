# language: es
Característica: US05 - Alta de series y miniseries
  Como Netflix
  Quiero informar series con sus temporadas y capítulos
  Para que también estén disponibles en el bot

  Regla: Una serie se da de alta con su identificador, título, año, género, temporadas y capítulos

    Escenario: AS1 - Alta de una serie con dos temporadas de un capítulo cada una
      Dado una serie con identificador "ser-001", título "Dark", año "2017" y género "Misterio"
      Y con la temporada 1, que tiene 1 capítulos
      Y con la temporada 2, que tiene 1 capítulos
      Cuando envío la serie
      Entonces el alta de la serie se da exitosamente
      Y se identifica como "serie"

    Escenario: AS2 - Alta de una miniserie con una sola temporada de un capítulo
      Dado una serie con identificador "ser-002", título "Gambito de dama", año "2020" y género "Drama"
      Y con la temporada 1, que tiene 1 capítulos
      Cuando envío la serie
      Entonces el alta de la serie se da exitosamente
      Y se identifica como "miniserie"

  Regla: Una serie de una sola temporada y ocho capítulos o menos se identifica como miniserie

    Esquema del escenario: AS3 - Clasificación según cantidad de temporadas y capítulos
      Dado una serie con identificador "ser-003", título "Contenido", año "2020" y género "Drama"
      Y con <temporadas> temporadas y <capítulos> capítulos
      Cuando envío la serie
      Entonces el alta de la serie se da exitosamente
      Y se identifica como "<tipo>"

      Ejemplos:
        | temporadas | capítulos | tipo     |
        | 1          | 1         | miniserie |
        | 1          | 8         | miniserie |
        | 1          | 9         | serie     |
        | 2          | 8         | serie     |
        | 2          | 16        | serie     |

  Regla: Los capítulos se cargan junto con la serie o después de su alta

    Escenario: AS4 - Se agrega un capítulo a una serie ya dada de alta
      Dado que existe la serie con identificador "ser-012" que tiene 1 capítulos con identificador "cap-012-01" en la temporada 1
      Cuando agrego a la serie "ser-012" el capítulo "cap-012-02" en la temporada 1
      Entonces el capítulo se da de alta exitosamente

    Escenario: AS5 - Se agrega un capítulo a una miniserie ya dada de alta y pasa a ser serie
      Dado que existe la serie con identificador "ser-012" que tiene 8 capítulos en la temporada 1
      Cuando agrego a la serie "ser-012" un capitulo nuevo en la temporada 1
      Entonces el capítulo se da de alta exitosamente
      Y se identifica como "serie"

  Regla: Todos los campos de la serie son obligatorios
    Esquema del escenario: AS6 - Una serie con un campo faltante se rechaza
      Dado una serie con identificador "ser-006", título "Dark", año "2017" y género "Misterio"
      Y sin el campo "<campo>"
      Y con la temporada 1, que tiene 1 capítulos
      Cuando envío la serie
      Entonces el alta de la serie falla
      Y el error indica que hay campos faltantes en la serie
      Y la cantidad de series dadas de alta es 0

      Ejemplos:
        | campo         |
        | titulo        |
        | identificador |
        | anio          |
        | genero        |

  Regla: Los identificadores son únicos por contenido y por capítulo

    Escenario: AS7 - Una serie con un identificador de contenido ya existente se rechaza
      Dado que existe la serie con identificador "ser-007", título "Dark", año "2017" y género "Misterio"
      Y una serie con identificador "ser-007", título "1899", año "2022" y género "Misterio"
      Y con la temporada 1, que tiene 1 capítulos
      Cuando envío la serie
      Entonces el alta de la serie falla por identificador repetido
      Y la cantidad de series dadas de alta es 1

    Escenario: AS8 - Una serie con identificadores de capítulos repetidos se rechaza
      Dado una serie con identificador "ser-008", título "Dark", año "2017" y género "Misterio"
      Y con la temporada 1, que tiene 2 capítulos con identificador "cap-008-01"
      Cuando envío la serie
      Entonces el alta de la serie falla por identificador de capítulo repetido
      Y la cantidad de series dadas de alta es 0

    Escenario: AS9 - Una serie con números de temporada repetidos se rechaza
      Dado una serie con identificador "ser-009", título "Dark", año "2017" y género "Misterio"
      Y con la temporada 1, que tiene 1 capítulos con identificador "cap-012-01"
      Y con la temporada 1, que tiene 1 capítulos con identificador "cap-012-02"
      Cuando envío la serie
      Entonces el alta de la serie falla por temporada repetida
      Y la cantidad de series dadas de alta es 0

    Escenario: AS10 - Un capítulo con un identificador ya usado por otro contenido se rechaza
      Dado que existe la serie con identificador "ser-010" que tiene 1 capítulos con identificador "cap-compartido" en la temporada 1
      Y una serie con identificador "ser-011", título "Dark", año "2017" y género "Misterio"
      Y con la temporada 1, que tiene el capitulo con identificador "cap-compartido"
      Cuando envío la serie
      Entonces el alta de la serie falla por identificador de capítulo repetido
      Y la cantidad de series dadas de alta es 1

    Escenario: AS11 - No se puede agregar a una serie un capítulo con un identificador ya existente
      Dado que existe la serie con identificador "ser-012" que tiene 1 capítulos con identificador "cap-012-01" en la temporada 1
      Cuando agrego a la serie "ser-012" el capítulo "cap-012-01" en la temporada 1
      Entonces la operación falla por identificador de capítulo repetido

    @wip
    Escenario: AS12 - Una serie con un capítulo cuyo identificador ya usa una película se rechaza
      Dado que existe la película "Matrix" con identificador "id-compartido"
      Y una serie con identificador "ser-013", título "Dark", año "2017" y género "Misterio"
      Y con la temporada 1, que tiene el capitulo con identificador "id-compartido"
      Cuando envío la serie
      Entonces el alta de la serie falla por identificador de capítulo repetido
      Y la cantidad de series dadas de alta es 0

    @wip
    Escenario: AS13 - No se puede agregar a una serie un capítulo con el identificador de una película
      Dado que existe la película "Matrix" con identificador "id-compartido"
      Y que existe la serie con identificador "ser-014" que tiene 1 capítulos en la temporada 1
      Cuando agrego a la serie "ser-014" el capítulo "id-compartido" en la temporada 1
      Entonces la operación falla por identificador de capítulo repetido

    @wip
    Escenario: AS14 - No se puede agregar un capítulo a una serie que no existe
      Cuando agrego a la serie "ser-inexistente" el capítulo "cap-999-01" en la temporada 1
      Entonces la operación falla porque la serie no existe

    @wip
    Escenario: AS15 - Agregar un capítulo en una temporada inexistente crea la temporada
      Dado que existe la serie con identificador "ser-015" que tiene 1 capítulos en la temporada 1
      Cuando agrego a la serie "ser-015" el capítulo "cap-015-nuevo" en la temporada 2
      Entonces el capítulo se da de alta exitosamente
      Y la serie "ser-015" tiene 2 temporadas
