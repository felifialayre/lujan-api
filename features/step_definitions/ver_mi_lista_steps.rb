require 'json'

def identificadores_en_mi_lista
  JSON.parse(last_response.body)['contenidos'].map { |contenido| contenido['identificador'] }
end

Cuando('pido ver mi lista') do
  get "/usuarios/#{CHAT_ID_DE_PRUEBA}/lista"
end

Entonces('veo {string} y {string} en mi lista') do |primero, segundo|
  expect(last_response.status).to eq 200
  expect(identificadores_en_mi_lista).to contain_exactly(primero, segundo)
end
