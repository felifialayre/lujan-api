class Novedades
  DIAS = 7

  def initialize(catalogo, proveedor_de_fecha)
    @catalogo = catalogo
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def recientes
    contenidos = todos_los_contenidos
    de_la_semana = de_la_semana(contenidos)
    return de_la_semana unless de_la_semana.empty?

    contenidos.max_by(1, &:fecha_de_novedad)
  end

  private

  def todos_los_contenidos
    @catalogo.todas_las_peliculas + @catalogo.todas_las_series
  end

  def de_la_semana(contenidos)
    hoy = @proveedor_de_fecha.hoy
    contenidos.select { |contenido| de_la_semana?(contenido.fecha_de_novedad, hoy) }
  end

  def de_la_semana?(fecha, hoy)
    fecha >= hoy - DIAS && fecha <= hoy
  end
end
