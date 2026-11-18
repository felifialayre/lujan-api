# language: es
Característica: US17 - Likes y dislikes semanales
  Como Netflix
  Quiero pedir los likes y dislikes de la semana
  Para conocer la opinión de los usuarios

  Antecedentes:
    Dado que el cliente con mail "juan@gmail.com" está registrado

  Regla: Una película calificada con nota >= 4 cuenta como like, con nota = 3 como neutral y con nota < 3 como dislike

    Antecedentes:
      Dado que existe la película con identificador "pel-001"

    @wip
    Escenario: LD1 - Una película calificada con 4 cuenta como like
      Dado que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 4 el contenido "pel-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe considera el rango desde "2026-11-10" hasta "2026-11-17"
      Y el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "pel-001" con 1 like, 0 dislikes y 0 neutrales

    @wip
    Escenario: LD2 - Una película calificada con 3 cuenta como neutral
      Dado que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 3 el contenido "pel-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "pel-001" con 0 likes, 0 dislikes y 1 neutral

    @wip
    Escenario: LD3 - Una película calificada con 2 cuenta como dislike
      Dado que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 2 el contenido "pel-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "pel-001" con 0 likes, 1 dislike y 0 neutrales

    @wip
    Escenario: LD4 - Una película sin calificar no se informa
      Dado que el cliente "juan@gmail.com" no calificó el contenido "pel-001"
      Y que hoy es "2026-11-17"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe está vacío

  Regla: Una serie cuenta como like, neutral o dislike según el promedio de las notas de los últimos 7 días, si el cliente calificó al menos el 30% de sus capítulos (histórico)

    Antecedentes:
      Dado que existe la serie con identificador "ser-001" que tiene 10 capítulos en la temporada 1

    @wip
    Escenario: LD5 - Una serie con el 30% de los capítulos calificados (histórico) y promedio 4 cuenta como like
      Dado que hoy es "2026-10-18"
      Y que el cliente "juan@gmail.com" calificó con 1 el capítulo 1 de "ser-001"
      Y que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 4 el capítulo 2 de "ser-001"
      Y que el cliente "juan@gmail.com" calificó con 4 el capítulo 3 de "ser-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "ser-001" con 1 like, 0 dislikes y 0 neutrales

    @wip
    Escenario: LD6 - Una serie con el 30% de los capítulos calificados (histórico) y ninguna calificación en los últimos 7 días no se informa
      Dado que hoy es "2026-10-18"
      Y que el cliente "juan@gmail.com" calificó con 5 el capítulo 1 de "ser-001"
      Y que el cliente "juan@gmail.com" calificó con 5 el capítulo 2 de "ser-001"
      Y que el cliente "juan@gmail.com" calificó con 5 el capítulo 3 de "ser-001"
      Y que hoy es "2026-11-17"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe está vacío

    @wip
    Escenario: LD7 - Una serie con el 30% de los capítulos calificados (histórico) y promedio 3 cuenta como neutral
      Dado que hoy es "2026-10-18"
      Y que el cliente "juan@gmail.com" calificó con 1 el capítulo 1 de "ser-001"
      Y que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 3 el capítulo 2 de "ser-001"
      Y que el cliente "juan@gmail.com" calificó con 3 el capítulo 3 de "ser-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "ser-001" con 0 likes, 0 dislikes y 1 neutral

    @wip
    Escenario: LD8 - Una serie con el 30% de los capítulos calificados (histórico) y promedio 2 cuenta como dislike
      Dado que hoy es "2026-10-18"
      Y que el cliente "juan@gmail.com" calificó con 5 el capítulo 1 de "ser-001"
      Y que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 2 el capítulo 2 de "ser-001"
      Y que el cliente "juan@gmail.com" calificó con 2 el capítulo 3 de "ser-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "ser-001" con 0 likes, 1 dislike y 0 neutrales

    @wip
    Escenario: LD9 - Una serie con el 30% de los capítulos calificados (histórico) y promedio 3,5 cuenta como neutral
      Dado que hoy es "2026-10-18"
      Y que el cliente "juan@gmail.com" calificó con 1 el capítulo 1 de "ser-001"
      Y que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 4 el capítulo 2 de "ser-001"
      Y que el cliente "juan@gmail.com" calificó con 3 el capítulo 3 de "ser-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "ser-001" con 0 likes, 0 dislikes y 1 neutral

    @wip
    Escenario: LD10 - Una serie con el 30% de los capítulos calificados (histórico) y promedio 2,5 cuenta como dislike
      Dado que hoy es "2026-10-18"
      Y que el cliente "juan@gmail.com" calificó con 5 el capítulo 1 de "ser-001"
      Y que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 3 el capítulo 2 de "ser-001"
      Y que el cliente "juan@gmail.com" calificó con 2 el capítulo 3 de "ser-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "ser-001" con 0 likes, 1 dislike y 0 neutrales

    @wip
    Escenario: LD11 - Una serie con menos del 30% de los capítulos calificados no se informa
      Dado que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 5 el capítulo 1 de "ser-001"
      Y que el cliente "juan@gmail.com" calificó con 5 el capítulo 2 de "ser-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe está vacío

    @wip
    Escenario: LD12 - Una serie con el 30% de los capítulos calificados (histórico) y un capítulo calificado hace exactamente 7 días se informa
      Dado que hoy es "2026-10-18"
      Y que el cliente "juan@gmail.com" calificó con 1 el capítulo 1 de "ser-001"
      Y que el cliente "juan@gmail.com" calificó con 1 el capítulo 2 de "ser-001"
      Y que hoy es "2026-11-10"
      Y que el cliente "juan@gmail.com" calificó con 5 el capítulo 3 de "ser-001"
      Y que hoy es "2026-11-17"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "ser-001" con 1 like, 0 dislikes y 0 neutrales

  Regla: Una miniserie sigue la misma regla que una serie

    @wip
    Escenario: LD13 - Una miniserie sigue la misma regla que una serie
      Dado que existe la miniserie con identificador "min-001" que tiene 8 capítulos en la temporada 1
      Y que hoy es "2026-10-18"
      Y que el cliente "juan@gmail.com" calificó con 1 el capítulo 1 de "min-001"
      Y que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 4 el capítulo 2 de "min-001"
      Y que el cliente "juan@gmail.com" calificó con 4 el capítulo 3 de "min-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "min-001" con 1 like, 0 dislikes y 0 neutrales

  Regla: Solo se cuentan las calificaciones hechas durante la última semana (hoy + 7 días anteriores)

    Antecedentes:
      Dado que existe la película con identificador "pel-001"

    @wip
    Escenario: LD14 - Una calificación hecha hoy se informa
      Dado que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 4 el contenido "pel-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "pel-001" con 1 like, 0 dislikes y 0 neutrales

    @wip
    Escenario: LD15 - Una calificación hecha hace exactamente 7 días se informa
      Dado que hoy es "2026-11-10"
      Y que el cliente "juan@gmail.com" calificó con 4 el contenido "pel-001"
      Y que hoy es "2026-11-17"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "pel-001" con 1 like, 0 dislikes y 0 neutrales

    @wip
    Escenario: LD16 - Una calificación hecha hace 8 días no se informa
      Dado que hoy es "2026-11-09"
      Y que el cliente "juan@gmail.com" calificó con 4 el contenido "pel-001"
      Y que hoy es "2026-11-17"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe está vacío

    @wip
    Escenario: LD17 - Sin calificaciones en los últimos 7 días el informe está vacío
      Dado que hoy es "2026-10-18"
      Y que el cliente "juan@gmail.com" calificó con 4 el contenido "pel-001"
      Y que hoy es "2026-11-17"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe está vacío

    @wip
    Escenario: LD21 - De un contenido con calificaciones viejas y nuevas solo se cuentan las de la última semana
      Dado que el cliente con mail "ana@gmail.com" está registrado
      Y que hoy es "2026-11-09"
      Y que el cliente "juan@gmail.com" calificó con 4 el contenido "pel-001"
      Y que hoy es "2026-11-17"
      Y que el cliente "ana@gmail.com" calificó con 2 el contenido "pel-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "pel-001" con 0 likes, 1 dislike y 0 neutrales

  Regla: Cada registro del informe corresponde a un contenido y cuenta cuántos likes, dislikes y neutrales recibió

    Antecedentes:
      Dado que existe la película con identificador "pel-001"

    @wip
    Escenario: LD18 - Un solo usuario con varios contenidos calificados: un registro por contenido
      Dado que existe la película con identificador "pel-002"
      Y que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 5 el contenido "pel-001"
      Y que el cliente "juan@gmail.com" calificó con 1 el contenido "pel-002"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 2 registros
      Y el informe contiene un registro para el contenido "pel-001" con 1 like, 0 dislikes y 0 neutrales
      Y el informe contiene un registro para el contenido "pel-002" con 0 likes, 1 dislike y 0 neutrales

    @wip
    Escenario: LD19 - Varios usuarios con contenidos distintos: un registro por contenido
      Dado que existe la película con identificador "pel-002"
      Y que el cliente con mail "ana@gmail.com" está registrado
      Y que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 5 el contenido "pel-001"
      Y que el cliente "ana@gmail.com" calificó con 3 el contenido "pel-002"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 2 registros
      Y el informe contiene un registro para el contenido "pel-001" con 1 like, 0 dislikes y 0 neutrales
      Y el informe contiene un registro para el contenido "pel-002" con 0 likes, 0 dislikes y 1 neutral

    @wip
    Escenario: LD20 - Dos usuarios que califican distinto el mismo contenido generan un solo registro
      Dado que el cliente con mail "ana@gmail.com" está registrado
      Y que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 5 el contenido "pel-001"
      Y que el cliente "ana@gmail.com" calificó con 2 el contenido "pel-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "pel-001" con 1 like, 1 dislike y 0 neutrales

    @wip
    Escenario: LD22 - Dos usuarios que califican parecido el mismo contenido suman en el mismo contador
      Dado que el cliente con mail "ana@gmail.com" está registrado
      Y que hoy es "2026-11-17"
      Y que el cliente "juan@gmail.com" calificó con 5 el contenido "pel-001"
      Y que el cliente "ana@gmail.com" calificó con 4 el contenido "pel-001"
      Cuando Netflix pide los likes y dislikes de la semana
      Entonces el informe tiene exactamente 1 registro
      Y el informe contiene un registro para el contenido "pel-001" con 2 likes, 0 dislikes y 0 neutrales
