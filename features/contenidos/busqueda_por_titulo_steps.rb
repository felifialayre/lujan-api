require 'cgi'
require 'json'

def resultados
  JSON.parse(last_response.body)['contenidos'].to_a
end

def resultado(titulo)
  resultados.find { |contenido| contenido['titulo'] == titulo }
end

Cuando('el cliente busca el título {string}') do |titulo|
  # CGI.escape para que la request se pueda formar con tildes
  get "/contenidos?titulo=#{CGI.escape(titulo)}&chat_id=#{CHAT_ID_DE_PRUEBA}"
end

Entonces('se le muestra/muestran {int} resultado/resultados') do |cantidad|
  expect(last_response.status).to eq 200
  expect(resultados.size).to eq cantidad
end

Entonces('se le muestra el resultado {string} de tipo {string} y género {string}') do |titulo, tipo, genero|
  resultado_mostrado = resultado(titulo)
  expect(resultado_mostrado).not_to be_nil
  expect(resultado_mostrado['tipo']).to eq tipo
  expect(resultado_mostrado['genero']).to eq genero
end

Entonces('no se le muestra el resultado {string}') do |titulo|
  expect(resultados.map { |contenido| contenido['titulo'] }).not_to include titulo
end

Entonces('se le informa que la plataforma no tiene ese título') do
  expect(last_response.status).to eq 200
  expect(resultados).to be_empty
end

Entonces('no se le muestran resultados') do
  expect(resultados).to be_empty
end

Cuando('el cliente busca sin indicar un título') do
  get "/contenidos?chat_id=#{CHAT_ID_DE_PRUEBA}"
end

Entonces('se rechaza la búsqueda') do
  expect(last_response.status).to eq 400
  expect(JSON.parse(last_response.body)['motivo']).to eq 'titulo_faltante'
end
