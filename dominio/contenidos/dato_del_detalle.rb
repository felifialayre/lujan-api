class DatoDelDetalle
  MENSAJE_VALOR_OBLIGATORIO = 'El valor de un dato del detalle es obligatorio'.freeze

  attr_reader :nombre, :valor

  def initialize(nombre, valor)
    raise ArgumentError, MENSAJE_VALOR_OBLIGATORIO if valor.to_s.strip.empty?

    @nombre = nombre
    @valor = valor
  end
end
