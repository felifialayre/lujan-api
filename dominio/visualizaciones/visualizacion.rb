class Visualizacion
  PENDIENTE = 'pendiente'.freeze
  CALIFICADA = 'calificada'.freeze
  DESCARTADA = 'descartada'.freeze

  attr_reader :usuario, :pelicula, :calificacion, :estado, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario, pelicula, id = nil, calificacion = nil)
    @usuario = usuario
    @pelicula = pelicula
    @id = id
    @calificacion = calificacion
    @estado = PENDIENTE
  end

  def calificar(puntaje)
    @calificacion = puntaje
    @estado = CALIFICADA
  end

  def descartar_calificacion
    @estado = DESCARTADA
  end
end
