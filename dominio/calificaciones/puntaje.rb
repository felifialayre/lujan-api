require_relative '../errores'

class Puntaje
  VALIDOS = (1..5)

  attr_reader :valor

  def initialize(valor)
    raise ErrorDeCalificacion unless VALIDOS.cover?(valor)

    @valor = valor
  end

  def etiqueta
    valor.to_s
  end
end
