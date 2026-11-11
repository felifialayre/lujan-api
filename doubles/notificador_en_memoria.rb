class NotificadorEnMemoria
  attr_reader :pedidos

  def initialize
    @pedidos = []
  end

  def pedir_calificacion(pedido)
    @pedidos << pedido
  end

  def ultimo_pedido
    @pedidos.last
  end
end
