require_relative 'puntaje'

class PedidoDeCalificacion
  attr_reader :visualizacion

  def initialize(visualizacion)
    @visualizacion = visualizacion
  end

  def visualizacion_id
    visualizacion.id
  end

  def chat_id
    visualizacion.chat_id_del_usuario
  end

  def titulo
    visualizacion.titulo_del_visualizable
  end

  def opciones
    Puntaje.posibles
  end
end
