CHAT_ID_NO_REGISTRADO = 999

def sacar_de_mi_lista(identificador, chat_id = CHAT_ID_DE_PRUEBA)
  delete "/usuarios/#{chat_id}/lista/#{identificador}"
end

def expect_sacado
  expect(last_response.status).to eq 204
  expect(last_response.body).to be_empty
end

Cuando('saco {string} de mi lista') do |identificador|
  sacar_de_mi_lista(identificador)
end

Dado('que saqué {string} de mi lista') do |identificador|
  sacar_de_mi_lista(identificador)
  expect_sacado
end

Cuando('un cliente no registrado saca {string} de su lista') do |identificador|
  sacar_de_mi_lista(identificador, CHAT_ID_NO_REGISTRADO)
end

Entonces('la operación de sacar es exitosa') do
  expect_sacado
end

Entonces('mi lista tiene solo {string}') do |identificador|
  expect_sacado
  expect(contenidos_de_mi_lista.map(&:identificador)).to eq [identificador]
end

Entonces('mi lista queda vacía') do
  expect_sacado
  expect(contenidos_de_mi_lista).to be_empty
end
