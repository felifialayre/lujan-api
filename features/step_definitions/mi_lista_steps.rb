require 'json'

def id_del_cliente
  get "/usuarios?chat_id=#{CHAT_ID_DE_PRUEBA}"
  expect(last_response.status).to eq 200
  JSON.parse(last_response.body)['id']
end

def agregar_a_mi_lista(identificador)
  post_json "/usuarios/#{id_del_cliente}/lista", { identificador: identificador }
end

Cuando('agrego {string} a mi lista') do |identificador|
  agregar_a_mi_lista(identificador)
end

Entonces('{string} se agrega a mi lista') do |identificador|
  expect(last_response.status).to eq 201
  expect(JSON.parse(last_response.body)['identificador']).to eq identificador
end
