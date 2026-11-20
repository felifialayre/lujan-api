require_relative 'calificacion'
require_relative 'puntaje'

class Calificada < Calificacion
  attr_reader :fecha

  def initialize(puntaje, fecha)
    super()
    @puntaje = Puntaje.new(puntaje)
    @fecha = fecha
  end

  def puntaje
    @puntaje.valor
  end

  def nombre
    CALIFICADA
  end

  def respondida?
    true
  end
end
