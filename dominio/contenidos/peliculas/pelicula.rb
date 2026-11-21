require_relative '../contenido_visualizable'
require_relative '../detalle'
require_relative '../../errores'

class Pelicula < ContenidoVisualizable
  ANIO_MINIMO = 1800
  ANIO_MAXIMO = Time.now.year

  attr_reader :titulo, :identificador, :anio, :genero
  attr_accessor :id, :created_on, :updated_on

  def self.desde_datos(datos)
    new(datos.titulo, datos.identificador, datos.anio, datos.genero)
  end

  def initialize(titulo, identificador, anio, genero, id = nil)
    super()
    validar_presencia(titulo, identificador, anio, genero)
    @titulo = titulo
    @identificador = identificador
    @anio = validar_anio(anio)
    @genero = genero
    @id = id
  end

  def cargada_el(fecha)
    @created_on = fecha
  end

  def fecha_de_novedad
    created_on
  end

  def tipo
    :pelicula
  end

  def detalle_con(informacion)
    Detalle.new(self, [informacion.director,
                       informacion.idioma_original,
                       informacion.duracion].compact)
  end

  def visualizables
    [self]
  end

  def incluye?(visualizable)
    identificador == visualizable.identificador
  end

  def alcanzado_por?(calificaciones)
    calificaciones.alcanzan_pelicula?(self)
  end

  private

  def validar_presencia(*campos)
    raise CamposFaltantes if campos.any? { |campo| campo.to_s.strip.empty? }
  end

  def validar_anio(anio)
    raise AnioInvalido unless anio.to_s.match?(/\A\d+\z/)

    anio_numerico = anio.to_i
    raise AnioInvalido if anio_numerico < ANIO_MINIMO
    raise AnioInvalido if anio_numerico > ANIO_MAXIMO

    anio_numerico
  end
end
