require_relative '../contenido_con_temporadas'
require_relative 'temporada'
require_relative 'capitulo'
require_relative '../../errores'

class Miniserie < ContenidoConTemporadas
  MAXIMO_CAPITULOS = 8
  TEMPORADA_UNICA = 1

  def self.desde_datos(datos)
    capitulos = datos.datos_de_capitulos.map do |datos_capitulo|
      Capitulo.desde_datos(datos_capitulo)
    end
    new(datos.titulo, datos.identificador, datos.anio, datos.genero, capitulos)
  end

  def initialize(titulo, identificador, anio, genero, capitulos)
    super(titulo, identificador, anio, genero, [Temporada.new(TEMPORADA_UNICA, capitulos)])
    validar_limite(cantidad_de_capitulos)
  end

  def tipo
    :miniserie
  end

  def miniserie?
    true
  end

  def agregar_capitulo(capitulo)
    validar_limite(cantidad_de_capitulos + 1)
    incorporar(TEMPORADA_UNICA, capitulo)
  end

  private

  def validar_limite(cantidad_de_capitulos)
    raise LimiteDeMiniserieSuperado if cantidad_de_capitulos > MAXIMO_CAPITULOS
  end
end
