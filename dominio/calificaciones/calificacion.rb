class Calificacion
  PENDIENTE = 'pendiente'.freeze
  CALIFICADA = 'calificada'.freeze
  DESCARTADA = 'descartada'.freeze
  SIN_CALIFICAR = 'no'.freeze

  def self.desde_respuesta(respuesta, fecha)
    return Descartada.new if respuesta == SIN_CALIFICAR

    Calificada.new(respuesta, fecha)
  end

  def self.desde(nombre, puntaje, fecha)
    case nombre
    when CALIFICADA then Calificada.new(puntaje, fecha)
    when DESCARTADA then Descartada.new
    else Pendiente.new
    end
  end

  def nombre
    raise 'Subclass must implement'
  end

  def respondida?
    raise 'Subclass must implement'
  end

  def puntaje
    nil
  end

  def fecha
    nil
  end
end
