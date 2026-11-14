class DatosDeSerie
  attr_reader :titulo, :identificador, :anio, :genero, :datos_de_temporadas

  def initialize(titulo, identificador, anio, genero, datos_de_temporadas)
    @titulo = titulo
    @identificador = identificador
    @anio = anio
    @genero = genero
    @datos_de_temporadas = datos_de_temporadas
  end
end
