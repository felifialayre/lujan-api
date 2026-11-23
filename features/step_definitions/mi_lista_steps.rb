require 'json'

def agregar_a_mi_lista(identificador)
  post_json "/usuarios/#{CHAT_ID_DE_PRUEBA}/lista", { identificador: identificador }
end

Cuando('agrego {string} a mi lista') do |identificador|
  agregar_a_mi_lista(identificador)
end

Entonces('{string} se agrega a mi lista') do |identificador|
  expect(last_response.status).to eq 201
  contenido = JSON.parse(last_response.body)
  expect(contenido['identificador']).to eq identificador
  expect(contenido.keys).to contain_exactly('identificador', 'titulo', 'tipo', 'genero')
end
