class Rechazo
  attr_reader :posicion, :identificador, :motivo

  def initialize(posicion, identificador, motivo)
    @posicion = posicion
    @identificador = identificador
    @motivo = motivo
  end
end
