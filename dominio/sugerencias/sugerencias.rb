require_relative 'sugerencia'
require_relative '../likes/informe_de_likes'
require_relative '../visualizaciones/historial_de_visualizaciones'
require_relative '../tiempo/semana'
require_relative '../tiempo/historico'

class Sugerencias
  def initialize(catalogo, clientes, visualizaciones, novedades, proveedor_de_fecha)
    @catalogo = catalogo
    @clientes = clientes
    @visualizaciones = visualizaciones
    @novedades = novedades
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def para(chat_id)
    sugerencia = Sugerencia.new(historial_de(chat_id))
    novedades = @novedades.recientes(chat_id)
    sugerencia.elegir_de(novedades)
    sugerencia.elegir_de(mas_likeados_en(Semana.terminada_el(@proveedor_de_fecha.hoy)))
    sugerencia.elegir_de(mas_likeados_en(Historico.new(@proveedor_de_fecha.hoy)))
    sugerencia.completar_con(novedades)
    sugerencia.contenidos
  end

  private

  def historial_de(chat_id)
    cliente = @clientes.cliente_con_chat_id(chat_id)
    HistorialDeVisualizaciones.new(@visualizaciones.de_usuario(cliente))
  end

  def mas_likeados_en(periodo)
    InformeDeLikes.new(periodo, @catalogo.todos_los_contenidos, @visualizaciones.calificadas)
                  .mas_likeados
  end
end
