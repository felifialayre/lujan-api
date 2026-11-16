require_relative 'contenidos/catalogo'
require_relative 'usuarios/clientes'
require_relative 'visualizaciones/visualizaciones'

class Sistema
  def initialize(repositorio_usuarios, repositorio_peliculas, repositorio_series,
                 repositorio_visualizaciones, notificador)
    @clientes = Clientes.new(repositorio_usuarios)
    @catalogo = Catalogo.desde_repositorios(repositorio_peliculas, repositorio_series)
    @visualizaciones = Visualizaciones.new(repositorio_visualizaciones, @clientes,
                                           @catalogo, notificador)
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
    @visualizaciones.registrar(email, identificador)
  end

  def registrar_calificacion(visualizacion_id, respuesta)
    @visualizaciones.calificar(visualizacion_id, respuesta)
  end

  def calificacion_pendiente(chat_id)
    @visualizaciones.calificacion_pendiente(chat_id)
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

  def usuarios
    @clientes.todos
  end

  def peliculas
    @catalogo.todas_las_peliculas
  end

  def series
    @catalogo.todas_las_series
  end
end
