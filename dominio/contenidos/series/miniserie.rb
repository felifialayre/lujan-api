require_relative '../contenido_con_temporadas'
require_relative 'temporada'
require_relative 'capitulo'

class Miniserie < ContenidoConTemporadas
  TEMPORADA_UNICA = 1

  def self.desde_datos(datos)
    capitulos = datos.datos_de_capitulos.map do |datos_capitulo|
      Capitulo.desde_datos(datos_capitulo)
    end
    new(datos.titulo, datos.identificador, datos.anio, datos.genero, capitulos)
  end

  def initialize(titulo, identificador, anio, genero, capitulos)
    super(titulo, identificador, anio, genero, [Temporada.new(TEMPORADA_UNICA, capitulos)])
  end
end
