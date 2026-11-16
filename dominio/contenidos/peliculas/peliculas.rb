class Peliculas
  def initialize(repositorio_peliculas)
    @repositorio_peliculas = repositorio_peliculas
  end

  def guardar_todas(peliculas)
    peliculas.each { |pelicula| @repositorio_peliculas.save(pelicula) }
  end

  def pelicula_con_identificador(identificador)
    @repositorio_peliculas.buscar_con_identificador(identificador)
  end

  def todas
    @repositorio_peliculas.all
  end
end
