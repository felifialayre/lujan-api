require_relative 'datos_de_capitulo'

class DatosDeTemporada
  attr_reader :numero, :datos_de_capitulos

  def self.desde_hash(datos)
    datos_de_capitulos = datos[:capitulos].map do |datos_capitulo|
      DatosDeCapitulo.desde_hash(datos_capitulo)
    end
    new(datos[:numero], datos_de_capitulos)
  end

  def initialize(numero, datos_de_capitulos)
    @numero = numero
    @datos_de_capitulos = datos_de_capitulos
  end
end
