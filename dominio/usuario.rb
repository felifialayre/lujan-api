class Usuario
  attr_reader :chat_id, :email, :updated_on, :created_on
  attr_accessor :id

  def initialize(email, chat_id, id = nil)
    raise ArgumentError, 'El email es obligatorio' if email.nil? || email.to_s.strip.empty?

    @email = email
    @id = id
    @chat_id = chat_id
  end
end
