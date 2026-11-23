require_relative './abstract_repository'
require_relative './repositorio_usuarios'
require_relative '../dominio/mi_lista/mi_lista'

class RepositorioMiLista < AbstractRepository
  self.table_name = :listas
  self.model_class = 'MiLista'

  def initialize(repositorio_usuarios = RepositorioUsuarios.new)
    super()
    @repositorio_usuarios = repositorio_usuarios
  end

  def de_cliente(cliente)
    load_object(dataset.where(usuario_id: cliente.id).first)
  end

  protected

  def load_object(a_hash)
    MiLista.new(@repositorio_usuarios.find(a_hash[:usuario_id]), [], a_hash[:id])
  end

  def changeset(mi_lista)
    { usuario_id: mi_lista.cliente.id }
  end
end
