require_relative 'pelicula'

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

  private

  def procesar
    @datos.each { |datos| @aceptadas << Pelicula.desde_datos(datos) }
  end
end
