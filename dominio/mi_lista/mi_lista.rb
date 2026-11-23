require_relative '../errores'

class MiLista
  attr_reader :cliente, :contenidos, :created_on, :updated_on
  attr_accessor :id

  def initialize(cliente, contenidos = [], id = nil)
    @cliente = cliente
    @contenidos = contenidos
    @id = id
  end

  def agregar(contenido, historial)
    raise ContenidoYaVisto if historial.vio?(contenido)
    raise ContenidoYaEnMiLista if incluye?(contenido)

    @contenidos << contenido
    contenido
  end

  private

  def incluye?(contenido)
    @contenidos.any? { |agregado| agregado.identificador == contenido.identificador }
  end
end
