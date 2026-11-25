require 'json'

Cuando('envío la película {string} con id_contenido_visualizable {string}, año {string} y género {string}') do
|titulo, id_contenido_visualizable, anio, genero|
  pelicula = { titulo: titulo, id_contenido_visualizable: id_contenido_visualizable,
               anio: anio, genero: genero }
  @response = enviar_lote([pelicula])
end

Entonces('la respuesta informa la película registrada con id_contenido_visualizable {string}') do
|id_contenido_visualizable|
  registradas = JSON.parse(@response.body)['registradas']
  expect(registradas).to include({ 'id_contenido_visualizable' => id_contenido_visualizable })
end

Entonces('la respuesta no informa el campo {string}') do |campo|
  cuerpo = JSON.parse(@response.body)
  informados = cuerpo.fetch('registradas', [cuerpo])
  campos = informados.flat_map(&:keys)
  expect(campos).not_to include(campo)
end

Dado('un lote con la película válida con id_contenido_visualizable {string} y la película con id_contenido_visualizable {string} sin el campo {string}') do
|id_valida, id_incompleta, campo|
  valida = { 'titulo' => 'Matrix', 'id_contenido_visualizable' => id_valida,
             'anio' => 1999, 'genero' => 'Ciencia ficción' }
  incompleta = { 'titulo' => 'Alien', 'id_contenido_visualizable' => id_incompleta,
                 'anio' => 1979, 'genero' => 'Terror' }
  incompleta.delete(campo)
  @lote = [valida, incompleta]
end

Entonces('la respuesta informa como rechazada la película con id_contenido_visualizable {string}') do
|id_contenido_visualizable|
  rechazadas = JSON.parse(@response.body)['rechazadas']
  @rechazo = rechazadas.find do |rechazo|
    rechazo['id_contenido_visualizable'] == id_contenido_visualizable
  end
  expect(@rechazo).not_to be_nil
end

Entonces('el motivo del rechazo es campos faltantes') do
  expect(@rechazo['motivo']).to eq 'campos_faltantes'
end

Dado('que existe la película con id_contenido_visualizable {string}') do |id_contenido_visualizable|
  registrar_pelicula(id_contenido_visualizable)
end

Cuando('consulto la película con id_contenido_visualizable {string}') do |id_contenido_visualizable|
  @response = Faraday.get("/peliculas?id_contenido_visualizable=#{id_contenido_visualizable}")
end

Entonces('la respuesta informa la película con id_contenido_visualizable {string}') do
|id_contenido_visualizable|
  expect(@response.status).to eq 200
  pelicula = JSON.parse(@response.body)
  expect(pelicula).to include('id_contenido_visualizable' => id_contenido_visualizable)
end

Cuando('envío la película {string} con el campo {string} en lugar de {string}') do
|titulo, campo_viejo, _campo_nuevo|
  pelicula = { 'titulo' => titulo, campo_viejo => 'matrix', 'anio' => 1999,
               'genero' => 'Ciencia ficción' }
  @response = enviar_lote([pelicula])
end

def enviar(ruta, cuerpo)
  Faraday.post(ruta, cuerpo.to_json, { 'Content-Type' => 'application/json' })
end

def serie_con_un_capitulo(titulo, id_contenido, numero, id_visualizable)
  capitulo = { 'id_visualizable' => id_visualizable, 'titulo' => 'Secretos' }
  temporada = { 'numero' => numero, 'capitulos' => [capitulo] }
  { 'titulo' => titulo, 'id_contenido' => id_contenido, 'anio' => 2017,
    'genero' => 'Misterio', 'temporadas' => [temporada] }
end

Cuando('envío la serie {string} con id_contenido {string} y una temporada {int} con el capítulo con id_visualizable {string}') do
|titulo, id_contenido, numero, id_visualizable|
  serie = serie_con_un_capitulo(titulo, id_contenido, numero, id_visualizable)
  @response = enviar('/series', serie)
end

Entonces('la respuesta informa la serie con id_contenido {string}') do |id_contenido|
  expect(JSON.parse(@response.body)).to include('id_contenido' => id_contenido)
end

Dado('que existe la serie con id_contenido {string} con el capítulo con id_visualizable {string} en la temporada {int}') do
|id_contenido, id_visualizable, numero|
  serie = serie_con_un_capitulo('Dark', id_contenido, numero, id_visualizable)
  expect(enviar('/series', serie).status).to eq 201
end

Cuando('consulto la serie con id_contenido {string}') do |id_contenido|
  @response = Faraday.get("/series/#{id_contenido}")
end

Entonces('la temporada {int} informa el capítulo con id_visualizable {string}') do |numero, id_visualizable|
  temporada = JSON.parse(@response.body)['temporadas'].find { |una| una['numero'] == numero }
  expect(temporada['capitulos']).to include(a_hash_including('id_visualizable' => id_visualizable))
end

Cuando('agrego a la temporada {int} de la serie con id_contenido {string} el capítulo con id_visualizable {string}') do
|numero, id_contenido, id_visualizable|
  capitulo = { 'id_visualizable' => id_visualizable, 'titulo' => 'Mentiras' }
  @response = enviar("/series/#{id_contenido}/temporadas/#{numero}/capitulos", capitulo)
end

Entonces('la respuesta informa el capítulo con id_visualizable {string}') do |id_visualizable|
  cuerpo = JSON.parse(@response.body)
  capitulos = cuerpo.fetch('capitulos', [cuerpo])
  expect(capitulos).to include(a_hash_including('id_visualizable' => id_visualizable))
end

def miniserie_con_un_capitulo(titulo, id_contenido, id_visualizable)
  capitulo = { 'id_visualizable' => id_visualizable, 'titulo' => '1:23:45' }
  { 'titulo' => titulo, 'id_contenido' => id_contenido, 'anio' => 2019,
    'genero' => 'Drama', 'capitulos' => [capitulo] }
end

Cuando('envío la miniserie {string} con id_contenido {string} y el capítulo con id_visualizable {string}') do
|titulo, id_contenido, id_visualizable|
  miniserie = miniserie_con_un_capitulo(titulo, id_contenido, id_visualizable)
  @response = enviar('/miniseries', miniserie)
end

Entonces('la respuesta informa la miniserie con id_contenido {string}') do |id_contenido|
  expect(JSON.parse(@response.body)).to include('id_contenido' => id_contenido)
end

Dado('que existe la miniserie con id_contenido {string} con el capítulo con id_visualizable {string}') do
|id_contenido, id_visualizable|
  miniserie = miniserie_con_un_capitulo('Chernobyl', id_contenido, id_visualizable)
  expect(enviar('/miniseries', miniserie).status).to eq 201
end

Cuando('consulto la miniserie con id_contenido {string}') do |id_contenido|
  @response = Faraday.get("/miniseries/#{id_contenido}")
end

Cuando('agrego a la miniserie con id_contenido {string} el capítulo con id_visualizable {string}') do
|id_contenido, id_visualizable|
  capitulo = { 'id_visualizable' => id_visualizable, 'titulo' => 'Please Remain Calm' }
  @response = enviar("/miniseries/#{id_contenido}/capitulos", capitulo)
end

Dado('que existe el capítulo de una serie con id_visualizable {string}') do |id_visualizable|
  serie = serie_con_un_capitulo('Dark', 'dark', 1, id_visualizable)
  expect(enviar('/series', serie).status).to eq 201
end

Dado('que existe el capítulo de una miniserie con id_visualizable {string}') do |id_visualizable|
  miniserie = miniserie_con_un_capitulo('Chernobyl', 'chernobyl', id_visualizable)
  expect(enviar('/miniseries', miniserie).status).to eq 201
end

Cuando('la plataforma informa que el cliente con mail {string} visualizó el id_visualizable {string}') do
|email, id_visualizable|
  post_json '/visualizaciones', { email: email, id_visualizable: id_visualizable }
  @response = last_response
end

Entonces('la respuesta informa el visualizable con id_visualizable {string}') do |id_visualizable|
  visualizable = JSON.parse(last_response.body)['visualizable']
  expect(visualizable).to include('id_visualizable' => id_visualizable)
end

Entonces('la respuesta informa la visualización con su id_visualizacion') do
  expect(@response.status).to eq 201
  expect(JSON.parse(@response.body)['id_visualizacion']).to be_a(Integer)
end

Dado('que la plataforma informó que el cliente con mail {string} visualizó el id_visualizable {string}') do
|email, id_visualizable|
  post_json '/visualizaciones', { email: email, id_visualizable: id_visualizable }
  expect(last_response.status).to eq 201
  @visualizacion = JSON.parse(last_response.body)
end

Cuando('el cliente califica con {int} esa visualización') do |nota|
  post_json "/visualizaciones/#{@visualizacion['id_visualizacion']}/calificacion",
            { calificacion: nota }
  @response = last_response
end

Entonces('la respuesta informa la calificación con el id_visualizacion de esa visualización') do
  expect(@response.status).to eq 200
  calificacion = JSON.parse(@response.body)
  expect(calificacion).to include('id_visualizacion' => @visualizacion['id_visualizacion'])
end

def chat_id_del_cliente(email)
  RepositorioUsuarios.new.buscar_con_email(email).chat_id
end

Dado('existe la película con id_contenido_visualizable {string} cargada el {string}') do
|id_contenido_visualizable, fecha|
  cargado_el(fecha) { registrar_pelicula(id_contenido_visualizable) }
end

Dado('existe la serie con id_contenido {string} cargada el {string}') do |id_contenido, fecha|
  serie = serie_con_un_capitulo('Dark', id_contenido, 1, "#{id_contenido}-1x01")
  cargado_el(fecha) { expect(enviar('/series', serie).status).to eq 201 }
end

Dado('existe la miniserie con id_contenido {string} cargada el {string}') do |id_contenido, fecha|
  miniserie = miniserie_con_un_capitulo('Chernobyl', id_contenido, "#{id_contenido}-01")
  cargado_el(fecha) { expect(enviar('/miniseries', miniserie).status).to eq 201 }
end

Cuando('el cliente con mail {string} consulta las novedades') do |email|
  get "/novedades?chat_id=#{chat_id_del_cliente(email)}"
end

Entonces('cada novedad se informa con su id_contenido') do
  expect(novedades).not_to be_empty
  expect(novedades).to all(include('id_contenido'))
end

Entonces('las novedades incluyen los id_contenido {string}, {string} y {string}') do |*ids_contenido|
  expect(novedades.map { |novedad| novedad['id_contenido'] }).to include(*ids_contenido)
end

Dado('que el cliente con mail {string} calificó con {int} el contenido con id_contenido {string}') do
|email, nota, id_contenido|
  calificar_contenido(email, id_contenido, nota)
end

Entonces('el informe contiene un registro con id_contenido {string} con {int} like(s), {int} dislike(s) y {int} neutral(es)') do
|id_contenido, likes, dislikes, neutrales|
  expect(registros).to include({ 'id_contenido' => id_contenido, 'likes' => likes,
                                 'dislikes' => dislikes, 'neutral' => neutrales })
end

Entonces('ningún registro informa el campo {string}') do |campo|
  registros.each do |registro|
    expect(registro).not_to include(campo)
  end
end

def ids_de_contenido(contenidos)
  contenidos.map { |contenido| contenido['id_contenido'] }
end

Cuando('el cliente con mail {string} agrega a su lista el id_contenido {string}') do |email, id_contenido|
  @chat_id_de_la_lista = chat_id_del_cliente(email)
  post_json "/usuarios/#{@chat_id_de_la_lista}/lista", { id_contenido: id_contenido }
end

Entonces('se agrega a su lista') do
  expect(last_response.status).to eq 201
end

Entonces('su lista informa el contenido con id_contenido {string}') do |id_contenido|
  get "/usuarios/#{@chat_id_de_la_lista}/lista"
  contenidos = JSON.parse(last_response.body)['contenidos']
  expect(ids_de_contenido(contenidos)).to include id_contenido
end

Cuando('el cliente con mail {string} pide sugerencias') do |email|
  get "/sugerencias?chat_id=#{chat_id_del_cliente(email)}"
end

Entonces('cada sugerencia se informa con su id_contenido') do
  sugerencias = JSON.parse(last_response.body)['sugerencias']
  expect(sugerencias).not_to be_empty
  expect(sugerencias).to all(include('id_contenido'))
end

Entonces('las sugerencias incluyen el id_contenido {string}') do |id_contenido|
  sugerencias = JSON.parse(last_response.body)['sugerencias']
  expect(ids_de_contenido(sugerencias)).to include id_contenido
end

Cuando('consulto el detalle del contenido con id_contenido {string}') do |id_contenido|
  get "/contenidos/#{id_contenido}"
end

Entonces('el detalle informa el contenido con id_contenido {string}') do |id_contenido|
  expect(last_response.status).to eq 200
  expect(JSON.parse(last_response.body)).to include('id_contenido' => id_contenido)
end

Cuando('se registra el cliente con mail {string} y chat_id {int}') do |email, chat_id|
  @response = enviar('/usuarios', { 'email' => email, 'chat_id' => chat_id })
end

Entonces('la respuesta informa el usuario con su id_usuario') do
  expect(@response.status).to eq 201
  expect(JSON.parse(@response.body)['id_usuario']).to be_a(Integer)
end
