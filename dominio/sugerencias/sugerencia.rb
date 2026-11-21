class Sugerencia
  attr_reader :contenidos

  def initialize(historial)
    @historial = historial
    @contenidos = []
  end

  def elegir_de(candidatos)
    @contenidos.concat(candidatos.first(1))
  end
end
