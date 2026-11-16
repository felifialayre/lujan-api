require_relative './abstract_repository'
require_relative './repositorio_peliculas'
require_relative './repositorio_usuarios'

class RepositorioVisualizaciones < AbstractRepository
  self.table_name = :visualizaciones
  self.model_class = 'Visualizacion'

  def initialize(repositorio_usuarios = RepositorioUsuarios.new,
                 repositorio_peliculas = RepositorioPeliculas.new)
    super()
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
  end

  def buscar_de(usuario, visualizable)
    load_collection dataset.where(usuario_id: usuario.id, pelicula_id: visualizable.id).all
  end

  def pendientes_de(usuario)
    pendientes = dataset.where(usuario_id: usuario.id,
                               estado_calificacion: Visualizacion::PENDIENTE)
    load_collection pendientes.reverse(:id).all
  end

  protected

  def load_object(a_hash)
    usuario = @repositorio_usuarios.find(a_hash[:usuario_id])
    visualizable = @repositorio_peliculas.find(a_hash[:pelicula_id])
    Visualizacion.new(usuario, visualizable, a_hash[:id], a_hash[:calificacion],
                      estado: a_hash[:estado_calificacion])
  end

  def changeset(visualizacion)
    {
      usuario_id: visualizacion.usuario.id,
      pelicula_id: visualizacion.visualizable.id,
      calificacion: visualizacion.calificacion,
      estado_calificacion: visualizacion.estado
    }
  end
end
