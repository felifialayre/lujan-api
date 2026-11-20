require 'sequel'

class EstadoDeLaBase
  def initialize(base)
    @base = base
  end

  def verificar_disponibilidad
    @base.get(1)
  end
end
