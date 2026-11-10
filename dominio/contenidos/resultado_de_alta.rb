class ResultadoDeAlta
  Rechazo = Struct.new(:posicion, :identificador, :motivo)

  attr_reader :registradas, :rechazadas

  def initialize
    @registradas = []
    @rechazadas = []
  end

  def aceptar(pelicula)
    @registradas << pelicula
  end

  def rechazar(posicion, identificador, motivo)
    @rechazadas << Rechazo.new(posicion, identificador, motivo)
  end

  def exitoso?
    @rechazadas.empty?
  end

  def parcial?
    @registradas.any? && @rechazadas.any?
  end

  def fallido?
    @registradas.empty?
  end
end
