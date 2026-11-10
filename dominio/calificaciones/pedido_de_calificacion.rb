class PedidoDeCalificacion
  OPCIONES = ['1', '2', '3', '4', '5', 'No calificar'].freeze

  attr_reader :chat_id, :identificador, :titulo, :opciones

  def initialize(chat_id, identificador, titulo, opciones = OPCIONES)
    @chat_id = chat_id
    @identificador = identificador
    @titulo = titulo
    @opciones = opciones
  end
end
