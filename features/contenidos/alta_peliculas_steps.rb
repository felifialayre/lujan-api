def enviar_lote(peliculas)
  Faraday.post('/peliculas', { peliculas: peliculas }.to_json,
               { 'Content-Type' => 'application/json' })
end

def pelicula_valida(numero)
  { titulo: "Pelicula #{numero}", id_contenido_visualizable: format('nf-%04d', numero),
    anio: 1999, genero: 'Ciencia ficción' }
end

Dado('un lote de {int} películas válidas') do |cantidad|
  @lote = (1..cantidad).map { |numero| pelicula_valida(numero) }
end

Dado('el lote incluye la película {string} sin el campo {string}') do |identificador, campo|
  pelicula = pelicula_valida(@lote.size + 1).merge(id_contenido_visualizable: identificador)
  pelicula.delete(campo.to_sym)
  @lote << pelicula
end

Dado('que existe la película {string} con identificador {string}') do |titulo, identificador|
  pelicula = { titulo: titulo, id_contenido_visualizable: identificador, anio: 1999,
               genero: 'Ciencia ficción' }
  response = enviar_lote([pelicula])
  expect(response.status).to eq 201
end

Cuando('envío la película {string} con identificador {string}, año {string} y género {string}') do
|titulo, identificador, anio, genero|

  pelicula = { titulo: titulo, id_contenido_visualizable: identificador, anio: anio,
               genero: genero }
  @response = enviar_lote([pelicula])
end

Dado('un lote vacío') do
  @lote = []
end

Dado('un lote con una película {string} sin el campo {string}') do |identificador, campo|
  pelicula = pelicula_valida(1).merge(id_contenido_visualizable: identificador)
  pelicula.delete(campo.to_sym)
  @lote = [pelicula]
end

Dado('un lote con películas válidas de identificadores {string}, {string} y {string}') do
|identificador1, identificador2, identificador3|
  identificadores = [identificador1, identificador2, identificador3]
  @lote = identificadores.each_with_index.map do |identificador, indice|
    pelicula_valida(indice + 1).merge(id_contenido_visualizable: identificador)
  end
end

Cuando('envío el lote') do
  @response = enviar_lote(@lote)
end

Entonces('el alta se da exitosamente') do
  expect(@response.status).to eq 201
end

Entonces('el alta es parcial') do
  expect(@response.status).to eq 201
end

Entonces('la película con identificador {string} está dada de alta') do |identificador|
  response = Faraday.get("/peliculas?id_contenido_visualizable=#{identificador}")
  expect(response.status).to eq 200

  parsed_response = JSON.parse(response.body)
  expect(parsed_response['id_contenido_visualizable']).to eq identificador
end

Entonces('la cantidad de películas dadas de alta es {int}') do |cantidad|
  expect(RepositorioPeliculas.new.all.size).to eq cantidad
end

Entonces('el alta falla') do
  expect(@response.status).to eq 400
  expect(RepositorioPeliculas.new.all).to be_empty
end

Entonces('la respuesta tiene código {int}') do |codigo|
  expect(@response.status).to eq codigo
end

Entonces('el error indica que se superó el máximo de {int} películas') do |maximo|
  parsed_response = JSON.parse(@response.body)
  expect(parsed_response['error'])
    .to eq "No se pueden dar de alta más de #{maximo} películas en un lote"
end

Entonces('el error indica que hay campos faltantes') do
  parsed_response = JSON.parse(@response.body)
  expect(parsed_response['rechazadas'])
    .to include(a_hash_including('motivo' => 'campos_faltantes'))
end

Entonces('la respuesta indica que no se procesó la película {string} por identificador repetido') do
|identificador|
  parsed_response = JSON.parse(@response.body)
  expect(parsed_response['rechazadas'])
    .to include(a_hash_including('id_contenido_visualizable' => identificador,
                                 'motivo' => 'identificador_repetido'))
end

Entonces('la respuesta indica que no se procesó la película {string} por campos faltantes') do
|identificador|
  parsed_response = JSON.parse(@response.body)
  expect(parsed_response['rechazadas'])
    .to include(a_hash_including('id_contenido_visualizable' => identificador,
                                 'motivo' => 'campos_faltantes'))
end
