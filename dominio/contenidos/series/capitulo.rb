require_relative '../contenido_visualizable'
require_relative '../../errores'

class Capitulo < ContenidoVisualizable
  attr_reader :identificador, :titulo

  def self.desde_datos(datos)
    new(datos.identificador, datos.titulo)
  end

  def initialize(identificador, titulo)
    super()
    validar_presencia(identificador, titulo)
    @identificador = identificador
    @titulo = titulo
  end

  private

  def validar_presencia(*campos)
    raise CamposFaltantes if campos.any? { |campo| campo.to_s.strip.empty? }
  end
end
