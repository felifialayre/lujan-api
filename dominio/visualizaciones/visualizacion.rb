class Visualizacion
  PENDIENTE = 'pendiente'.freeze
  CALIFICADA = 'calificada'.freeze
  DESCARTADA = 'descartada'.freeze

  attr_reader :usuario, :pelicula, :calificacion, :estado, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario, pelicula, id = nil, calificacion = nil, estado: PENDIENTE)
    @usuario = usuario
    @pelicula = pelicula
    @id = id
    @calificacion = calificacion
    @estado = estado
  end

  def calificar(puntaje)
    @calificacion = puntaje
    @estado = CALIFICADA
  end

  def descartar_calificacion
    @estado = DESCARTADA
  end
end
