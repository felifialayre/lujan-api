class MiLista
  attr_reader :cliente, :contenidos

  def initialize(cliente)
    @cliente = cliente
    @contenidos = []
  end

  def agregar(contenido)
    @contenidos << contenido
    contenido
  end
end
