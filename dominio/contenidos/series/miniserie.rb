require_relative '../contenido_con_temporadas'
require_relative 'temporada'

class Miniserie < ContenidoConTemporadas
  TEMPORADA_UNICA = 1

  def initialize(titulo, identificador, anio, genero, capitulos)
    super(titulo, identificador, anio, genero, [Temporada.new(TEMPORADA_UNICA, capitulos)])
  end
end
