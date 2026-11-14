class Serie
  attr_reader :titulo, :identificador, :anio, :genero, :temporadas

  def initialize(titulo:, identificador:, anio:, genero:, temporadas:)
    @titulo = titulo
    @identificador = identificador
    @anio = anio.to_i
    @genero = genero
    @temporadas = temporadas
  end
end
