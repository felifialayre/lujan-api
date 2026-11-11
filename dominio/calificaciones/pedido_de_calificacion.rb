class PedidoDeCalificacion
  OPCIONES = { '1' => 1, '2' => 2, '3' => 3, '4' => 4, '5' => 5, 'No calificar' => 'no' }.freeze

  attr_reader :visualizacion

  def initialize(visualizacion)
    @visualizacion = visualizacion
  end

  def opciones
    OPCIONES
  end
end
