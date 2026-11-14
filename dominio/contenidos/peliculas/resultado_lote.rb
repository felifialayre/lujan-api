require_relative 'pelicula'
require_relative 'rechazo'
require_relative '../../errores'

class ResultadoLote
  MAXIMO_PELICULAS = 100
  MENSAJE_LOTE_VACIO = 'El lote no puede estar vacío'.freeze
  MENSAJE_LOTE_DEMASIADO_GRANDE =
    "No se pueden dar de alta más de #{MAXIMO_PELICULAS} películas en un lote".freeze
  MOTIVO_IDENTIFICADOR_EXISTENTE = 'identificador_existente'.freeze
  MOTIVO_IDENTIFICADOR_REPETIDO = 'identificador_repetido'.freeze

  attr_reader :aceptadas, :rechazadas

  def initialize(datos, repositorio_peliculas)
    @datos = datos
    @repositorio_peliculas = repositorio_peliculas
    @aceptadas = []
    @rechazadas = []
    validar_lote!
    @identificadores_repetidos = identificadores_repetidos
    procesar
  end

  def exitoso?
    @rechazadas.empty?
  end

  def parcial?
    @aceptadas.any? && @rechazadas.any?
  end

  def fallido?
    @aceptadas.empty?
  end

  def conflicto?
    fallido? && @rechazadas.all? { |rechazo| rechazo.motivo == MOTIVO_IDENTIFICADOR_EXISTENTE }
  end

  private

  def validar_lote!
    raise LoteVacio, MENSAJE_LOTE_VACIO if @datos.empty?
    raise LoteDemasiadoGrande, MENSAJE_LOTE_DEMASIADO_GRANDE if @datos.size > MAXIMO_PELICULAS
  end

  def procesar
    @datos.each_with_index { |datos, posicion| procesar_pelicula(datos, posicion) }
  end

  def procesar_pelicula(datos, posicion)
    pelicula = Pelicula.desde_datos(datos)
    if @identificadores_repetidos.include?(datos.identificador)
      return rechazar(posicion, datos.identificador, MOTIVO_IDENTIFICADOR_REPETIDO)
    end
    if existente?(datos.identificador)
      return rechazar(posicion, datos.identificador, MOTIVO_IDENTIFICADOR_EXISTENTE)
    end

    @aceptadas << pelicula
  rescue ContenidoInvalido => e
    rechazar(posicion, datos.identificador, e.motivo)
  end

  def identificadores_repetidos
    identificadores = @datos.map(&:identificador).reject { |id| id.to_s.strip.empty? }
    identificadores.tally.select { |_identificador, cantidad| cantidad > 1 }.keys
  end

  def existente?(identificador)
    !@repositorio_peliculas.buscar_con_identificador(identificador).nil?
  end

  def rechazar(posicion, identificador, motivo)
    @rechazadas << Rechazo.new(posicion, identificador, motivo)
  end
end
