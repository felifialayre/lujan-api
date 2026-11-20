require_relative 'puntaje'

class PedidoDeCalificacion
  attr_reader :visualizacion

  def initialize(visualizacion)
    @visualizacion = visualizacion
  end

  def chat_id
    visualizacion.usuario.chat_id
  end

  def titulo
    visualizacion.visualizable.titulo
  end

  def opciones
    Puntaje.posibles
  end
end
