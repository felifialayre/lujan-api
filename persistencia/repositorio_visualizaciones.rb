require_relative './abstract_repository'

class RepositorioVisualizaciones < AbstractRepository
  self.table_name = :visualizaciones
  self.model_class = 'Visualizacion'

  protected

  def load_object(a_hash)
    Visualizacion.new(a_hash[:usuario_id], a_hash[:pelicula_id], a_hash[:id])
  end

  def changeset(visualizacion)
    {
      usuario_id: visualizacion.usuario_id,
      pelicula_id: visualizacion.pelicula_id
    }
  end
end
