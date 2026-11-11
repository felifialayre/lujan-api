require_relative '../dominio/calificaciones/notificador'

class NotificadorEnMemoria < Notificador
  attr_reader :pedidos

  def initialize
    super()
    @pedidos = []
  end

  def pedir_calificacion(pedido)
    @pedidos << pedido
  end

  def ultimo_pedido
    @pedidos.last
  end
end
