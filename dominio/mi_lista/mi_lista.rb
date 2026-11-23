class MiLista
  attr_reader :cliente, :contenidos, :created_on, :updated_on
  attr_accessor :id

  def initialize(cliente, contenidos = [], id = nil)
    @cliente = cliente
    @contenidos = contenidos
    @id = id
  end

  def agregar(contenido)
    @contenidos << contenido
    contenido
  end
end
