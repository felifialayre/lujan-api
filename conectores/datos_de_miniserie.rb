require_relative 'datos_de_capitulo'

class DatosDeMiniserie
  attr_reader :titulo, :identificador, :anio, :genero, :datos_de_capitulos

  def initialize(titulo, identificador, anio, genero, datos_de_capitulos)
    @titulo = titulo
    @identificador = identificador
    @anio = anio
    @genero = genero
    @datos_de_capitulos = datos_de_capitulos
  end
end
