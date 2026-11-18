require_relative './abstract_repository'
require_relative './repositorio_peliculas'
require_relative './repositorio_series'
require_relative './repositorio_usuarios'

class RepositorioVisualizaciones < AbstractRepository
  self.table_name = :visualizaciones
  self.model_class = 'Visualizacion'

  def initialize(repositorio_usuarios = RepositorioUsuarios.new,
                 repositorio_peliculas = RepositorioPeliculas.new,
                 repositorio_series = RepositorioSeries.new)
    super()
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_series = repositorio_series
  end

  def buscar_de(usuario, visualizable)
    load_collection dataset.where(usuario_id: usuario.id,
                                  identificador_visualizable: visualizable.identificador).all
  end

  def de_usuario(usuario)
    load_collection dataset.where(usuario_id: usuario.id).all
  end

  def pendientes_de(usuario)
    pendientes = dataset.where(usuario_id: usuario.id,
                               estado_calificacion: Calificacion::PENDIENTE)
    load_collection pendientes.reverse(:id).all
  end

  def calificadas
    load_collection dataset.where(estado_calificacion: Calificacion::CALIFICADA).all
  end

  protected

  def load_object(a_hash)
    usuario = @repositorio_usuarios.find(a_hash[:usuario_id])
    visualizable = buscar_visualizable(a_hash[:identificador_visualizable])
    calificacion = Calificacion.desde(a_hash[:estado_calificacion], a_hash[:calificacion],
                                      a_hash[:fecha_calificacion])
    Visualizacion.new(usuario, visualizable, a_hash[:id], calificacion)
  end

  def buscar_visualizable(identificador)
    @repositorio_peliculas.buscar_con_identificador(identificador) ||
      @repositorio_series.buscar_capitulo_con_identificador(identificador)
  end

  def changeset(visualizacion)
    {
      usuario_id: visualizacion.usuario.id,
      identificador_visualizable: visualizacion.visualizable.identificador,
      calificacion: visualizacion.calificacion,
      estado_calificacion: visualizacion.estado,
      fecha_calificacion: visualizacion.fecha_de_calificacion
    }
  end
end
