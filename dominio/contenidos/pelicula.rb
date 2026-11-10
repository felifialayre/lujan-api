require_relative '../errores'

class Pelicula
  attr_reader :titulo, :identificador, :anio, :genero, :created_on, :updated_on
  attr_accessor :id

  def self.desde_datos(datos)
    new(datos.titulo, datos.identificador, datos.anio, datos.genero)
  end

  def initialize(titulo, identificador, anio, genero, id = nil)
    validar_presencia(titulo, identificador, anio, genero)
    @titulo = titulo
    @identificador = identificador
    @anio = anio
    @genero = genero
    @id = id
  end

  private

  def validar_presencia(*campos)
    raise CamposFaltantes if campos.any? { |campo| campo.to_s.strip.empty? }
  end
end
