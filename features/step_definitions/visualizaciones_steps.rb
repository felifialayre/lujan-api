Dado('que el usuario con mail {string} está registrado en el bot') do |email|
  registrar_usuario(email)
end

Dado('que no existe un usuario registrado con el mail {string}') do |email|
  expect(RepositorioUsuarios.new.buscar_con_email(email)).to be_nil
end

Y('existe la película con identificador {string}') do |identificador|
  registrar_pelicula(identificador)
end

Y('no existe un visualizable con identificador {string}') do |identificador|
  catalogo = CatalogoDeVisualizables.new(RepositorioPeliculas.new, RepositorioSeries.new)
  expect(catalogo.buscar_con_identificador(identificador)).to be_nil
end

Cuando('la plataforma informa que el usuario con mail {string} visualizó el contenido {string}') do |email, identificador|
  post_json '/visualizaciones', { email: email, identificador: identificador }
end

Entonces('la operación es exitosa') do
  expect(last_response.status).to eq 201

  visualizacion = JSON.parse(last_response.body)
  expect(visualizacion['id']).not_to be_nil
  expect(visualizacion['usuario_id']).not_to be_nil
  expect(visualizacion['pelicula_id']).not_to be_nil
  expect(visualizacion['usuario']).to include('id', 'email', 'chat_id')
  expect(visualizacion['pelicula']).to include('id', 'identificador', 'titulo', 'anio', 'genero')
  expect(visualizacion['usuario']['id']).to eq visualizacion['usuario_id']
  expect(visualizacion['pelicula']['id']).to eq visualizacion['pelicula_id']
end

Entonces('la operación falla por visualizable inexistente') do
  expect(last_response.status).to eq 404
  expect(JSON.parse(last_response.body)['error']).to eq 'Visualizable inexistente'
end

Entonces('la operación falla por usuario no registrado') do
  expect(last_response.status).to eq 404
  expect(JSON.parse(last_response.body)['error']).to eq 'El usuario no está registrado'
end
