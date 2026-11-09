# language: es
Característica: Alta de películas
  Como Netflix
  quiero informar el alta de películas
  para que estén disponibles para los clientes del bot

  @wip
  Escenario: AP1 - Alta de una película válida
    Cuando envío la película "Matrix" con identificador "e8d97071-ccec-40dc-bfa4-480f1ff751a5", año "1999" y género "Ciencia ficción"
    Entonces el alta se da exitosamente
    Y la película con identificador "e8d97071-ccec-40dc-bfa4-480f1ff751a5" está dada de alta

  @wip
  Escenario: AP2 - Alta de un lote de 3 películas válidas
    Dado un lote de 3 películas válidas
    Cuando envío el lote
    Entonces el alta se da exitosamente
    Y la cantidad de películas dadas de alta es 3

  @wip
  Escenario: AP3 - Alta de un lote de 100 películas válidas
    Dado un lote de 100 películas válidas
    Cuando envío el lote
    Entonces el alta se da exitosamente
    Y la cantidad de películas dadas de alta es 100

  @wip
  Escenario: AP4 - Un lote de más de 100 películas se rechaza completo
    Dado un lote de 101 películas válidas
    Cuando envío el lote
    Entonces el alta falla
    Y el error indica que se superó el máximo de 100 películas
    Y la cantidad de películas dadas de alta es 0

  @wip
  Escenario: AP5 - Un lote vacío se rechaza
    Dado un lote vacío
    Cuando envío el lote
    Entonces el alta falla

  @wip
  Esquema del escenario: AP6 - Una película con un campo obligatorio faltante se rechaza
    Dado un lote con una película "nf-0001" sin el campo "<campo>"
    Cuando envío el lote
    Entonces el alta falla
    Y el error indica que hay campos faltantes
    Y la cantidad de películas dadas de alta es 0

    Ejemplos:
      | campo         |
      | titulo        |
      | identificador |
      | anio          |
      | genero        |

  @wip
  Escenario: AP7 - Una película con un identificador que ya existe se rechaza
    Dado que existe la película "Matrix" con identificador "nf-0001"
    Cuando envío la película "Inception" con identificador "nf-0001", año "2010" y género "Acción"
    Entonces la respuesta tiene código 409
    Y la cantidad de películas dadas de alta es 1

  @wip
  Escenario: AP8 - Las películas con identificador repetido dentro del lote no se procesan
    Dado un lote con películas válidas de identificadores "nf-0001", "nf-0001" y "nf-0002"
    Cuando envío el lote
    Entonces el alta es parcial
    Y la respuesta indica que no se procesó la película "nf-0001" por identificador repetido
    Y la película con identificador "nf-0002" está dada de alta
    Y la cantidad de películas dadas de alta es 1

  @wip
  Escenario: AP9 - En un lote con una película inválida se procesan las válidas
    Dado un lote de 2 películas válidas
    Y el lote incluye la película "nf-0099" sin el campo "titulo"
    Cuando envío el lote
    Entonces el alta es parcial
    Y la respuesta indica que no se procesó la película "nf-0099" por campos faltantes
    Y la cantidad de películas dadas de alta es 2

  @wip
  Esquema del escenario: AP10 - Una película con un año inválido se rechaza
    Cuando envío la película "Matrix" con identificador "nf-0001", año "<anio>" y género "Ciencia ficción"
    Entonces el alta falla
    Y la cantidad de películas dadas de alta es 0

    Ejemplos:
      | anio            |
      | 99              |
      | 19999           |
      | mil novecientos |
