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
  catalogo = Catalogo.desde_repositorios(RepositorioPeliculas.new, RepositorioSeries.new,
                                         @proveedor_de_fecha)
  expect(catalogo.buscar_visualizable_con_identificador(identificador)).to be_nil
end

Cuando('la plataforma informa que el usuario con mail {string} visualizó el contenido {string}') do |email, identificador|
  post_json '/visualizaciones', { email: email, id_visualizable: identificador }
end

Entonces('la operación es exitosa') do
  expect(last_response.status).to eq 201

  visualizacion = JSON.parse(last_response.body)
  expect(visualizacion['id_visualizacion']).not_to be_nil
  expect(visualizacion.keys).to contain_exactly('id_visualizacion', 'usuario', 'visualizable')
  expect(visualizacion['usuario']).to include('id_usuario', 'email', 'chat_id')
  expect(visualizacion['visualizable'].keys).to contain_exactly('id_visualizable', 'titulo')
end

Entonces('la operación falla por visualizable inexistente') do
  expect(last_response.status).to eq 404
  expect(JSON.parse(last_response.body)['error']).to eq 'Visualizable inexistente'
end

Entonces('la operación falla por usuario no registrado') do
  expect(last_response.status).to eq 404
  expect(JSON.parse(last_response.body)['error']).to eq 'El usuario no está registrado'
end
