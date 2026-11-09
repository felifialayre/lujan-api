PASO_ENVIAR_PELICULA = 'envío la película {string} con identificador {string}, ' \
                       'año {string} y género {string}'.freeze
# tuve que ponerlo en una constante por rubocop....

Cuando(PASO_ENVIAR_PELICULA) do |titulo, identificador, anio, genero|
  pelicula = { titulo: titulo, identificador: identificador, anio: anio, genero: genero }
  request_body = { peliculas: [pelicula] }.to_json
  @response = Faraday.post('/peliculas', request_body, { 'Content-Type' => 'application/json' })
end

Entonces('el alta se da exitosamente') do
  expect(@response.status).to eq 201
end

Entonces('la película con identificador {string} está dada de alta') do |identificador|
  response = Faraday.get("/peliculas?identificador=#{identificador}")
  expect(response.status).to eq 200

  parsed_response = JSON.parse(response.body)
  expect(parsed_response['identificador']).to eq identificador
end
