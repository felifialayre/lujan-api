require_relative 'visualizacion'
require_relative '../calificaciones/pedido_de_calificacion'
require_relative '../errores'

class Visualizaciones
  def initialize(repositorio_visualizaciones, clientes, catalogo, notificador, proveedor_de_fecha)
    @repositorio_visualizaciones = repositorio_visualizaciones
    @clientes = clientes
    @catalogo = catalogo
    @notificador = notificador
    @proveedor_de_fecha = proveedor_de_fecha
  end

  def registrar(email, identificador)
    usuario = @clientes.con_mail(email)
    raise UsuarioNoRegistrado, 'El usuario no está registrado' if usuario.nil?

    visualizable = @catalogo.buscar_con_identificador(identificador)
    raise VisualizableInexistente, 'Visualizable inexistente' if visualizable.nil?

    ya_respondida = ya_respondio?(usuario, visualizable)
    visualizacion = Visualizacion.new(usuario, visualizable)
    @repositorio_visualizaciones.save(visualizacion)
    pedir_calificacion(visualizacion) unless ya_respondida
    visualizacion
  end

  def calificar(visualizacion_id, respuesta)
    visualizacion = @repositorio_visualizaciones.find(visualizacion_id)
    visualizacion.registrar_calificacion(respuesta, @proveedor_de_fecha.hoy)
    @repositorio_visualizaciones.save(visualizacion)
    visualizacion
  rescue ErrorDeCalificacion
    pedir_calificacion(visualizacion)
    raise
  end

  def calificacion_pendiente(chat_id)
    usuario = @clientes.cliente_con_chat_id(chat_id)
    return if usuario.nil?

    @repositorio_visualizaciones.pendientes_de(usuario).find do |visualizacion|
      !ya_respondio?(usuario, visualizacion.visualizable)
    end
  end

  def visualizacion_con_id(id)
    @repositorio_visualizaciones.find(id)
  rescue ObjectNotFound
    raise VisualizacionInexistente, 'Visualizacion inexistente'
  end

  def calificadas
    @repositorio_visualizaciones.calificadas
  end

  def de_cliente(email)
    usuario = @clientes.con_mail(email)
    return [] if usuario.nil?

    @repositorio_visualizaciones.de_usuario(usuario)
  end

  private

  def ya_respondio?(usuario, visualizable)
    @repositorio_visualizaciones.buscar_de(usuario, visualizable).any?(&:respondida?)
  end

  def pedir_calificacion(visualizacion)
    @notificador.pedir_calificacion(PedidoDeCalificacion.new(visualizacion))
  rescue ErrorAlNotificar
    nil
  end
end
