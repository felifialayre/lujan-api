require 'sequel'

class ServicioNoDisponible < StandardError
  MENSAJE = 'Servicio no disponible'.freeze

  def initialize(mensaje = MENSAJE)
    super
  end
end

class EstadoDeLaBase
  def initialize(base)
    @base = base
  end

  def verificar_disponibilidad
    @base.get(1)
  rescue Sequel::DatabaseError
    raise ServicioNoDisponible
  end
end
