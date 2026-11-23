require_relative 'sugerencia'
require_relative '../likes/informe_de_likes'
require_relative '../visualizaciones/historial_de_visualizaciones'
require_relative '../tiempo/semana'
require_relative '../tiempo/historico'

class Sugerencias
  def initialize(catalogo, visualizaciones, novedades, proveedor_de_fecha)
    @catalogo = catalogo
    @visualizaciones = visualizaciones
    @novedades = novedades
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def para(cliente)
    historial = HistorialDeVisualizaciones.new(@visualizaciones.de_usuario(cliente))
    sugerencia = Sugerencia.new(historial)
    novedades = @novedades.recientes(cliente.chat_id)
    sugerencia.elegir_de(novedades)
    sugerencia.elegir_de(mas_likeados_en(Semana.terminada_el(@proveedor_de_fecha.hoy)))
    sugerencia.elegir_de(mas_likeados_en(Historico.new(@proveedor_de_fecha.hoy)))
    sugerencia.completar_con(novedades)
    sugerencia.contenidos
  end

  private

  def mas_likeados_en(periodo)
    InformeDeLikes.new(periodo, @catalogo.todos_los_contenidos, @visualizaciones.calificadas)
                  .mas_likeados
  end
end
