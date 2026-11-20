require_relative '../errores'

class Puntaje
  VALIDOS = (1..5)

  attr_reader :valor

  def self.posibles
    VALIDOS.map { |valor| new(valor) }
  end

  def initialize(valor)
    raise ErrorDeCalificacion unless VALIDOS.cover?(valor)

    @valor = valor
  end

  def etiqueta
    valor.to_s
  end
end
