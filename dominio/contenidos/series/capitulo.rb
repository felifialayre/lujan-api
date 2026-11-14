require_relative '../../errores'

class Capitulo
  attr_reader :identificador

  def initialize(identificador)
    raise CamposFaltantes if identificador.to_s.strip.empty?

    @identificador = identificador
  end
end
