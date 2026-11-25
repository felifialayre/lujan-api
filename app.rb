require 'sinatra'
require 'sinatra/json'
require 'sequel'
require 'sinatra/custom_logger'
require 'uuid'
require_relative './config/configuration'
require_relative './config/middleware'
require_relative './lib/version'
Dir[File.join(__dir__, 'dominio', '**', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'persistencia', '*.rb')].each { |file| require file }
Dir[File.join(__dir__, 'conectores', '*.rb')].each { |file| require file }

CARPETA_VISTAS = 'vistas'.freeze
FILEPATH_RELATIVO_OPENAPI = './openapi.json'.freeze
MENSAJE_JSON_INVALIDO = 'El body del request debe ser un JSON válido'.freeze
MENSAJE_BODY_INVALIDO = 'El body del request debe ser un objeto JSON'.freeze

NOMBRES_DE_TIPO = { pelicula: 'Película', serie: 'Serie', miniserie: 'Miniserie' }.freeze

MENSAJE_FECHA_INVALIDA = "La fecha debe tener formato 'AAAA-MM-DD'".freeze

def construir_sistema(proveedor_de_fecha)
  repositorios = Repositorios.new(RepositorioUsuarios.new, RepositorioPeliculas.new,
                                  RepositorioSeries.new, RepositorioVisualizaciones.new,
                                  RepositorioMiLista.new)
  notificador = NotificadorTelegram.new(ENV.fetch('TELEGRAM_TOKEN', nil))
  proveedor_de_detalles = ProveedorDeDetallesOMDB.new(ENV.fetch('OMDB_API_KEY', nil))
  Sinatra::Application.set :proveedor_de_fecha, proveedor_de_fecha
  Sinatra::Application.set :sistema, Sistema.new(repositorios, notificador, proveedor_de_fecha,
                                                 proveedor_de_detalles)
end

configure do
  customer_logger = Configuration.logger
  DB = Configuration.db # rubocop:disable  Lint/ConstantDefinitionInBlock
  DB.loggers << customer_logger
  set :logger, customer_logger
  set :default_content_type, :json
  set :environment, ENV['APP_MODE'].to_sym
  set :views, File.join(__dir__, CARPETA_VISTAS)
  construir_sistema(ProveedorDeFechaDelSistema.new)
  set :estado_de_la_base, EstadoDeLaBase.new(DB)
  use LogMiddleware
  customer_logger.info('Iniciando sistema...')
end

def habilitar_cors(response)
  response.headers['Access-Control-Allow-Origin'] = '*'
  response.headers['Access-Control-Allow-Methods'] = 'GET, POST, PUT, DELETE, OPTIONS'
  response.headers['Access-Control-Allow-Headers'] = 'Origin, Content-Type, Accept, Authorization'
end

def entero(params, nombre)
  Integer(params[nombre], 10, exception: false) ||
    halt(400, json({ error: "El #{nombre} debe ser un número entero" }))
end

def body_parseado(body)
  JSON.parse(body, symbolize_names: true)
rescue JSON::ParserError
  halt 400, json({ error: MENSAJE_JSON_INVALIDO })
end

before do
  habilitar_cors(response)

  if !request.body.nil? && request.body.size.positive?
    request.body.rewind
    parseado = body_parseado(request.body.read)
    halt 400, json({ error: MENSAJE_BODY_INVALIDO }) unless parseado.is_a?(Hash)

    @params = Sinatra::IndifferentHash[parseado]
  end
end

def sistema
  settings.sistema
end

def estado_del_alta(resultado)
  return 409 if resultado.conflicto?
  return 400 if resultado.fallido?

  201
end

def error_con_motivo(error)
  { error: error.message, motivo: error.motivo }
end

def rechazo_a_json(rechazo)
  { posicion: rechazo.posicion, id_contenido_visualizable: rechazo.identificador,
    motivo: rechazo.motivo }
end

def pelicula_registrada_a_json(pelicula)
  { id_contenido_visualizable: pelicula.identificador }
end

def resultado_a_json(resultado)
  { procesadas: resultado.aceptadas.size,
    registradas: resultado.aceptadas.map { |pelicula| pelicula_registrada_a_json(pelicula) },
    rechazadas: resultado.rechazadas.map { |rechazo| rechazo_a_json(rechazo) } }
end

def usuario_a_json(usuario)
  { id_usuario: usuario.id, email: usuario.email, chat_id: usuario.chat_id }
end

def pelicula_a_json(pelicula)
  { id_contenido_visualizable: pelicula.identificador, titulo: pelicula.titulo,
    anio: pelicula.anio, genero: pelicula.genero }
end

def serie_a_json(serie)
  { id_contenido: serie.identificador, titulo: serie.titulo, anio: serie.anio,
    genero: serie.genero }
end

def serie_con_tipo_a_json(serie)
  serie_a_json(serie).merge(tipo: serie.tipo.to_s)
end

def capitulo_a_json(capitulo)
  { id_visualizable: capitulo.identificador, titulo: capitulo.titulo }
end

def temporada_a_json(temporada)
  { numero: temporada.numero, capitulos: temporada.capitulos.map { |cap| capitulo_a_json(cap) } }
end

def miniserie_con_capitulos_a_json(miniserie)
  serie_con_tipo_a_json(miniserie).merge(capitulos: miniserie.capitulos.map do |capitulo|
    capitulo_a_json(capitulo)
  end)
end

def serie_con_temporadas_a_json(serie)
  serie_con_tipo_a_json(serie).merge(temporadas: serie.temporadas.map do |temp|
    temporada_a_json(temp)
  end)
end

def visualizable_a_json(visualizable)
  { id_visualizable: visualizable.identificador, titulo: visualizable.titulo }
end

def contenido_a_json(contenido)
  { id_contenido: contenido.identificador, titulo: contenido.titulo,
    tipo: NOMBRES_DE_TIPO.fetch(contenido.tipo), genero: contenido.genero }
end

def detalle_a_json(detalle)
  detalle.datos.each_with_object(contenido_a_json(detalle)) do |dato, json|
    json[dato.nombre] = dato.valor
  end
end

def registro_de_likes_a_json(registro)
  { id_contenido: registro.identificador_de_contenido, likes: registro.likes,
    dislikes: registro.dislikes, neutral: registro.neutrales }
end

def informe_de_likes_a_json(informe)
  { desde: informe.desde.iso8601, hasta: informe.hasta.iso8601,
    registros: informe.registros.map { |registro| registro_de_likes_a_json(registro) } }
end

def visualizacion_a_json(visualizacion)
  { id_visualizacion: visualizacion.id,
    usuario: usuario_a_json(visualizacion.usuario),
    visualizable: visualizable_a_json(visualizacion.visualizable) }
end

def visualizacion_con_calificacion_a_json(visualizacion)
  visualizacion_a_json(visualizacion).merge(calificacion: visualizacion.calificacion,
                                            estado: visualizacion.estado)
end

options '*' do
  habilitar_cors(response)
  200
end

def servir_swagger
  erb :swagger
end

get '/version' do
  logger.debug("version requested #{Thread.current[:cid]}")
  json({ version: Version.current, equipo: 'lujan' })
end

get '/health' do
  logger.debug("health requested #{Thread.current[:cid]}")
  settings.estado_de_la_base.verificar_disponibilidad
  status 200
  json({ estado: 'ok' })
rescue ServicioNoDisponible => e
  logger.error("health: #{e.message} (#{e.cause&.message})")
  status 503
  json({ error: e.message })
end

get '/openapi.json' do
  status 200
  send_file File.join(__dir__, FILEPATH_RELATIVO_OPENAPI)
end

get '/swagger' do
  content_type 'text/html'
  status 200
  servir_swagger
end

def fecha_parseada(fecha)
  Date.parse(fecha.to_s)
rescue Date::Error
  halt 400, json({ error: MENSAJE_FECHA_INVALIDA })
end

def vaciar_la_base
  RepositorioVisualizaciones.new.delete_all
  RepositorioUsuarios.new.delete_all
  RepositorioSeries.new.delete_all
  RepositorioPeliculas.new.delete_all
end

# Endpoints de infraestructura para probar el sistema a mano: vaciar la base y
# congelar la fecha, para poder cargar contenido con fecha pasada.
# Se habilitan con TEST_ENDPOINTS=true, que esta prendido en el ambiente de test
# y apagado en produccion. No se guardan por APP_MODE porque esa variable elige
# la base de datos y en los dos ambientes desplegados vale 'production'.
if ENV['TEST_ENDPOINTS'] == 'true'
  require_relative './doubles/proveedor_de_fecha_fijo'

  post '/reset' do
    logger.debug('POST /reset')
    vaciar_la_base
    status 200
    json({ fecha: settings.proveedor_de_fecha.hoy.to_s })
  end

  get '/fecha' do
    status 200
    json({ fecha: settings.proveedor_de_fecha.hoy.to_s })
  end

  post '/fecha' do
    logger.debug("POST /fecha: #{@params}")
    construir_sistema(ProveedorDeFechaFijo.new(fecha_parseada(@params[:fecha])))
    status 200
    json({ fecha: settings.proveedor_de_fecha.hoy.to_s })
  end

  delete '/fecha' do
    logger.debug('DELETE /fecha')
    construir_sistema(ProveedorDeFechaDelSistema.new)
    status 200
    json({ fecha: settings.proveedor_de_fecha.hoy.to_s })
  end
end

get '/usuarios' do
  logger.debug("GET /usuarios: #{params}")

  if params[:chat_id]
    usuario = sistema.buscar_usuario_por_chat_id(params[:chat_id].to_i)
    halt 404, json({ error: 'Usuario no encontrado' }) if usuario.nil?

    status 200
    json(usuario_a_json(usuario))
  else
    status 200
    json(sistema.usuarios.map { |registrado| usuario_a_json(registrado) })
  end
end

post '/usuarios' do
  logger.debug("POST /usuarios: #{@params}")
  begin
    usuario = sistema.crear_usuario(@params[:email], @params[:chat_id])
    status 201
    json(usuario_a_json(usuario))
  rescue ArgumentError, EmailInvalido => e
    status 400
    json({ error: e.message })
  rescue ChatIdYaRegistrado => e
    status 409
    json(error_con_motivo(e))
  end
end

post '/usuarios/:chat_id/lista' do
  logger.debug("POST #{request.path_info}: #{@params}")
  agregado = sistema.agregar_a_lista_de_cliente(entero(params, :chat_id), @params[:id_contenido])
  status 201
  json(contenido_a_json(agregado))
rescue UsuarioNoRegistrado => e
  status 404
  json(error_con_motivo(e))
rescue ContenidoInexistente => e
  status 422
  json(error_con_motivo(e))
rescue ContenidoYaEnMiLista, ContenidoYaVisto => e
  status 409
  json(error_con_motivo(e))
end

get '/usuarios/:chat_id/lista' do
  logger.debug("GET #{request.path_info}")
  mi_lista = sistema.lista_de_cliente(entero(params, :chat_id))
  status 200
  json({ contenidos: mi_lista.contenidos.map { |contenido| contenido_a_json(contenido) } })
rescue UsuarioNoRegistrado => e
  status 404
  json(error_con_motivo(e))
end

delete '/usuarios/:chat_id/lista/:id_contenido' do
  logger.debug("DELETE #{request.path_info}")
  sistema.sacar_de_lista_de_cliente(entero(params, :chat_id), params[:id_contenido])
  status 204
rescue UsuarioNoRegistrado => e
  status 404
  json({ error: e.message })
end

post '/peliculas' do
  logger.debug("POST /peliculas: #{@params}")
  begin
    resultado = sistema.registrar_lote_peliculas(DatosDePelicula.desde_lote(@params[:peliculas]))
    status estado_del_alta(resultado)
    json(resultado_a_json(resultado))
  rescue LoteDemasiadoGrande, LoteVacio, LoteInvalido => e
    status 400
    json({ error: e.message })
  end
end

get '/peliculas' do
  logger.debug("GET /peliculas: #{params}")

  if params[:id_contenido_visualizable]
    pelicula = sistema.buscar_pelicula_por_identificador(params[:id_contenido_visualizable])
    halt 404, json({ error: 'Pelicula no encontrada' }) if pelicula.nil?

    status 200
    json(pelicula_a_json(pelicula))
  else
    status 200
    json(sistema.peliculas.map { |peli| pelicula_a_json(peli) })
  end
end

post '/series' do
  logger.debug("POST /series: #{@params}")
  begin
    serie = sistema.registrar_serie(DatosDeSerie.desde_hash(@params))
    status 201
    json(serie_a_json(serie))
  rescue CamposFaltantes => e
    status 400
    json({ motivo: e.motivo })
  rescue TemporadaRepetida, CapituloRepetido, IdentificadorExistente => e
    status 409
    json({ motivo: e.motivo })
  end
end

post '/miniseries' do
  logger.debug("POST /miniseries: #{@params}")
  begin
    miniserie = sistema.registrar_miniserie(DatosDeMiniserie.desde_hash(@params))
    status 201
    json(serie_a_json(miniserie))
  rescue CamposFaltantes, LimiteDeMiniserieSuperado => e
    status 400
    json({ motivo: e.motivo })
  rescue CapituloRepetido, IdentificadorExistente => e
    status 409
    json({ motivo: e.motivo })
  end
end

post '/miniseries/:id_contenido/capitulos' do
  logger.debug("POST #{request.path_info}: #{@params}")
  begin
    capitulo = sistema.agregar_capitulo_a_miniserie(params[:id_contenido],
                                                    DatosDeCapitulo.desde_hash(@params))
    status 201
    json(capitulo_a_json(capitulo))
  rescue MiniserieInexistente => e
    status 404
    json({ motivo: e.motivo })
  rescue CapituloRepetido, LimiteDeMiniserieSuperado => e
    status 409
    json({ motivo: e.motivo })
  end
end

get '/miniseries' do
  logger.debug('GET /miniseries')
  status 200
  json(sistema.miniseries.map { |miniserie| serie_con_tipo_a_json(miniserie) })
end

get '/miniseries/:id_contenido' do
  logger.debug("GET #{request.path_info}")
  begin
    miniserie = sistema.buscar_miniserie_por_identificador(params[:id_contenido])
    status 200
    json(miniserie_con_capitulos_a_json(miniserie))
  rescue MiniserieInexistente => e
    status 404
    json({ motivo: e.motivo })
  end
end

get '/series' do
  logger.debug('GET /series')
  status 200
  json(sistema.series.map { |serie| serie_con_tipo_a_json(serie) })
end

get '/series/:id_contenido' do
  logger.debug("GET #{request.path_info}")
  begin
    serie = sistema.buscar_serie_por_identificador(params[:id_contenido])
    status 200
    json(serie_con_temporadas_a_json(serie))
  rescue SerieInexistente => e
    status 404
    json({ motivo: e.motivo })
  end
end

post '/series/:id_contenido/temporadas/:numero/capitulos' do
  logger.debug("POST #{request.path_info}: #{@params}")
  begin
    capitulo = sistema.agregar_capitulo_a_serie(params[:id_contenido],
                                                params[:numero].to_i,
                                                DatosDeCapitulo.desde_hash(@params))
    status 201
    json(capitulo_a_json(capitulo))
  rescue SerieInexistente => e
    status 404
    json({ motivo: e.motivo })
  rescue CapituloRepetido => e
    status 409
    json({ motivo: e.motivo })
  end
end

get '/contenidos' do
  logger.debug("GET /contenidos: #{params}")
  contenidos = sistema.buscar_contenidos(entero(params, :chat_id), params[:titulo])
  status 200
  json({ contenidos: contenidos.map { |contenido| contenido_a_json(contenido) } })
rescue UsuarioNoRegistrado => e
  status 404
  json(error_con_motivo(e))
rescue TituloDeBusquedaFaltante => e
  status 400
  json({ motivo: e.motivo })
end

get '/contenidos/:id_contenido' do
  logger.debug("GET #{request.path_info}")
  begin
    status 200
    json(detalle_a_json(sistema.detalles_de(params[:id_contenido])))
  rescue ContenidoInexistente => e
    status 404
    json({ motivo: e.motivo })
  end
end

get '/novedades' do
  logger.debug("GET /novedades: #{params}")
  novedades = sistema.novedades(entero(params, :chat_id))
  status 200
  json({ novedades: novedades.map { |novedad| contenido_a_json(novedad) } })
rescue UsuarioNoRegistrado => e
  status 404
  json({ error: e.message })
end

get '/sugerencias' do
  logger.debug("GET /sugerencias: #{params}")
  sugerencias = sistema.sugerencias(entero(params, :chat_id))
  status 200
  json({ sugerencias: sugerencias.map { |sugerencia| contenido_a_json(sugerencia) } })
rescue UsuarioNoRegistrado => e
  status 404
  json({ error: e.message })
end

get '/likes-semanales' do
  logger.debug('GET /likes-semanales')
  informe = sistema.likes_semanales
  status 200
  json(informe_de_likes_a_json(informe))
end

post '/visualizaciones' do
  logger.debug("POST /visualizaciones: #{@params}")
  begin
    visualizacion = sistema.registrar_visualizacion(@params[:email], @params[:id_visualizable])
    status 201
    json(visualizacion_a_json(visualizacion))
  rescue UsuarioNoRegistrado, VisualizableInexistente => e
    status 404
    json({ error: e.message })
  end
end

post '/visualizaciones/:id_visualizacion/calificacion' do
  logger.debug("POST #{request.path_info}: #{@params}")
  begin
    visualizacion = sistema.registrar_calificacion(params[:id_visualizacion].to_i,
                                                   @params[:calificacion])
    status 200
    json({ id_visualizacion: visualizacion.id, calificacion: visualizacion.calificacion })
  rescue ObjectNotFound => e
    status 404
    json({ error: e.message })
  rescue ErrorDeCalificacion
    status 400
  end
end

get '/visualizaciones' do
  logger.debug("GET /visualizaciones: #{params}")
  visualizaciones = sistema.visualizaciones_de(params[:email])
  status 200
  json(visualizaciones.map { |visualizacion| visualizacion_con_calificacion_a_json(visualizacion) })
end

get '/visualizaciones/:id_visualizacion' do
  logger.debug("GET #{request.path_info}")
  begin
    visualizacion = sistema.buscar_visualizacion(params[:id_visualizacion].to_i)
    status 200
    json(visualizacion_con_calificacion_a_json(visualizacion))
  rescue VisualizacionInexistente => e
    status 404
    json({ error: e.message })
  end
end
