require_relative 'contenidos/catalogo'
require_relative 'errores'
require_relative 'usuarios/clientes'
require_relative 'visualizaciones/visualizacion'
require_relative 'calificaciones/pedido_de_calificacion'

class Sistema
  def initialize(repositorio_usuarios, repositorio_peliculas, repositorio_series,
                 repositorio_visualizaciones, notificador)
    @clientes = Clientes.new(repositorio_usuarios)
    @repositorio_visualizaciones = repositorio_visualizaciones
    @notificador = notificador
    @catalogo = Catalogo.desde_repositorios(repositorio_peliculas, repositorio_series)
  end

  def crear_usuario(email, chat_id)
    @clientes.registrar(email, chat_id)
  end

  def registrar_lote_peliculas(datos)
    @catalogo.registrar_lote_peliculas(datos)
  end

  def registrar_serie(datos)
    @catalogo.registrar_serie(datos)
  end

  def agregar_capitulo(identificador_serie, numero_temporada, datos_de_capitulo)
    @catalogo.agregar_capitulo(identificador_serie, numero_temporada, datos_de_capitulo)
  end

  def registrar_visualizacion(email, identificador)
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

  def registrar_calificacion(visualizacion_id, respuesta)
    visualizacion = @repositorio_visualizaciones.find(visualizacion_id)
    visualizacion.registrar_calificacion(respuesta)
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

  def buscar_visualizacion(id)
    @repositorio_visualizaciones.find(id)
  rescue ObjectNotFound
    raise VisualizacionInexistente, 'Visualizacion inexistente'
  end

  def visualizaciones_de(email)
    usuario = @clientes.con_mail(email)
    return [] if usuario.nil?

    @repositorio_visualizaciones.de_usuario(usuario)
  end

  def buscar_usuario_por_chat_id(chat_id)
    @clientes.cliente_con_chat_id(chat_id)
  end

  def buscar_pelicula_por_identificador(identificador_pelicula)
    @catalogo.pelicula_con_identificador(identificador_pelicula)
  end

  def buscar_serie_por_identificador(identificador_serie)
    @catalogo.serie_con_identificador(identificador_serie)
  end

  def usuarios
    @clientes.todos
  end

  def peliculas
    @catalogo.todas_las_peliculas
  end

  def series
    @catalogo.todas_las_series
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
