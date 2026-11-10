def crear_usuario_visualizacion(email)
  request_body = { email: email, chat_id: 123 }.to_json
  response = Faraday.post('/usuarios', request_body, { 'Content-Type' => 'application/json' })
  expect(response.status).to eq 201
end

def crear_pelicula_visualizacion(identificador)
  pelicula = { titulo: "Pelicula #{identificador}", identificador: identificador,
               anio: 1999, genero: 'Ciencia ficción' }
  request_body = { peliculas: [pelicula] }.to_json
  response = Faraday.post('/peliculas', request_body, { 'Content-Type' => 'application/json' })
  expect(response.status).to eq 201
end

Dado('que el usuario con mail {string} está registrado en el bot') do |email|
  crear_usuario_visualizacion(email)
end

Dado('que no existe un usuario registrado con el mail {string}') do |email|
  expect(RepositorioUsuarios.new.buscar_con_email(email)).to be_nil
end

Y('existe la película con identificador {string}') do |identificador|
  crear_pelicula_visualizacion(identificador)
end

Y('no existe una película con identificador {string}') do |identificador|
  expect(RepositorioPeliculas.new.buscar_con_identificador(identificador)).to be_nil
end

Cuando('la plataforma informa que el usuario con mail {string} visualizó el contenido {string}') do |email, identificador|
  request_body = { email: email, identificador: identificador }.to_json
  @response = Faraday.post('/visualizaciones', request_body, { 'Content-Type' => 'application/json' })
end

Entonces('la operación es exitosa') do
  expect(@response.status).to eq 201

  visualizacion = JSON.parse(@response.body)
  expect(visualizacion['id']).not_to be_nil
  expect(visualizacion['usuario_id']).not_to be_nil
  expect(visualizacion['pelicula_id']).not_to be_nil
  expect(visualizacion['usuario']).to include('id', 'email', 'chat_id')
  expect(visualizacion['pelicula']).to include('id', 'identificador', 'titulo', 'anio', 'genero')
  expect(visualizacion['usuario']['id']).to eq visualizacion['usuario_id']
  expect(visualizacion['pelicula']['id']).to eq visualizacion['pelicula_id']
end

Entonces('la operación falla por pelicula inexistente') do
  expect(@response.status).to eq 404
  expect(JSON.parse(@response.body)['error']).to eq 'Pelicula inexistente'
end

Entonces('la operación falla por usuario no registrado') do
  expect(@response.status).to eq 404
  expect(JSON.parse(@response.body)['error']).to eq 'El usuario no está registrado'
end
