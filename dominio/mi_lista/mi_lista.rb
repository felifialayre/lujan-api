class MiLista
  attr_reader :cliente, :contenidos, :created_on, :updated_on
  attr_accessor :id

  def initialize(cliente, contenidos = [])
    @cliente = cliente
    @contenidos = contenidos
  end

  def agregar(contenido)
    @contenidos << contenido
    contenido
  end
end
