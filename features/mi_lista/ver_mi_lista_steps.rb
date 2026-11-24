require 'json'

CHAT_ID_DE_OTRO_CLIENTE = CHAT_ID_DE_PRUEBA + 1

def identificadores_en_mi_lista
  JSON.parse(last_response.body)['contenidos'].map { |contenido| contenido['identificador'] }
end

def expect_mi_lista_con(*identificadores)
  expect(last_response.status).to eq 200
  expect(identificadores_en_mi_lista).to contain_exactly(*identificadores)
end

Dado('que no hay nada en mi lista') do
  expect(contenidos_de_mi_lista).to be_empty
end

Dado('que otro cliente agregó {string} a su lista') do |identificador|
  registrar_usuario('otro@test.com', CHAT_ID_DE_OTRO_CLIENTE)
  post_json "/usuarios/#{CHAT_ID_DE_OTRO_CLIENTE}/lista", { identificador: identificador }
  expect(last_response.status).to eq 201
end

Cuando('pido ver mi lista') do
  get "/usuarios/#{CHAT_ID_DE_PRUEBA}/lista"
end

Entonces('veo {string} y {string} en mi lista') do |primero, segundo|
  expect_mi_lista_con(primero, segundo)
end

Entonces('veo {string}, {string} y {string} en mi lista') do |primero, segundo, tercero|
  expect_mi_lista_con(primero, segundo, tercero)
end

Entonces('veo {string} en mi lista') do |identificador|
  expect(last_response.status).to eq 200
  expect(identificadores_en_mi_lista).to include identificador
end

Entonces('no veo {string} en mi lista') do |identificador|
  expect(identificadores_en_mi_lista).not_to include identificador
end

Entonces('se me avisa que no hay nada en mi lista') do
  expect(last_response.status).to eq 200
  expect(identificadores_en_mi_lista).to be_empty
end
