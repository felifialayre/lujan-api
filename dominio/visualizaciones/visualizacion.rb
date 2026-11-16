require_relative '../errores'

class Visualizacion
  PENDIENTE = 'pendiente'.freeze
  CALIFICADA = 'calificada'.freeze
  DESCARTADA = 'descartada'.freeze
  SIN_CALIFICAR = 'no'.freeze

  attr_reader :usuario, :visualizable, :calificacion, :estado, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario, visualizable, id = nil, calificacion = nil, estado: PENDIENTE)
    @usuario = usuario
    @visualizable = visualizable
    @id = id
    @calificacion = calificacion
    @estado = estado
  end

  def calificar(puntaje)
    @calificacion = puntaje
    @estado = CALIFICADA
  end

  def descartar_calificacion
    @calificacion = nil
    @estado = DESCARTADA
  end

  def registrar_calificacion(respuesta)
    return descartar_calificacion if respuesta == SIN_CALIFICAR
    raise ErrorDeCalificacion unless (1..5).cover?(respuesta)

    calificar(respuesta)
  end

  def respondida?
    estado != PENDIENTE
  end
end
