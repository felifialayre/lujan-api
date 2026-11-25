class Series
  def initialize(repositorio_series)
    @repositorio_series = repositorio_series
  end

  def guardar(serie)
    @repositorio_series.save(serie)
  end

  def serie_con_identificador(identificador)
    @repositorio_series.buscar_con_identificador(identificador)
  end

  def capitulo_con_identificador(identificador)
    @repositorio_series.buscar_capitulo_con_identificador(identificador)
  end

  def todas
    @repositorio_series.all
  end

  def solo_series
    todas.reject(&:miniserie?)
  end

  def solo_miniseries
    todas.select(&:miniserie?)
  end
end
