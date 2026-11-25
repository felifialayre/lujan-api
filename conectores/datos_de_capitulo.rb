class DatosDeCapitulo
  attr_reader :identificador, :titulo

  def self.desde_hash(datos)
    new(datos[:id_visualizable], datos[:titulo])
  end

  def initialize(identificador, titulo)
    @identificador = identificador
    @titulo = titulo
  end
end
