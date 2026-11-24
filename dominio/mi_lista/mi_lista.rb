require_relative '../errores'

class MiLista
  attr_reader :cliente, :contenidos, :updated_on
  attr_accessor :id, :created_on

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

  def sacar(identificador)
    @contenidos.reject! { |agregado| agregado.identificador == identificador }
  end

  private

  def incluye?(contenido)
    @contenidos.any? { |agregado| agregado.identificador == contenido.identificador }
  end
end
