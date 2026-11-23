class MiLista
  attr_reader :cliente, :contenidos

  def initialize(cliente, contenidos = [])
    @cliente = cliente
    @contenidos = contenidos
  end

  def agregar(contenido)
    @contenidos << contenido
    contenido
  end
end
