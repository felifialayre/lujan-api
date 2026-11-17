require_relative 'calificacion'

class Pendiente < Calificacion
  def nombre
    PENDIENTE
  end

  def respondida?
    false
  end
end
