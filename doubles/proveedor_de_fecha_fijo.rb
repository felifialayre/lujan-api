require_relative '../dominio/tiempo/proveedor_de_fecha'

class ProveedorDeFechaFijo < ProveedorDeFecha
  attr_accessor :hoy

  def initialize(hoy)
    super()
    @hoy = hoy
  end
end
