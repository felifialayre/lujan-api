require 'json'

def identificadores_en_mi_lista
  JSON.parse(last_response.body)['contenidos'].map { |contenido| contenido['identificador'] }
end

def expect_mi_lista_con(*identificadores)
  expect(last_response.status).to eq 200
  expect(identificadores_en_mi_lista).to contain_exactly(*identificadores)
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
