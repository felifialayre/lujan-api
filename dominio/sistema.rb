require_relative 'contenidos/pelicula'
require_relative 'errores'
require_relative 'contenidos/resultado_de_alta'

class Sistema
  MAXIMO_PELICULAS_POR_LOTE = 100
  MENSAJE_LOTE_DEMASIADO_GRANDE =
    "No se pueden dar de alta más de #{MAXIMO_PELICULAS_POR_LOTE} películas en un lote".freeze
  MENSAJE_LOTE_VACIO = 'El lote no puede estar vacío'.freeze

  def initialize(repositorio_usuarios, repositorio_peliculas)
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
  end

  def crear_usuario(email, chat_id)
    raise ArgumentError, 'El chat_id es obligatorio' if chat_id.nil?

    usuario = Usuario.new(email, chat_id)
    @repositorio_usuarios.save(usuario)
    usuario
  end

  def registrar_lote_peliculas(lote)
    validar_lote(lote)

    resultado = ResultadoDeAlta.new
    lote.each_with_index { |datos, posicion| registrar_pelicula(datos, posicion, resultado) }
    resultado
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

  def validar_lote(lote)
    raise LoteVacio, MENSAJE_LOTE_VACIO if lote.empty?
    raise LoteDemasiadoGrande, MENSAJE_LOTE_DEMASIADO_GRANDE if excede_el_maximo?(lote)
  end

  def excede_el_maximo?(lote)
    lote.size > MAXIMO_PELICULAS_POR_LOTE
  end

  def registrar_pelicula(datos, posicion, resultado)
    pelicula = Pelicula.desde_datos(datos)
    @repositorio_peliculas.save(pelicula)
    resultado.aceptar(pelicula)
  rescue PeliculaInvalida => e
    resultado.rechazar(posicion, datos.identificador, e.motivo)
  end
end
