require_relative 'pelicula'
require_relative 'rechazo'
require_relative '../errores'

class ResultadoLote
  MAXIMO_PELICULAS = 100
  MENSAJE_LOTE_VACIO = 'El lote no puede estar vacío'.freeze
  MENSAJE_LOTE_DEMASIADO_GRANDE =
    "No se pueden dar de alta más de #{MAXIMO_PELICULAS} películas en un lote".freeze

  attr_reader :aceptadas, :rechazadas

  def initialize(datos, _repositorio_peliculas)
    @datos = datos
    @aceptadas = []
    @rechazadas = []
    validar_lote!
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

  private

  def validar_lote!
    raise LoteVacio, MENSAJE_LOTE_VACIO if @datos.empty?
    raise LoteDemasiadoGrande, MENSAJE_LOTE_DEMASIADO_GRANDE if @datos.size > MAXIMO_PELICULAS
  end

  def procesar
    @datos.each_with_index { |datos, posicion| procesar_pelicula(datos, posicion) }
  end

  def procesar_pelicula(datos, posicion)
    @aceptadas << Pelicula.desde_datos(datos)
  rescue PeliculaInvalida => e
    rechazar(posicion, datos.identificador, e.motivo)
  end

  def rechazar(posicion, identificador, motivo)
    @rechazadas << Rechazo.new(posicion, identificador, motivo)
  end
end
