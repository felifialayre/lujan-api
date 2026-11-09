class Pelicula
  attr_reader :titulo, :identificador, :anio, :genero, :created_on, :updated_on
  attr_accessor :id

  def self.desde_datos(datos)
    new(datos.titulo, datos.identificador, datos.anio, datos.genero)
  end

  def initialize(titulo, identificador, anio, genero, id = nil)
    @titulo = titulo
    @identificador = identificador
    @anio = anio
    @genero = genero
    @id = id
  end
end
