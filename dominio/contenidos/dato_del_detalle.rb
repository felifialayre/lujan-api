class DatoDelDetalle
  SIN_DATO = 'N/A'.freeze
  MENSAJE_VALOR_OBLIGATORIO = 'El valor de un dato del detalle es obligatorio'.freeze

  attr_reader :nombre, :valor

  def self.posible(nombre, valor)
    return nil if valor.to_s.strip.empty? || valor == SIN_DATO

    new(nombre, valor)
  end

  def initialize(nombre, valor)
    raise ArgumentError, MENSAJE_VALOR_OBLIGATORIO if valor.to_s.strip.empty?

    @nombre = nombre
    @valor = valor
  end
end
