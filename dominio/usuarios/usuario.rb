require_relative '../errores'

class Usuario
  attr_reader :chat_id, :email, :updated_on, :created_on
  attr_accessor :id

  MENSAJE_MAIL_INVALIDO = "El mail debe tener formato 'usuario@dominio.com'".freeze
  FORMATO_MAIL = /\A[^\s@]+@[^\s@]+\.[^\s@]+\z/

  def initialize(email, chat_id, id = nil)
    raise ArgumentError, 'El email es obligatorio' if email.nil? || email.to_s.strip.empty?

    email = email.to_s.strip
    raise EmailInvalido, MENSAJE_MAIL_INVALIDO unless email.match?(FORMATO_MAIL)

    @email = email.downcase
    @id = id
    @chat_id = chat_id
  end
end
