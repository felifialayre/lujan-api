require_relative '../dominio/contenidos/proveedor_de_detalles'
require_relative '../dominio/contenidos/informacion_de_omdb'

class ProveedorDeDetallesEnMemoria < ProveedorDeDetalles
  def initialize
    super()
    @informacion_por_titulo = {}
    @caido = false
  end

  def informacion_para(titulo, informacion)
    @informacion_por_titulo[titulo] = informacion
  end

  def caerse
    # para simular que OMDB no responde/no tiene info
    @caido = true
  end

  def informacion_de(titulo)
    return InformacionDeOmdb.vacia if @caido

    @informacion_por_titulo.fetch(titulo, InformacionDeOmdb.vacia)
  end
end
