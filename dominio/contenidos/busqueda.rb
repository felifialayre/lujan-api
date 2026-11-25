require_relative '../errores'

class Busqueda
  MARCAS_DIACRITICAS = /\p{Mn}/

  def initialize(titulo)
    validar_presencia(titulo)
    @titulo = normalizar(titulo)
  end

  def encuentra?(contenido)
    normalizar(contenido.titulo).include?(@titulo)
  end

  private

  def validar_presencia(titulo)
    raise TituloDeBusquedaFaltante if titulo.to_s.strip.empty?
  end

  def normalizar(titulo)
    titulo.unicode_normalize(:nfd).gsub(MARCAS_DIACRITICAS, '').downcase
  end
end
