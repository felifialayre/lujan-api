# language: es
Característica: US09 - Buscar por título
  Como cliente
  Quiero buscar un contenido por título
  Para saber si está en Netflix

  Regla: Si la plataforma tiene el contenido, se le muestra con su título, tipo y género

    Escenario: BT1 - Busco una película por su título y la plataforma me responde que la tiene
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y que existe la película "Matrix" de género "Ciencia ficción"
      Cuando el cliente busca el título "Matrix"
      Entonces se le muestra 1 resultado
      Y se le muestra el resultado "Matrix" de tipo "Película" y género "Ciencia ficción"

    Escenario: BT2 - Busco una serie por su título y la plataforma me responde que la tiene
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y que existe la serie "Dark" de género "Misterio"
      Cuando el cliente busca el título "Dark"
      Entonces se le muestra 1 resultado
      Y se le muestra el resultado "Dark" de tipo "Serie" y género "Misterio"

    Escenario: BT3 - Busco una miniserie por su título y la plataforma me responde que la tiene
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y que existe la miniserie "Gambito de dama" de género "Drama"
      Cuando el cliente busca el título "Gambito de dama"
      Entonces se le muestra 1 resultado
      Y se le muestra el resultado "Gambito de dama" de tipo "Miniserie" y género "Drama"

  Regla: La búsqueda no distingue mayúsculas ni tildes

    Esquema del escenario: BT4 - Busco un título sin respetar mayúsculas ni tildes y la plataforma lo encuentra
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y que existe la película "Matrix" de género "Ciencia ficción"
      Cuando el cliente busca el título "<busqueda>"
      Entonces se le muestra 1 resultado
      Y se le muestra el resultado "Matrix" de tipo "Película" y género "Ciencia ficción"

      Ejemplos:
        | busqueda |
        | matrix   |
        | MATRIX   |
        | Mátrix   |

  Regla: Alcanza con una parte del título para encontrar el contenido

    Escenario: BT5 - Busco una parte del título y la plataforma me responde con el contenido
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y que existe la película "Matrix" de género "Ciencia ficción"
      Cuando el cliente busca el título "matr"
      Entonces se le muestra 1 resultado
      Y se le muestra el resultado "Matrix" de tipo "Película" y género "Ciencia ficción"

  Regla: Si el título coincide con varios contenidos, se muestran todos

    Escenario: BT6 - Busco un título que coincide con varios contenidos y la plataforma me responde con todos
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y que existe la película "Matrix" de género "Ciencia ficción"
      Y que existe la película "Matrix Reloaded" de género "Ciencia ficción"
      Y que existe la serie "Dark" de género "Misterio"
      Cuando el cliente busca el título "Matrix"
      Entonces se le muestran 2 resultados
      Y se le muestra el resultado "Matrix" de tipo "Película" y género "Ciencia ficción"
      Y se le muestra el resultado "Matrix Reloaded" de tipo "Película" y género "Ciencia ficción"
      Y no se le muestra el resultado "Dark"

  Regla: Si la plataforma no tiene el contenido, responde que no lo tiene

    Escenario: BT7 - Busco un título que no está y la plataforma me responde que no lo tiene
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y que existe la película "Matrix" de género "Ciencia ficción"
      Cuando el cliente busca el título "Alien"
      Entonces se le informa que la plataforma no tiene ese título

  Regla: Solo pueden buscar los clientes registrados

    Escenario: BT8 - Un cliente no registrado busca un título y se le pide que se registre
      Dado que el usuario no está registrado en el sistema
      Y que existe la película "Matrix" de género "Ciencia ficción"
      Cuando el cliente busca el título "Matrix"
      Entonces se le pide que se registre
      Y no se le muestran resultados

  Regla: Una búsqueda sin título se rechaza

    Escenario: BT9 - Busco sin indicar un título y la plataforma rechaza la búsqueda
      Dado que el cliente con mail "juan@gmail.com" está registrado
      Y que existe la película "Matrix" de género "Ciencia ficción"
      Cuando el cliente busca sin indicar un título
      Entonces se rechaza la búsqueda
      Y no se le muestran resultados
