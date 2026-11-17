class Novedades
  DIAS = 7

  def initialize(catalogo, proveedor_de_fecha)
    @catalogo = catalogo
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def de_la_semana
    hoy = @proveedor_de_fecha.hoy
    contenidos.select { |contenido| de_la_semana?(contenido.fecha_de_novedad, hoy) }
  end

  private

  def contenidos
    @catalogo.todas_las_peliculas + @catalogo.todas_las_series
  end

  def de_la_semana?(fecha, hoy)
    fecha >= hoy - DIAS && fecha <= hoy
  end
end
