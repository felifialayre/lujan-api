require_relative 'contenidos/peliculas/resultado_lote'
require_relative 'contenidos/series/serie'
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
  end

  def crear_usuario(email, chat_id)
    raise ArgumentError, 'El chat_id es obligatorio' if chat_id.nil?

    usuario = Usuario.new(email, chat_id)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def registrar_lote_peliculas(datos)
    resultado = ResultadoLote.new(datos, @repositorio_peliculas)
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
    capitulo = Capitulo.desde_datos(datos_de_capitulo)
    serie.agregar_capitulo(numero_temporada, capitulo)
    validar_capitulos_disponibles([capitulo.identificador])
    @repositorio_series.save(serie)
    capitulo
  end

  def registrar_visualizacion(email, identificador)
    usuario = @repositorio_usuarios.buscar_con_email(email)
    raise UsuarioNoRegistrado, 'El usuario no está registrado' if usuario.nil?

    pelicula = @repositorio_peliculas.buscar_con_identificador(identificador)
    raise PeliculaInexistente, 'Pelicula inexistente' if pelicula.nil?

    ya_respondida = ya_respondio?(usuario, pelicula)
    visualizacion = Visualizacion.new(usuario, pelicula)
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
      !ya_respondio?(usuario, visualizacion.pelicula)
    end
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
      raise CapituloRepetido if identificador_de_visualizable_en_uso?(identificador)
    end
  end

  def identificador_de_visualizable_en_uso?(identificador)
    !@repositorio_series.buscar_capitulo_con_identificador(identificador).nil? ||
      !@repositorio_peliculas.buscar_con_identificador(identificador).nil?
  end

  def ya_respondio?(usuario, pelicula)
    @repositorio_visualizaciones.buscar_de(usuario, pelicula).any?(&:respondida?)
  end

  def pedir_calificacion(visualizacion)
    @notificador.pedir_calificacion(PedidoDeCalificacion.new(visualizacion))
  rescue ErrorAlNotificar
    nil
  end
end
