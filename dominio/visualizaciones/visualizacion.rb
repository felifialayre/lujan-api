class Visualizacion
  attr_reader :usuario_id, :pelicula_id, :created_on, :updated_on
  attr_accessor :id

  def initialize(usuario_id, pelicula_id, id = nil)
    @usuario_id = usuario_id
    @pelicula_id = pelicula_id
    @id = id
  end
end
