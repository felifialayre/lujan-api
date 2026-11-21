# language: es
Característica: US23 - Detalles de contenido
  Como cliente al que se le sugiere contenido
  Quiero poder acceder a los detalles de un contenido sugerido
  Para tener más información sobre el mismo a la hora de elegir qué ver

  Antecedentes:
    Dado que el cliente con mail "juan@gmail.com" está registrado

  Regla: Al elegir un contenido se le muestran los detalles que ya tenemos y los que trae OMDB

    @wip
    Escenario: DC1 - Se piden los detalles de una película y se muestra la información completa
      Dado que existe la película "Matrix" de género "Ciencia ficción"
      Y que OMDB tiene para "Matrix" el director "Lana Wachowski", el idioma original "Inglés" y la duración "136 min"
      Cuando el cliente pide los detalles de "Matrix"
      Entonces se le muestran los detalles de "Matrix" de tipo "Película" y género "Ciencia ficción"
      Y se le muestra el director "Lana Wachowski"
      Y se le muestra el idioma original "Inglés"
      Y se le muestra la duración "136 min"

    @wip
    Escenario: DC2 - Se piden los detalles de una serie y se muestran sus temporadas y episodios
      Dado que existe la serie "Dark" de género "Misterio"
      Y que OMDB tiene para "Dark" el director "Baran bo Odar", el idioma original "Alemán", 3 temporadas y 26 episodios
      Cuando el cliente pide los detalles de "Dark"
      Entonces se le muestran los detalles de "Dark" de tipo "Serie" y género "Misterio"
      Y se le muestra el director "Baran bo Odar"
      Y se le muestra el idioma original "Alemán"
      Y se le muestran 3 temporadas y 26 episodios

    @wip
    Escenario: DC3 - Se piden los detalles de una miniserie y se muestran sus temporadas y episodios
      Dado que existe la miniserie "Gambito de dama" de género "Drama"
      Y que OMDB tiene para "Gambito de dama" el director "Scott Frank", el idioma original "Inglés", 1 temporada y 7 episodios
      Cuando el cliente pide los detalles de "Gambito de dama"
      Entonces se le muestran los detalles de "Gambito de dama" de tipo "Miniserie" y género "Drama"
      Y se le muestra el director "Scott Frank"
      Y se le muestra el idioma original "Inglés"
      Y se le muestran 1 temporada y 7 episodios

  Regla: Si OMDB no está disponible sólo se muestran los datos que ya tenemos

    @wip
    Escenario: DC5 - La API de OMDB está caída y se avisa que no hay más información
      Dado que existe la película "Matrix" de género "Ciencia ficción"
      Y que OMDB no está disponible
      Cuando el cliente pide los detalles de "Matrix"
      Entonces se le muestran los detalles de "Matrix" de tipo "Película" y género "Ciencia ficción"
      Y se le avisa "No hay más información disponible"

    @wip
    Escenario: DC6 - OMDB no tiene información del contenido y se avisa que no hay más información
      Dado que existe la película "Matrix" de género "Ciencia ficción"
      Y que OMDB no tiene información de "Matrix"
      Cuando el cliente pide los detalles de "Matrix"
      Entonces se le muestran los detalles de "Matrix" de tipo "Película" y género "Ciencia ficción"
      Y se le avisa "No hay más información disponible"

  Regla: Si la información de OMDB está disponible de forma parcial, no se muestran los campos faltantes

    @wip
    Escenario: DC7 - OMDB sólo tiene el director de una película y no se muestran los campos faltantes
      Dado que existe la película "Matrix" de género "Ciencia ficción"
      Y que OMDB tiene para "Matrix" solamente el director "Lana Wachowski"
      Cuando el cliente pide los detalles de "Matrix"
      Entonces se le muestran los detalles de "Matrix" de tipo "Película" y género "Ciencia ficción"
      Y se le muestra el director "Lana Wachowski"
      Y no se le muestra el idioma original
      Y no se le muestra la duración

    @wip
    Escenario: DC8 - OMDB no tiene la cantidad de episodios de una serie y no se muestra ese campo
      Dado que existe la serie "Dark" de género "Misterio"
      Y que OMDB tiene para "Dark" solamente 3 temporadas
      Cuando el cliente pide los detalles de "Dark"
      Entonces se le muestran los detalles de "Dark" de tipo "Serie" y género "Misterio"
      Y se le muestran 3 temporadas
      Y no se le muestra la cantidad de episodios
