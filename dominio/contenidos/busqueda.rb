class Busqueda
  def initialize(titulo)
    @titulo = normalizar(titulo)
  end

  def encuentra?(contenido)
    normalizar(contenido.titulo) == @titulo
  end

  private

  def normalizar(titulo)
    titulo.downcase
  end
end
