class DatosDePelicula
  attr_reader :titulo, :identificador, :anio, :genero

  def self.desde_hash(datos)
    new(datos[:titulo], datos[:identificador], datos[:anio], datos[:genero])
  end

  def initialize(titulo, identificador, anio, genero)
    @titulo = titulo
    @identificador = identificador
    @anio = anio
    @genero = genero
  end
end
