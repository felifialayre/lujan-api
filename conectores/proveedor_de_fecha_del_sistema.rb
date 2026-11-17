require 'date'
require_relative '../dominio/tiempo/proveedor_de_fecha'

class ProveedorDeFechaDelSistema < ProveedorDeFecha
  def hoy
    Date.today
  end
end
