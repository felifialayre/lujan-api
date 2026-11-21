class Sugerencia
  CANTIDAD = 3

  attr_reader :contenidos

  def initialize(historial)
    @historial = historial
    @contenidos = []
  end

  def elegir_de(candidatos)
    agregar(candidatos, 1)
  end

  def completar_con(candidatos)
    agregar(candidatos, CANTIDAD - @contenidos.size)
  end

  private

  def agregar(candidatos, cantidad)
    @contenidos.concat(candidatos.select { |candidato| elegible?(candidato) }.first(cantidad))
  end

  def elegible?(contenido)
    !elegido?(contenido) && !@historial.vio?(contenido)
  end

  def elegido?(contenido)
    @contenidos.any? { |elegido| elegido.identificador == contenido.identificador }
  end
end
