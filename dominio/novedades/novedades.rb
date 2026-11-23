require_relative '../tiempo/semana'

class Novedades
  def initialize(catalogo, proveedor_de_fecha)
    @catalogo = catalogo
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def recientes(_cliente)
    contenidos = @catalogo.todos_los_contenidos
    de_la_semana = de_la_semana(contenidos)
    return de_la_semana unless de_la_semana.empty?

    contenidos.max_by(1, &:fecha_de_novedad)
  end

  private

  def de_la_semana(contenidos)
    semana = Semana.terminada_el(@proveedor_de_fecha.hoy)
    contenidos.select { |contenido| semana.incluye?(contenido.fecha_de_novedad) }
  end
end
