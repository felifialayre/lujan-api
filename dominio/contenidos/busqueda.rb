class Busqueda
  def initialize(titulo)
    @titulo = titulo
  end

  def encuentra?(contenido)
    contenido.titulo == @titulo
  end
end
