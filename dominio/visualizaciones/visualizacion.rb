class Visualizacion
  attr_reader :usuario, :pelicula, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario, pelicula, id = nil)
    @usuario = usuario
    @pelicula = pelicula
    @id = id
  end
end
