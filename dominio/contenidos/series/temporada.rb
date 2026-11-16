require_relative 'capitulo'
require_relative '../../errores'

class Temporada
  attr_reader :numero, :capitulos

  def self.desde_datos(datos)
    capitulos = datos.datos_de_capitulos.map do |datos_capitulo|
      Capitulo.desde_datos(datos_capitulo)
    end
    new(datos.numero, capitulos)
  end

  def initialize(numero, capitulos)
    validar_presencia(numero, capitulos)
    @numero = numero
    @capitulos = capitulos
  end

  def agregar_capitulo(capitulo)
    @capitulos << capitulo
  end

  def cant_capitulos
    @capitulos.size
  end

  def identificadores_de_capitulos
    @capitulos.map(&:identificador)
  end

  private

  def validar_presencia(*campos)
    raise CamposFaltantes if campos.any? { |campo| campo.to_s.strip.empty? }
  end
end
