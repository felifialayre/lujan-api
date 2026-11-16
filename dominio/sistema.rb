require_relative 'contenidos/peliculas/resultado_lote'
require_relative 'contenidos/series/serie'
require_relative 'contenidos/catalogo_de_visualizables'
require_relative 'errores'
require_relative 'visualizaciones/visualizacion'
require_relative 'calificaciones/pedido_de_calificacion'

class Sistema
  def initialize(repositorio_usuarios, repositorio_peliculas, repositorio_series,
                 repositorio_visualizaciones, notificador)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_series = repositorio_series
    @repositorio_visualizaciones = repositorio_visualizaciones
    @notificador = notificador
    @catalogo = CatalogoDeVisualizables.new(repositorio_peliculas, repositorio_series)
  end

  def crear_usuario(email, chat_id)
    raise ArgumentError, 'El chat_id es obligatorio' if chat_id.nil?

    usuario = Usuario.new(email, chat_id)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def registrar_lote_peliculas(datos)
    resultado = ResultadoLote.new(datos, @catalogo)
    resultado.aceptadas.each { |pelicula| @repositorio_peliculas.save(pelicula) }
    resultado
  end

  def registrar_serie(datos)
    serie = Serie.desde_datos(datos)
    existente = @repositorio_series.buscar_con_identificador(serie.identificador)
    raise IdentificadorExistente unless existente.nil?

    validar_capitulos_disponibles(serie.identificadores_de_capitulos)
    @repositorio_series.save(serie)
    serie
  end

  def agregar_capitulo(identificador_serie, numero_temporada, datos_de_capitulo)
    serie = @repositorio_series.buscar_con_identificador(identificador_serie)
    raise SerieInexistente if serie.nil?

    capitulo = Capitulo.desde_datos(datos_de_capitulo)
    serie.agregar_capitulo(numero_temporada, capitulo)
    validar_capitulos_disponibles([capitulo.identificador])
    @repositorio_series.save(serie)
    capitulo
  end

  def registrar_visualizacion(email, identificador)
    usuario = @repositorio_usuarios.buscar_con_email(email.to_s.strip.downcase)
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
    usuario = @repositorio_usuarios.buscar_con_chat_id(chat_id)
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
    usuario = @repositorio_usuarios.buscar_con_email(email.to_s.strip.downcase)
    return [] if usuario.nil?

    @repositorio_visualizaciones.de_usuario(usuario)
  end

  def buscar_usuario_por_chat_id(chat_id)
    @repositorio_usuarios.buscar_con_chat_id(chat_id)
  end

  def buscar_pelicula_por_identificador(identificador_pelicula)
    @repositorio_peliculas.buscar_con_identificador(identificador_pelicula)
  end

  def usuarios
    @repositorio_usuarios.all
  end

  def peliculas
    @repositorio_peliculas.all
  end

  private

  def validar_capitulos_disponibles(identificadores)
    identificadores.each do |identificador|
      raise CapituloRepetido if @catalogo.identificador_en_uso?(identificador)
    end
  end

  def ya_respondio?(usuario, visualizable)
    @repositorio_visualizaciones.buscar_de(usuario, visualizable).any?(&:respondida?)
  end

  def pedir_calificacion(visualizacion)
    @notificador.pedir_calificacion(PedidoDeCalificacion.new(visualizacion))
  rescue ErrorAlNotificar
    nil
  end
end
