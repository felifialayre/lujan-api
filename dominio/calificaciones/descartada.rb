require_relative 'calificacion'

class Descartada < Calificacion
  def nombre
    DESCARTADA
  end

  def respondida?
    true
  end
end
