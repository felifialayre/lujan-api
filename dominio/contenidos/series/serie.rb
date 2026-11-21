require_relative 'temporada'
require_relative '../../errores'
require_relative '../detalle'

class Serie
  MAXIMO_CAPITULOS_MINISERIE = 8

  attr_reader :titulo, :identificador, :anio, :genero, :temporadas
  attr_accessor :id, :created_on, :updated_on

  def self.desde_datos(datos)
    temporadas = datos.datos_de_temporadas.map do |datos_temporada|
      Temporada.desde_datos(datos_temporada)
    end
    new(datos.titulo, datos.identificador, datos.anio, datos.genero, temporadas)
  end

  def initialize(titulo, identificador, anio, genero, temporadas)
    validar_presencia(titulo, identificador, anio, genero)
    validar_temporadas(temporadas)
    validar_capitulos(temporadas)
    @titulo = titulo
    @identificador = identificador
    @anio = anio.to_i
    @genero = genero
    @temporadas = temporadas
  end

  def cargada_el(fecha)
    @created_on = fecha
    capitulos.each { |capitulo| capitulo.cargado_el(fecha) }
  end

  def agregar_capitulo(numero_temporada, capitulo)
    raise CapituloRepetido if capitulos.any? { |uno| uno.identificador == capitulo.identificador }

    temporada = temporadas.find { |una_temporada| una_temporada.numero == numero_temporada }
    if temporada.nil?
      temporada = Temporada.new(numero_temporada, [])
      temporadas << temporada
    end
    temporada.agregar_capitulo(capitulo)
  end

  def capitulos
    temporadas.flat_map(&:capitulos)
  end

  def cantidad_de_capitulos
    temporadas.sum(&:cant_capitulos)
  end

  def fecha_de_novedad
    # compact para que si hay fechas en nil (recién creados)
    # no rompa comparando con dates con nil
    ([created_on] + capitulos.map(&:created_on)).compact.max
  end

  def miniserie?
    temporadas.size == 1 && cantidad_de_capitulos <= MAXIMO_CAPITULOS_MINISERIE
  end

  def tipo
    miniserie? ? :miniserie : :serie
  end

  def detalle_con(informacion)
    Detalle.new(self, [informacion.director,
                       informacion.idioma_original,
                       informacion.temporadas,
                       informacion.episodios].compact)
  end

  def visualizables
    capitulos
  end

  def incluye?(visualizable)
    capitulos.any? { |capitulo| capitulo.identificador == visualizable.identificador }
  end

  def alcanzado_por?(calificaciones)
    calificaciones.alcanzan_serie?(self)
  end

  private

  def validar_presencia(*campos)
    raise CamposFaltantes if campos.any? { |campo| campo.to_s.strip.empty? }
  end

  def validar_temporadas(temporadas)
    numeros = temporadas.map(&:numero)
    raise TemporadaRepetida if numeros.uniq.size != numeros.size
  end

  def validar_capitulos(temporadas)
    identificadores = temporadas.flat_map(&:capitulos).map(&:identificador)
    raise CapituloRepetido if identificadores.uniq.size != identificadores.size
  end
end
