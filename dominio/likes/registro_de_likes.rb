require_relative 'calificaciones_del_cliente'
require_relative '../errores'

class RegistroDeLikes
  NOTA_MINIMA_DE_LIKE = 4
  NOTA_MINIMA_DE_NEUTRAL = 3

  attr_reader :contenido, :likes, :dislikes, :neutrales

  def initialize(contenido, visualizaciones, periodo)
    @contenido = contenido
    @likes = 0
    @dislikes = 0
    @neutrales = 0
    por_cliente(visualizaciones).each do |del_cliente|
      considerar(CalificacionesDelCliente.new(del_cliente, periodo))
    end
    raise RegistroDeLikesVacio if (likes + dislikes + neutrales).zero?
  end

  def identificador_de_contenido
    contenido.identificador
  end

  private

  def por_cliente(visualizaciones)
    visualizaciones.group_by(&:id_del_usuario).values
  end

  def considerar(calificaciones)
    contar(calificaciones.promedio) if calificaciones.aportan_a?(contenido)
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
