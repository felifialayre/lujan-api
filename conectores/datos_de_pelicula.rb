require_relative '../dominio/errores'

class DatosDePelicula
  MENSAJE_LOTE_INVALIDO =
    'El request debe traer un arreglo de películas en la clave peliculas'.freeze

  attr_reader :titulo, :identificador, :anio, :genero

  def self.desde_lote(lote)
    raise LoteInvalido, MENSAJE_LOTE_INVALIDO unless lote.is_a?(Array)

    lote.map { |datos| desde_hash(datos) }
  end

  def self.desde_hash(datos)
    new(datos[:titulo], datos[:id_contenido_visualizable], datos[:anio], datos[:genero])
  end

  def initialize(titulo, identificador, anio, genero)
    @titulo = titulo
    @identificador = identificador
    @anio = anio
    @genero = genero
  end
end
