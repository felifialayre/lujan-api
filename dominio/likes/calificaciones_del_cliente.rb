class CalificacionesDelCliente
  PORCENTAJE_MINIMO_DE_CAPITULOS = 30

  def initialize(visualizaciones, semana)
    @visualizaciones = visualizaciones
    @semana = semana
  end

  def aportan_a?(contenido)
    de_la_semana.any? && contenido.alcanzado_por?(self)
  end

  def promedio
    de_la_semana.sum(&:calificacion).fdiv(de_la_semana.size)
  end

  def alcanzan_pelicula?(_pelicula)
    true
  end

  def alcanzan_serie?(serie)
    @visualizaciones.size * 100 >= serie.cantidad_de_capitulos * PORCENTAJE_MINIMO_DE_CAPITULOS
  end

  private

  def de_la_semana
    @visualizaciones.select do |visualizacion|
      @semana.incluye?(visualizacion.fecha_de_calificacion)
    end
  end
end
