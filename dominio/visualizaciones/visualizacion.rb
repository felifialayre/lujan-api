require_relative '../errores'

class Visualizacion
  PENDIENTE = 'pendiente'.freeze
  CALIFICADA = 'calificada'.freeze
  DESCARTADA = 'descartada'.freeze
  SIN_CALIFICAR = 'no'.freeze
  MENSAJE_USUARIO_OBLIGATORIO = 'El usuario es obligatorio'.freeze
  MENSAJE_VISUALIZABLE_OBLIGATORIO = 'El visualizable es obligatorio'.freeze

  attr_reader :usuario, :visualizable, :calificacion, :estado, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario, visualizable, id = nil, calificacion = nil, estado: PENDIENTE)
    validar_presencia(usuario, MENSAJE_USUARIO_OBLIGATORIO)
    validar_presencia(visualizable, MENSAJE_VISUALIZABLE_OBLIGATORIO)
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

  private

  def validar_presencia(campo, mensaje)
    raise ArgumentError, mensaje if campo.nil?
  end
end
