class DatosDePelicula
  attr_reader :titulo, :identificador, :anio, :genero

  def initialize(titulo, identificador, anio, genero)
    @titulo = titulo
    @identificador = identificador
    @anio = anio
    @genero = genero
  end
end
