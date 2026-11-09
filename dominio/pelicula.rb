class Pelicula
  attr_reader :titulo, :identificador, :anio, :genero, :created_on, :updated_on
  attr_accessor :id

  def initialize(titulo, identificador, anio, genero, id = nil)
    @titulo = titulo
    @identificador = identificador
    @anio = anio
    @genero = genero
    @id = id
  end
end
