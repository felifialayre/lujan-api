class Rechazo
  SIN_IDENTIFICADOR = 'sin_identificador'.freeze

  attr_reader :posicion, :identificador, :motivo

  def initialize(posicion, identificador, motivo)
    @posicion = posicion
    @identificador = identificador_o_error(identificador)
    @motivo = motivo
  end

  private

  def identificador_o_error(identificador)
    return SIN_IDENTIFICADOR if identificador.to_s.strip.empty?

    identificador
  end
end
