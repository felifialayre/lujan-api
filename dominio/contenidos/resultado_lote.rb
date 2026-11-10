require_relative 'pelicula'
require_relative 'rechazo'
require_relative '../errores'

class ResultadoLote
  attr_reader :aceptadas, :rechazadas

  def initialize(datos, _repositorio_peliculas)
    @datos = datos
    @aceptadas = []
    @rechazadas = []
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
