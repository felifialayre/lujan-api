# language: es
Característica: US18 - Sugerencia básica
  Como cliente
  Quiero pedir sugerencias
  Para descubrir qué ver

  Antecedentes:
    Dado que soy un cliente registrado

  Regla: Se sugiere una novedad, el contenido con más likes de la semana y el más likeado a nivel histórico

    @wip
    Escenario: SB1 - Sugerencia con novedad, más likeado de la semana y más likeado histórico
      Dado que "Stranger" es una novedad
      Y que "Dark" es el contenido con más likes de la semana
      Y que "Matrix" es el contenido con más likes histórico
      Cuando pido una sugerencia
      Entonces recibo las sugerencias "Stranger", "Dark" y "Matrix"

  Regla: Solo se sugieren contenidos que no vi

    @wip
    Escenario: SB2 - No se sugieren contenidos que ya vi
      Dado que "Dark" es el contenido con más likes de la semana
      Y que "Alien" es el segundo contenido con más likes de la semana
      Y que ya vi "Dark"
      Cuando pido una sugerencia
      Entonces entre las sugerencias está "Alien"
      Y entre las sugerencias no está "Dark"

  Regla: Las sugerencias son todas distintas entre sí

    @wip
    Escenario: SB3 - Las sugerencias son todas distintas
      Dado que "Dark" es una novedad
      Y que "Dark" es el contenido con más likes de la semana
      Y que "Alien" es el segundo contenido con más likes de la semana
      Y que "Matrix" es el contenido con más likes histórico
      Cuando pido una sugerencia
      Entonces recibo 3 sugerencias distintas
      Y entre las sugerencias están "Dark", "Alien" y "Matrix"

  Regla: Si todavía no hay calificaciones, se sugieren novedades

    @wip
    Escenario: SB4 - Sin calificaciones se sugieren novedades
      Dado que no hay calificaciones
      Y que "Stranger", "Gambito" y "Up" son novedades
      Cuando pido una sugerencia
      Entonces recibo las sugerencias "Stranger", "Gambito" y "Up"

  Regla: Si no hay contenido para algún criterio, se completa con novedades

    @wip
    Escenario: SB5 - Sin calificaciones en la semana se completa con novedades
      Dado que no hay calificaciones en la semana
      Y que "Matrix" es el contenido con más likes histórico
      Y que "Stranger" y "Gambito" son novedades
      Cuando pido una sugerencia
      Entonces recibo las sugerencias "Stranger", "Gambito" y "Matrix"

    @wip
    Escenario: SB6 - Vi todo lo que se podría sugerir, se sugieren novedades
      Dado que "Dark" y "Matrix" son los únicos contenidos con likes
      Y que ya vi "Dark" y "Matrix"
      Y que "Stranger", "Gambito" y "Up" son novedades
      Cuando pido una sugerencia
      Entonces recibo las sugerencias "Stranger", "Gambito" y "Up"

  Regla: Si vi todo lo que se podría sugerir, incluidas las novedades, se avisa que no hay nada más por ver

    @wip
    Escenario: SB7 - Vi todo lo que se podría sugerir, incluidas las novedades
      Dado que ya vi todos los contenidos con likes
      Y que ya vi todas las novedades
      Cuando pido una sugerencia
      Entonces recibo el aviso "No hay nada más por ver en este momento"
