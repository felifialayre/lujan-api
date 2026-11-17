class Repositorios
  attr_reader :usuarios, :peliculas, :series, :visualizaciones

  def initialize(usuarios, peliculas, series, visualizaciones)
    @usuarios = usuarios
    @peliculas = peliculas
    @series = series
    @visualizaciones = visualizaciones
  end
end
