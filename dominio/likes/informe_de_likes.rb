require_relative 'registro_de_likes'
require_relative '../errores'

class InformeDeLikes
  attr_reader :registros

  def initialize(periodo, contenidos, calificadas)
    @periodo = periodo
    @registros = contenidos.filter_map { |contenido| registro_de(contenido, calificadas) }
  end

  def desde
    @periodo.desde
  end

  def hasta
    @periodo.hasta
  end

  private

  def registro_de(contenido, calificadas)
    RegistroDeLikes.new(contenido, del_contenido(contenido, calificadas), @periodo)
  rescue RegistroDeLikesVacio
    nil
  end

  def del_contenido(contenido, calificadas)
    calificadas.select { |visualizacion| contenido.incluye?(visualizacion.visualizable) }
  end
end
