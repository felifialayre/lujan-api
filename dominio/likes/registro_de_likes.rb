require_relative '../errores'

class RegistroDeLikes
  NOTA_MINIMA_DE_LIKE = 4
  NOTA_MINIMA_DE_NEUTRAL = 3

  attr_reader :contenido, :likes, :dislikes, :neutrales

  def initialize(contenido, visualizaciones, semana)
    @contenido = contenido
    @likes = 0
    @dislikes = 0
    @neutrales = 0
    de_la_semana(visualizaciones, semana).each do |visualizacion|
      contar(visualizacion.calificacion)
    end
    raise RegistroDeLikesVacio if (likes + dislikes + neutrales).zero?
  end

  private

  def de_la_semana(visualizaciones, semana)
    visualizaciones.select { |visualizacion| semana.incluye?(visualizacion.fecha_de_calificacion) }
  end

  def contar(nota)
    if nota >= NOTA_MINIMA_DE_LIKE
      @likes += 1
    elsif nota >= NOTA_MINIMA_DE_NEUTRAL
      @neutrales += 1
    else
      @dislikes += 1
    end
  end
end
