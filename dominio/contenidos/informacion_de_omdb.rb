require_relative 'dato_del_detalle'

class InformacionDeOmdb
  def self.vacia
    new(nil, nil, nil, nil, nil)
  end

  def initialize(director, idioma_original, duracion, temporadas, episodios)
    @director = director
    @idioma_original = idioma_original
    @duracion = duracion
    @temporadas = temporadas
    @episodios = episodios
  end

  # -- Películas --

  def director
    DatoDelDetalle.posible('director', @director)
  end

  def idioma_original
    DatoDelDetalle.posible('idioma_original', @idioma_original)
  end

  def duracion
    DatoDelDetalle.posible('duracion', @duracion)
  end

  # -- Series --

  def temporadas
    DatoDelDetalle.posible('temporadas', @temporadas)
  end

  def episodios
    DatoDelDetalle.posible('episodios', @episodios)
  end
end
