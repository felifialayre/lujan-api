require_relative '../errores'
require_relative '../tiempo/semana'

class Novedades
  def initialize(catalogo, clientes, proveedor_de_fecha)
    @catalogo = catalogo
    @clientes = clientes
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def recientes(chat_id)
    validar_cliente(chat_id)
    contenidos = todos_los_contenidos
    de_la_semana = de_la_semana(contenidos)
    return de_la_semana unless de_la_semana.empty?

    contenidos.max_by(1, &:fecha_de_novedad)
  end

  private

  def validar_cliente(chat_id)
    return unless @clientes.cliente_con_chat_id(chat_id).nil?

    raise UsuarioNoRegistrado, 'El usuario no está registrado'
  end

  def todos_los_contenidos
    @catalogo.todas_las_peliculas + @catalogo.todas_las_series
  end

  def de_la_semana(contenidos)
    semana = Semana.terminada_el(@proveedor_de_fecha.hoy)
    contenidos.select { |contenido| semana.incluye?(contenido.fecha_de_novedad) }
  end
end
