require_relative '../errores'
require_relative '../calificaciones/calificacion'
require_relative '../calificaciones/pendiente'
require_relative '../calificaciones/calificada'

class Visualizacion
  MENSAJE_USUARIO_OBLIGATORIO = 'El usuario es obligatorio'.freeze
  MENSAJE_VISUALIZABLE_OBLIGATORIO = 'El visualizable es obligatorio'.freeze

  attr_reader :usuario, :visualizable, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario, visualizable, id = nil, calificacion = Pendiente.new)
    validar_presencia(usuario, MENSAJE_USUARIO_OBLIGATORIO)
    validar_presencia(visualizable, MENSAJE_VISUALIZABLE_OBLIGATORIO)
    @usuario = usuario
    @visualizable = visualizable
    @id = id
    @calificacion = calificacion
  end

  def chat_id_del_usuario
    usuario.chat_id
  end

  def titulo_del_visualizable
    visualizable.titulo
  end

  def identificador_del_visualizable
    visualizable.identificador
  end

  def id_del_usuario
    usuario.id
  end

  def calificar(puntaje, fecha)
    @calificacion = Calificada.new(puntaje, fecha)
  end

  def calificacion
    @calificacion.puntaje
  end

  def fecha_de_calificacion
    @calificacion.fecha
  end

  def estado
    @calificacion.nombre
  end

  def respondida?
    @calificacion.respondida?
  end

  private

  def validar_presencia(campo, mensaje)
    raise ArgumentError, mensaje if campo.nil?
  end
end
