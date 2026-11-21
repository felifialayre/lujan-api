class Detalles
  def initialize(catalogo, proveedor_de_detalles)
    @catalogo = catalogo
    @proveedor_de_detalles = proveedor_de_detalles
  end

  def de_contenido(identificador)
    contenido = @catalogo.contenido_con_identificador(identificador)
    contenido.detalle_con(@proveedor_de_detalles.informacion_de(contenido.titulo))
  end
end
