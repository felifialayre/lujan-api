require_relative '../errores'
require_relative 'busqueda'
require_relative 'peliculas/peliculas'
require_relative 'peliculas/resultado_lote'
require_relative 'series/series'
require_relative 'series/serie'
require_relative 'series/miniserie'
require_relative 'series/capitulo'

class Catalogo
  def self.desde_repositorios(repositorio_peliculas, repositorio_series, proveedor_de_fecha)
    new(Peliculas.new(repositorio_peliculas), Series.new(repositorio_series), proveedor_de_fecha)
  end

  def initialize(peliculas, series, proveedor_de_fecha)
    @peliculas = peliculas
    @series = series
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def registrar_lote_peliculas(datos)
    resultado = ResultadoLote.new(datos, self)
    hoy = @proveedor_de_fecha.hoy
    resultado.aceptadas.each { |pelicula| pelicula.cargada_el(hoy) }
    @peliculas.guardar_todas(resultado.aceptadas)
    resultado
  end

  def registrar_serie(datos)
    registrar(Serie.desde_datos(datos))
  end

  def registrar_miniserie(datos)
    registrar(Miniserie.desde_datos(datos))
  end

  def serie_con_identificador(identificador)
    serie = @series.serie_con_identificador(identificador)
    raise SerieInexistente if serie.nil? || serie.miniserie?

    serie
  end

  def miniserie_con_identificador(identificador)
    serie = @series.serie_con_identificador(identificador)
    raise MiniserieInexistente if serie.nil? || !serie.miniserie?

    serie
  end

  def pelicula_con_identificador(identificador)
    @peliculas.pelicula_con_identificador(identificador)
  end

  def contenido_con_identificador(identificador)
    @peliculas.pelicula_con_identificador(identificador) ||
      @series.serie_con_identificador(identificador) ||
      raise(ContenidoInexistente)
  end

  def buscar_visualizable_con_identificador(identificador)
    @peliculas.pelicula_con_identificador(identificador) ||
      @series.capitulo_con_identificador(identificador)
  end

  def identificador_en_uso?(identificador)
    !buscar_visualizable_con_identificador(identificador).nil?
  end

  def validar_disponibilidad_de(capitulos)
    capitulos.each do |capitulo|
      raise CapituloRepetido if identificador_en_uso?(capitulo.identificador)
    end
  end

  def todas_las_peliculas
    @peliculas.todas
  end

  def todas_las_series
    @series.solo_series
  end

  def todas_las_miniseries
    @series.solo_miniseries
  end

  def todos_los_contenidos
    todas_las_peliculas + @series.todas
  end

  def contenidos_con_titulo(titulo)
    busqueda = Busqueda.new(titulo)
    todos_los_contenidos.select { |contenido| busqueda.encuentra?(contenido) }
  end

  def agregar_capitulo_a_serie(identificador_serie, numero_temporada, datos_de_capitulo)
    serie = serie_con_identificador(identificador_serie)
    agregar_capitulo_a(serie, datos_de_capitulo) do |capitulo|
      serie.agregar_capitulo_en_temporada(numero_temporada, capitulo)
    end
  end

  def agregar_capitulo_a_miniserie(identificador_miniserie, datos_de_capitulo)
    miniserie = miniserie_con_identificador(identificador_miniserie)
    agregar_capitulo_a(miniserie, datos_de_capitulo) do |capitulo|
      miniserie.agregar_capitulo(capitulo)
    end
  end

  private

  def agregar_capitulo_a(contenido, datos_de_capitulo)
    capitulo = capitulo_disponible(datos_de_capitulo)
    yield capitulo
    @series.guardar(contenido)
    capitulo
  end

  def registrar(contenido)
    existente = @series.serie_con_identificador(contenido.identificador)
    raise IdentificadorExistente unless existente.nil?

    validar_disponibilidad_de(contenido.capitulos)
    contenido.cargada_el(@proveedor_de_fecha.hoy)
    @series.guardar(contenido)
    contenido
  end

  def capitulo_disponible(datos_de_capitulo)
    capitulo = Capitulo.desde_datos(datos_de_capitulo)
    validar_disponibilidad_de([capitulo])
    capitulo.cargado_el(@proveedor_de_fecha.hoy)
    capitulo
  end
end
