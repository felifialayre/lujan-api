require_relative 'datos_de_capitulo'

class DatosDeMiniserie
  attr_reader :titulo, :identificador, :anio, :genero, :datos_de_capitulos

  def self.desde_hash(datos)
    datos_de_capitulos = (datos[:capitulos] || []).map do |datos_capitulo|
      DatosDeCapitulo.desde_hash(datos_capitulo)
    end
    new(datos[:titulo], datos[:identificador], datos[:anio], datos[:genero], datos_de_capitulos)
  end

  def initialize(titulo, identificador, anio, genero, datos_de_capitulos)
    @titulo = titulo
    @identificador = identificador
    @anio = anio
    @genero = genero
    @datos_de_capitulos = datos_de_capitulos
  end
end
