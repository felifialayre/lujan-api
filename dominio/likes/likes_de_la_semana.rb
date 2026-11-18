require_relative 'informe_de_likes'
require_relative '../tiempo/semana'

class LikesDeLaSemana
  def initialize(catalogo, visualizaciones, proveedor_de_fecha)
    @catalogo = catalogo
    @visualizaciones = visualizaciones
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def informe
    InformeDeLikes.new(Semana.terminada_el(@proveedor_de_fecha.hoy), contenidos,
                       @visualizaciones.calificadas)
  end

  private

  def contenidos
    @catalogo.todas_las_peliculas + @catalogo.todas_las_series
  end
end
