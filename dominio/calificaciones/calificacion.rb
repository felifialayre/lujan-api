class Calificacion
  PENDIENTE = 'pendiente'.freeze
  CALIFICADA = 'calificada'.freeze

  def self.desde(puntaje, fecha)
    return Pendiente.new if puntaje.nil?

    Calificada.new(puntaje, fecha)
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
