require_relative '../errores'

class CatalogoDeVisualizables
  def initialize(repositorio_peliculas, repositorio_series)
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_series = repositorio_series
  end

  def buscar_con_identificador(identificador)
    @repositorio_peliculas.buscar_con_identificador(identificador) ||
      @repositorio_series.buscar_capitulo_con_identificador(identificador)
  end

  def identificador_en_uso?(identificador)
    !buscar_con_identificador(identificador).nil?
  end

  def validar_capitulos_disponibles(identificadores)
    identificadores.each do |identificador|
      raise CapituloRepetido if identificador_en_uso?(identificador)
    end
  end
end
