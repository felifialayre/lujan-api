class DatosDeTemporada
  attr_reader :numero, :datos_de_capitulos

  def initialize(numero, datos_de_capitulos)
    @numero = numero
    @datos_de_capitulos = datos_de_capitulos
  end
end
