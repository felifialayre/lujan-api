require_relative '../errores'
require_relative 'peliculas/peliculas'
require_relative 'peliculas/resultado_lote'
require_relative 'series/series'
require_relative 'series/serie'
require_relative 'series/capitulo'

class Catalogo
  def self.desde_repositorios(repositorio_peliculas, repositorio_series)
    new(Peliculas.new(repositorio_peliculas), Series.new(repositorio_series))
  end

  def initialize(peliculas, series)
    @peliculas = peliculas
    @series = series
  end

  def registrar_lote_peliculas(datos)
    resultado = ResultadoLote.new(datos, self)
    @peliculas.guardar_todas(resultado.aceptadas)
    resultado
  end

  def registrar_serie(datos)
    serie = Serie.desde_datos(datos)
    raise IdentificadorExistente unless @series.serie_con_identificador(serie.identificador).nil?

    validar_capitulos_disponibles(serie.identificadores_de_capitulos)
    @series.guardar(serie)
    serie
  end

  def agregar_capitulo(identificador_serie, numero_temporada, datos_de_capitulo)
    serie = serie_con_identificador(identificador_serie)
    capitulo = Capitulo.desde_datos(datos_de_capitulo)
    serie.agregar_capitulo(numero_temporada, capitulo)
    validar_capitulos_disponibles([capitulo.identificador])
    @series.guardar(serie)
    capitulo
  end

  def serie_con_identificador(identificador)
    @series.serie_con_identificador(identificador) || raise(SerieInexistente)
  end

  def pelicula_con_identificador(identificador)
    @peliculas.pelicula_con_identificador(identificador)
  end

  def buscar_con_identificador(identificador)
    @peliculas.pelicula_con_identificador(identificador) ||
      @series.capitulo_con_identificador(identificador)
  end

  def identificador_en_uso?(identificador)
    !buscar_con_identificador(identificador).nil?
  end

  def validar_capitulos_disponibles(identificadores)
    identificadores.each do |identificador|
      raise CapituloRepetido if identificador_en_uso?(identificador)
    end
  end

  def todas_las_peliculas
    @peliculas.todas
  end

  def todas_las_series
    @series.todas
  end
end
