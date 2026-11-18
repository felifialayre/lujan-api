require_relative 'registro_de_likes'

class InformeDeLikes
  attr_reader :registros

  def initialize(semana, contenidos, calificadas)
    @semana = semana
    @registros = contenidos.map { |contenido| RegistroDeLikes.new(contenido, calificadas) }
  end

  def desde
    @semana.desde
  end

  def hasta
    @semana.hasta
  end
end
