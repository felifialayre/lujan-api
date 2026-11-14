class DatosDeCapitulo
  attr_reader :identificador, :titulo

  def initialize(identificador, titulo)
    @identificador = identificador
    @titulo = titulo
  end
end
