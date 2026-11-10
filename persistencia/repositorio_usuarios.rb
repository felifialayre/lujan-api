require_relative './abstract_repository'

class RepositorioUsuarios < AbstractRepository
  self.table_name = :usuarios
  self.model_class = 'Usuario'

  def buscar_con_chat_id(chat_id)
    found_record = dataset.first(chat_id: chat_id)
    return nil if found_record.nil?

    load_object(found_record)
  end

  def buscar_con_email(email)
    found_record = dataset.first(email: email)
    return nil if found_record.nil?

    load_object(found_record)
  end

  protected

  def load_object(a_hash)
    Usuario.new(a_hash[:email], a_hash[:chat_id], a_hash[:id])
  end

  def changeset(usuario)
    {
      email: usuario.email,
      chat_id: usuario.chat_id
    }
  end
end
