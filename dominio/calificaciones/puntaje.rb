class Puntaje
  attr_reader :valor

  def initialize(valor)
    @valor = valor
  end

  def etiqueta
    valor.to_s
  end
end
