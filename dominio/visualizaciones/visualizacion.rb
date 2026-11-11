class Visualizacion
  attr_reader :usuario, :pelicula, :calificacion, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario, pelicula, id = nil, calificacion = nil)
    @usuario = usuario
    @pelicula = pelicula
    @id = id
    @calificacion = calificacion
  end

  def calificar(puntaje)
    @calificacion = puntaje
  end
end
