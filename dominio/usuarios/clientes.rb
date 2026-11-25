require_relative 'usuario'
require_relative '../errores'

class Clientes
  def initialize(repositorio_usuarios)
    @repositorio_usuarios = repositorio_usuarios
  end

  def registrar(email, chat_id)
    usuario = Usuario.new(email, chat_id)
    raise ChatIdYaRegistrado if cliente_con_chat_id(chat_id)

    @repositorio_usuarios.save(usuario)
    usuario
  end

  def cliente_con_chat_id(chat_id)
    @repositorio_usuarios.buscar_con_chat_id(chat_id)
  end

  def con_mail(mail)
    @repositorio_usuarios.buscar_con_email(mail.to_s.strip.downcase)
  end

  def registrado_con_chat_id(chat_id)
    cliente_con_chat_id(chat_id) || raise(UsuarioNoRegistrado)
  end

  def registrado_con_mail(mail)
    con_mail(mail) || raise(UsuarioNoRegistrado)
  end

  def todos
    @repositorio_usuarios.all
  end
end
