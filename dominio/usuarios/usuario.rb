require_relative '../errores'

class Usuario
  attr_reader :chat_id, :email, :updated_on, :created_on
  attr_accessor :id

  MENSAJE_MAIL_INVALIDO = "El mail debe tener formato 'usuario@dominio.com'".freeze
  MENSAJE_MAIL_OBLIGATORIO = 'El email es obligatorio'.freeze
  MENSAJE_CHAT_ID_OBLIGATORIO = 'El chat_id es obligatorio'.freeze
  FORMATO_MAIL = /\A[^\s@]+@[^\s@]+\.[^\s@]+\z/

  def initialize(email, chat_id, id = nil)
    @email = validar_email(email)
    @chat_id = validar_chat_id(chat_id)
    @id = id
  end

  private

  def validar_email(email)
    raise ArgumentError, MENSAJE_MAIL_OBLIGATORIO if email.to_s.strip.empty?

    email = email.to_s.strip
    raise EmailInvalido, MENSAJE_MAIL_INVALIDO unless email.match?(FORMATO_MAIL)

    email.downcase
  end

  def validar_chat_id(chat_id)
    raise ArgumentError, MENSAJE_CHAT_ID_OBLIGATORIO if chat_id.nil?

    chat_id
  end
end
