class HistorialDeVisualizaciones
  def initialize(visualizaciones)
    @identificadores_vistos = visualizaciones.map(&:identificador_del_visualizable)
  end

  def vio?(contenido)
    contenido.visualizables.all? do |visualizable|
      @identificadores_vistos.include?(visualizable.identificador)
    end
  end
end
