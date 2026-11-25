require_relative 'contenidos/catalogo'
require_relative 'contenidos/detalles'
require_relative 'usuarios/clientes'
require_relative 'visualizaciones/visualizaciones'
require_relative 'novedades/novedades'
require_relative 'likes/likes_de_la_semana'
require_relative 'sugerencias/sugerencias'
require_relative 'mi_lista/listas'

class Sistema
  def initialize(repositorios, notificador, proveedor_de_fecha, proveedor_de_detalles)
    @clientes = Clientes.new(repositorios.usuarios)
    @catalogo = Catalogo.desde_repositorios(repositorios.peliculas, repositorios.series,
                                            proveedor_de_fecha)
    @visualizaciones = Visualizaciones.new(repositorios.visualizaciones, @clientes,
                                           @catalogo, notificador, proveedor_de_fecha)
    @novedades = Novedades.new(@catalogo, proveedor_de_fecha)
    @likes_de_la_semana = LikesDeLaSemana.new(@catalogo, @visualizaciones, proveedor_de_fecha)
    @sugerencias = Sugerencias.new(@catalogo, @visualizaciones, @novedades, proveedor_de_fecha)
    @detalles = Detalles.new(@catalogo, proveedor_de_detalles)
    @listas = Listas.new(repositorios.mi_lista, @clientes, @catalogo, @visualizaciones)
  end

  def detalles_de(identificador)
    @detalles.de_contenido(identificador)
  end

  def likes_semanales
    @likes_de_la_semana.informe
  end

  def novedades(chat_id)
    @novedades.recientes(@clientes.registrado_con_chat_id(chat_id))
  end

  def sugerencias(chat_id)
    @sugerencias.para(@clientes.registrado_con_chat_id(chat_id))
  end

  def buscar_contenidos(chat_id, titulo)
    @clientes.registrado_con_chat_id(chat_id)
    @catalogo.contenidos_con_titulo(titulo)
  end

  def agregar_a_lista_de_cliente(chat_id, identificador)
    @listas.agregar_a_lista_de_cliente(chat_id, identificador)
  end

  def sacar_de_lista_de_cliente(chat_id, identificador)
    @listas.sacar_de_lista_de_cliente(chat_id, identificador)
  end

  def lista_de_cliente(chat_id)
    @listas.lista_de_cliente(chat_id)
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

  def registrar_miniserie(datos)
    @catalogo.registrar_miniserie(datos)
  end

  def agregar_capitulo_a_serie(identificador_serie, numero_temporada, datos_de_capitulo)
    @catalogo.agregar_capitulo_a_serie(identificador_serie, numero_temporada, datos_de_capitulo)
  end

  def agregar_capitulo_a_miniserie(identificador_miniserie, datos_de_capitulo)
    @catalogo.agregar_capitulo_a_miniserie(identificador_miniserie, datos_de_capitulo)
  end

  def registrar_visualizacion(email, identificador)
    @visualizaciones.registrar(@clientes.registrado_con_mail(email), identificador)
  end

  def registrar_calificacion(visualizacion_id, respuesta)
    @visualizaciones.calificar(visualizacion_id, respuesta)
  end

  def buscar_visualizacion(id)
    @visualizaciones.visualizacion_con_id(id)
  end

  def visualizaciones_de(email)
    @visualizaciones.de_cliente(email)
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

  def buscar_miniserie_por_identificador(identificador_miniserie)
    @catalogo.miniserie_con_identificador(identificador_miniserie)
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

  def miniseries
    @catalogo.todas_las_miniseries
  end
end
