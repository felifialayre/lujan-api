require_relative 'calificacion'
require_relative '../errores'

class Calificada < Calificacion
  PUNTAJES = (1..5)

  attr_reader :puntaje, :fecha

  def initialize(puntaje, fecha)
    super()
    raise ErrorDeCalificacion unless PUNTAJES.cover?(puntaje)

    @puntaje = puntaje
    @fecha = fecha
  end

  def nombre
    CALIFICADA
  end

  def respondida?
    true
  end
end
