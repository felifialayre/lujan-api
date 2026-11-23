require 'json'

def agregar_a_mi_lista(identificador)
  post_json "/usuarios/#{CHAT_ID_DE_PRUEBA}/lista", { identificador: identificador }
end

def veces_en_mi_lista(identificador)
  cliente = RepositorioUsuarios.new.buscar_con_chat_id(CHAT_ID_DE_PRUEBA)
  RepositorioMiLista.new.de_cliente(cliente).contenidos.count do |contenido|
    contenido.identificador == identificador
  end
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
  expect(last_response.status).to eq 422
  expect(JSON.parse(last_response.body))
    .to eq('error' => 'El contenido no existe', 'motivo' => 'contenido_inexistente')
end

Entonces('{string} no se agrega a mi lista') do |identificador|
  expect(veces_en_mi_lista(identificador)).to eq 0
end

Dado('que {string} ya está en mi lista') do |identificador|
  agregar_a_mi_lista(identificador)
  expect(last_response.status).to eq 201
end

Entonces('se me avisa que el contenido ya estaba en mi lista') do
  expect(last_response.status).to eq 409
  expect(JSON.parse(last_response.body))
    .to eq('error' => 'El contenido ya está en mi lista', 'motivo' => 'contenido_ya_en_mi_lista')
end

Entonces('{string} está una sola vez en mi lista') do |identificador|
  expect(veces_en_mi_lista(identificador)).to eq 1
end

Entonces('se me avisa que ya vi el contenido') do
  expect(last_response.status).to eq 409
  expect(JSON.parse(last_response.body))
    .to eq('error' => 'El cliente ya vio el contenido', 'motivo' => 'contenido_ya_visto')
end
