class HistorialDeVisualizaciones
  def initialize(visualizaciones)
    @identificadores_vistos = visualizaciones.map do |visualizacion|
      visualizacion.visualizable.identificador
    end
  end

  def vio?(contenido)
    contenido.visualizables.all? do |visualizable|
      @identificadores_vistos.include?(visualizable.identificador)
    end
  end
end
