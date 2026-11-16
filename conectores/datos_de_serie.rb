require_relative 'datos_de_temporada'

class DatosDeSerie
  attr_reader :titulo, :identificador, :anio, :genero, :datos_de_temporadas

  def self.desde_hash(datos)
    datos_de_temporadas = datos[:temporadas].map do |datos_temporada|
      DatosDeTemporada.desde_hash(datos_temporada)
    end
    new(datos[:titulo], datos[:identificador], datos[:anio], datos[:genero], datos_de_temporadas)
  end

  def initialize(titulo, identificador, anio, genero, datos_de_temporadas)
    @titulo = titulo
    @identificador = identificador
    @anio = anio
    @genero = genero
    @datos_de_temporadas = datos_de_temporadas
  end
end
