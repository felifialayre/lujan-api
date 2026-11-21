class CalificacionesDelCliente
  PORCENTAJE_MINIMO_DE_CAPITULOS = 30

  def initialize(visualizaciones, periodo)
    @visualizaciones = visualizaciones
    @periodo = periodo
  end

  def aportan_a?(contenido)
    del_periodo.any? && contenido.alcanzado_por?(self)
  end

  def promedio
    del_periodo.sum(&:calificacion).fdiv(del_periodo.size)
  end

  def alcanzan_pelicula?(_pelicula)
    true
  end

  def alcanzan_serie?(serie)
    capitulos_calificados * 100 >= serie.cantidad_de_capitulos * PORCENTAJE_MINIMO_DE_CAPITULOS
  end

  private

  def del_periodo
    @visualizaciones.select do |visualizacion|
      @periodo.incluye?(visualizacion.fecha_de_calificacion)
    end
  end

  def capitulos_calificados
    @visualizaciones.map { |visualizacion| visualizacion.visualizable.identificador }.uniq.size
  end
end
