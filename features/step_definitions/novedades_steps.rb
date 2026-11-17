require 'json'
require 'date'

def fijar_fecha(fecha)
  @proveedor_de_fecha.hoy = Date.parse(fecha)
end

def identificador_de(titulo)
  titulo.downcase.gsub(/[^a-z0-9]+/, '-')
end

def alta_de_pelicula(titulo, genero, fecha)
  pelicula = { titulo: titulo, identificador: identificador_de(titulo),
               anio: 1999, genero: genero }
  post_json '/peliculas', { peliculas: [pelicula] }
  expect(last_response.status).to eq 201
  fechar_pelicula(identificador_de(titulo), fecha)
end

def fechar_pelicula(identificador, fecha)
  repositorio = RepositorioPeliculas.new
  pelicula = repositorio.buscar_con_identificador(identificador)
  pelicula.created_on = Date.parse(fecha)
  repositorio.save(pelicula)
end

def capitulos_de(identificador, numero, cantidad)
  (1..cantidad).map do |orden|
    { identificador: "#{identificador}-t#{numero}-c#{orden}", titulo: "Capitulo #{orden}" }
  end
end

def alta_de_serie(titulo, genero, fecha, cantidad_de_temporadas, capitulos_por_temporada)
  identificador = identificador_de(titulo)
  temporadas = (1..cantidad_de_temporadas).map do |numero|
    { numero: numero, capitulos: capitulos_de(identificador, numero, capitulos_por_temporada) }
  end
  post_json '/series', { identificador: identificador, titulo: titulo, anio: '2017',
                         genero: genero, temporadas: temporadas }
  expect(last_response.status).to eq 201
  fechar_serie(identificador, fecha)
end

def fechar_serie(identificador, fecha)
  repositorio = RepositorioSeries.new
  serie = repositorio.buscar_con_identificador(identificador)
  serie.created_on = Date.parse(fecha)
  serie.capitulos.each { |capitulo| capitulo.created_on = Date.parse(fecha) }
  repositorio.save(serie)
end

def agregar_capitulo_a(titulo, identificador_capitulo, numero_de_temporada, fecha)
  ruta = "/series/#{identificador_de(titulo)}/temporadas/#{numero_de_temporada}/capitulos"
  post_json ruta, { identificador: identificador_capitulo, titulo: 'Capitulo nuevo' }
  expect(last_response.status).to eq 201
  fechar_capitulo(identificador_de(titulo), identificador_capitulo, fecha)
end

def fechar_capitulo(identificador_serie, identificador_capitulo, fecha)
  repositorio = RepositorioSeries.new
  serie = repositorio.buscar_con_identificador(identificador_serie)
  capitulo = serie.capitulos.find { |uno| uno.identificador == identificador_capitulo }
  capitulo.created_on = Date.parse(fecha)
  repositorio.save(serie)
end

def novedades
  JSON.parse(last_response.body)['novedades'].to_a
end

def novedad(titulo)
  novedades.find { |una| una['titulo'] == titulo }
end

Dado('que hoy es {string}') do |fecha|
  fijar_fecha(fecha)
end

Dado('existe la película {string} de género {string} cargada el {string}') do |titulo, genero, fecha|
  alta_de_pelicula(titulo, genero, fecha)
end

Dado('existe la serie {string} de género {string} cargada el {string} con {int} temporada/temporadas de {int} capítulos') do |titulo, genero, fecha, temporadas, capitulos|
  alta_de_serie(titulo, genero, fecha, temporadas, capitulos)
end

Dado('se le agregó a la serie {string} el capítulo {string} en la temporada {int} el {string}') do |titulo, identificador, temporada, fecha|
  agregar_capitulo_a(titulo, identificador, temporada, fecha)
end

Dado('no hay contenidos cargados') do
  RepositorioSeries.new.delete_all
  RepositorioPeliculas.new.delete_all
end

Cuando('el cliente consulta las novedades') do
  get "/novedades?chat_id=#{CHAT_ID_DE_PRUEBA}"
end

Entonces('se le muestra la novedad {string} de tipo {string} y género {string}') do |titulo, tipo, genero|
  expect(last_response.status).to eq 200
  novedad_mostrada = novedad(titulo)
  expect(novedad_mostrada).not_to be_nil
  expect(novedad_mostrada['tipo']).to eq tipo
  expect(novedad_mostrada['genero']).to eq genero
end

Entonces('no se le muestra la novedad {string}') do |titulo_o_identificador|
  expect(novedades.map { |una| una['titulo'] }).not_to include titulo_o_identificador
  expect(novedades.map { |una| una['identificador'] }).not_to include titulo_o_identificador
end

Entonces('se le muestra/muestran {int} novedad/novedades') do |cantidad|
  expect(last_response.status).to eq 200
  expect(novedades.size).to eq cantidad
end

Entonces('se le informa {string}') do |_mensaje|
  expect(last_response.status).to eq 200
  expect(novedades).to be_empty
end

Entonces('se le pide que se registre') do
  expect(last_response.status).to eq 404
end

Entonces('no se le muestran novedades') do
  expect(novedades).to be_empty
end

Entonces('puede elegir la novedad {string} para ver sus detalles') do |titulo|
  novedad_mostrada = novedad(titulo)
  expect(novedad_mostrada).not_to be_nil
  expect(novedad_mostrada['identificador']).not_to be_empty
end
