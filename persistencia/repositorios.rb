class Repositorios
  attr_reader :usuarios, :peliculas, :series, :visualizaciones, :mi_lista

  def initialize(usuarios, peliculas, series, visualizaciones, mi_lista)
    @usuarios = usuarios
    @peliculas = peliculas
    @series = series
    @visualizaciones = visualizaciones
    @mi_lista = mi_lista
  end
end
