class CalificacionesDelCliente
  def initialize(visualizaciones, semana)
    @visualizaciones = visualizaciones
    @semana = semana
  end

  def aportan_a?(_contenido)
    de_la_semana.any?
  end

  def promedio
    de_la_semana.sum(&:calificacion).fdiv(de_la_semana.size)
  end

  private

  def de_la_semana
    @visualizaciones.select do |visualizacion|
      @semana.incluye?(visualizacion.fecha_de_calificacion)
    end
  end
end
