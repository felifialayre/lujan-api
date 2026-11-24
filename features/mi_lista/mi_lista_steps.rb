require 'json'

def agregar_a_mi_lista(identificador)
  post_json "/usuarios/#{CHAT_ID_DE_PRUEBA}/lista", { identificador: identificador }
end

def contenidos_de_mi_lista
  cliente = RepositorioUsuarios.new.buscar_con_chat_id(CHAT_ID_DE_PRUEBA)
  RepositorioMiLista.new.de_cliente(cliente).contenidos
end

def veces_en_mi_lista(identificador)
  contenidos_de_mi_lista.count { |contenido| contenido.identificador == identificador }
end

def expect_rechazo(status, error, motivo)
  expect(last_response.status).to eq status
  expect(JSON.parse(last_response.body)).to eq('error' => error, 'motivo' => motivo)
end

Cuando('agrego {string} a mi lista') do |identificador|
  agregar_a_mi_lista(identificador)
end

Entonces('{string} se agrega a mi lista') do |identificador|
  expect(last_response.status).to eq 201
  contenido = JSON.parse(last_response.body)
  expect(contenido['identificador']).to eq identificador
  expect(contenido.keys).to contain_exactly('identificador', 'titulo', 'tipo', 'genero')
  expect(veces_en_mi_lista(identificador)).to eq 1
end

Entonces('se me avisa que el contenido no existe') do
  expect_rechazo(422, 'El contenido no existe', 'contenido_inexistente')
end

Entonces('{string} no se agrega a mi lista') do |identificador|
  expect(veces_en_mi_lista(identificador)).to eq 0
end

Dado('que {string} ya está en mi lista') do |identificador|
  agregar_a_mi_lista(identificador)
  expect(last_response.status).to eq 201
end

Entonces('se me avisa que el contenido ya estaba en mi lista') do
  expect_rechazo(409, 'El contenido ya está en mi lista', 'contenido_ya_en_mi_lista')
end

Entonces('{string} está una sola vez en mi lista') do |identificador|
  expect(veces_en_mi_lista(identificador)).to eq 1
end

Entonces('se me avisa que ya vi el contenido') do
  expect_rechazo(409, 'El cliente ya vio el contenido', 'contenido_ya_visto')
end
