class Temporada
  attr_reader :numero, :capitulos

  def initialize(numero, capitulos)
    @numero = numero
    @capitulos = capitulos
  end

  def cant_capitulos
    @capitulos.size
  end

  def identificadores_de_capitulos
    @capitulos.map(&:identificador)
  end
end
