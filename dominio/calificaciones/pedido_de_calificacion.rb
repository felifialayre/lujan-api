require_relative '../visualizaciones/visualizacion'

class PedidoDeCalificacion
  OPCIONES = { '1' => 1, '2' => 2, '3' => 3, '4' => 4, '5' => 5,
               'No calificar' => Visualizacion::SIN_CALIFICAR }.freeze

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
    OPCIONES
  end
end
