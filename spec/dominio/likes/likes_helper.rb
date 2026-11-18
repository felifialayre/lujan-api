require 'date'
require_relative '../../../dominio/visualizaciones/visualizacion'
require_relative '../../../dominio/usuarios/usuario'
require_relative '../../../dominio/contenidos/peliculas/pelicula'
require_relative '../../../dominio/contenidos/series/serie'
require_relative '../../../dominio/contenidos/series/temporada'
require_relative '../../../dominio/contenidos/series/capitulo'
require_relative '../../../dominio/tiempo/semana'

def hoy
  Date.new(2026, 11, 17)
end

def hace_un_mes
  Date.new(2026, 10, 18)
end

def semana
  Semana.terminada_el(hoy)
end

def juan
  @juan ||= Usuario.new('juan@test.com', 123, 1)
end

def pelicula(identificador = 'pel-001')
  Pelicula.new('Matrix', identificador, 1999, 'Ciencia ficción')
end

def serie_de(cantidad_de_capitulos, identificador = 'ser-001')
  capitulos = (1..cantidad_de_capitulos).map do |numero|
    Capitulo.new("#{identificador}-t1-c#{numero}", "Capitulo #{numero}")
  end
  Serie.new('Dark', identificador, '2017', 'Misterio', [Temporada.new(1, capitulos)])
end

def capitulo(serie, numero)
  serie.capitulos[numero - 1]
end

def calificada(usuario, visualizable, nota, fecha = hoy)
  visualizacion = Visualizacion.new(usuario, visualizable)
  visualizacion.calificar(nota, fecha)
  visualizacion
end
