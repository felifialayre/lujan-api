class CatalogoDeVisualizables
  def initialize(repositorio_peliculas, repositorio_series)
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_series = repositorio_series
  end

  def identificador_en_uso?(identificador)
    !@repositorio_peliculas.buscar_con_identificador(identificador).nil?
  end
end
