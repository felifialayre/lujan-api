class Sistema
  def initialize(repositorio_usuarios)
    @repositorio_usuarios = repositorio_usuarios
  end

  def crear_usuario(email, chat_id)
    raise ArgumentError, 'El chat_id es obligatorio' if chat_id.nil?

    usuario = Usuario.new(email, chat_id)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def buscar_usuario_por_chat_id(chat_id)
    @repositorio_usuarios.buscar_con_chat_id(chat_id)
  end

  def usuarios
    @repositorio_usuarios.all
  end
end
