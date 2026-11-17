class Novedades
  def initialize(catalogo)
    @catalogo = catalogo
  end

  def de_la_semana
    contenidos
  end

  private

  def contenidos
    @catalogo.todas_las_peliculas + @catalogo.todas_las_series
  end
end
