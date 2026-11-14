require_relative '../../errores'

class Serie
  attr_reader :titulo, :identificador, :anio, :genero, :temporadas

  def initialize(titulo, identificador, anio, genero, temporadas)
    validar_presencia(titulo, identificador, anio, genero)
    @titulo = titulo
    @identificador = identificador
    @anio = anio.to_i
    @genero = genero
    @temporadas = temporadas
  end

  private

  def validar_presencia(*campos)
    raise CamposFaltantes if campos.any? { |campo| campo.to_s.strip.empty? }
  end
end
