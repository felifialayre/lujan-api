class Busqueda
  MARCAS_DIACRITICAS = /\p{Mn}/

  def initialize(titulo)
    @titulo = normalizar(titulo)
  end

  def encuentra?(contenido)
    normalizar(contenido.titulo).include?(@titulo)
  end

  private

  def normalizar(titulo)
    titulo.unicode_normalize(:nfd).gsub(MARCAS_DIACRITICAS, '').downcase
  end
end
