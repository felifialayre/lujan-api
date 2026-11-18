class RegistroDeLikes
  NOTA_MINIMA_DE_LIKE = 4

  attr_reader :contenido, :likes, :dislikes, :neutrales

  def initialize(contenido, visualizaciones)
    @contenido = contenido
    @likes = visualizaciones.count do |visualizacion|
      visualizacion.calificacion >= NOTA_MINIMA_DE_LIKE
    end
    @dislikes = 0
    @neutrales = 0
  end
end
