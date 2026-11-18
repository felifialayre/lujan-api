class CalificacionesDelCliente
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

  def alcanzan_serie?(_serie)
    false
  end

  private

  def de_la_semana
    @visualizaciones.select do |visualizacion|
      @semana.incluye?(visualizacion.fecha_de_calificacion)
    end
  end
end
