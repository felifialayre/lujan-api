require_relative './abstract_repository'
require_relative '../dominio/mi_lista/mi_lista'

class RepositorioMiLista < AbstractRepository
  self.table_name = :listas
  self.model_class = 'MiLista'

  protected

  def changeset(mi_lista)
    { usuario_id: mi_lista.cliente.id }
  end
end
