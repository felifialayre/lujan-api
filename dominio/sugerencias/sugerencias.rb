require_relative 'sugerencia'
require_relative '../likes/informe_de_likes'
require_relative '../visualizaciones/historial_de_visualizaciones'
require_relative '../tiempo/semana'

class Sugerencias
  def initialize(catalogo, visualizaciones, novedades, proveedor_de_fecha)
    @catalogo = catalogo
    @visualizaciones = visualizaciones
    @novedades = novedades
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def para(chat_id)
    sugerencia = Sugerencia.new(HistorialDeVisualizaciones.new([]))
    sugerencia.elegir_de(@novedades.recientes(chat_id))
    sugerencia.elegir_de(mas_likeados_de_la_semana)
    sugerencia.contenidos
  end

  private

  def mas_likeados_de_la_semana
    InformeDeLikes.new(Semana.terminada_el(@proveedor_de_fecha.hoy),
                       @catalogo.todos_los_contenidos, @visualizaciones.calificadas)
                  .mas_likeados
  end
end
