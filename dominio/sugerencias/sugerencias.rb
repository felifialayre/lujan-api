require_relative 'sugerencia'
require_relative '../visualizaciones/historial_de_visualizaciones'

class Sugerencias
  def initialize(novedades)
    @novedades = novedades
  end

  def para(chat_id)
    sugerencia = Sugerencia.new(HistorialDeVisualizaciones.new([]))
    sugerencia.elegir_de(@novedades.recientes(chat_id))
    sugerencia.contenidos
  end
end
