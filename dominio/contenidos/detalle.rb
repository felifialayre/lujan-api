class Detalle
  attr_reader :datos

  def initialize(contenido, datos)
    @contenido = contenido
    @datos = datos
  end

  def identificador
    @contenido.identificador
  end

  def titulo
    @contenido.titulo
  end

  def tipo
    @contenido.tipo
  end

  def genero
    @contenido.genero
  end
end
