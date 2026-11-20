class Calificacion
  PENDIENTE = 'pendiente'.freeze
  CALIFICADA = 'calificada'.freeze

  def self.desde(nombre, puntaje, fecha)
    case nombre
    when CALIFICADA then Calificada.new(puntaje, fecha)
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
