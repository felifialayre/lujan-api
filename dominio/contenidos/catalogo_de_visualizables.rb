class CatalogoDeVisualizables
  def initialize(repositorio_peliculas, repositorio_series)
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_series = repositorio_series
  end

  def identificador_en_uso?(identificador)
    pelicula_en_uso?(identificador) || capitulo_en_uso?(identificador)
  end

  private

  def pelicula_en_uso?(identificador)
    !@repositorio_peliculas.buscar_con_identificador(identificador).nil?
  end

  def capitulo_en_uso?(identificador)
    !@repositorio_series.buscar_capitulo_con_identificador(identificador).nil?
  end
end
