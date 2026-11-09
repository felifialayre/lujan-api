Dado('que el usuario no está registrado en el sistema') do
  RepositorioUsuarios.new.delete_all
  @chat_id = 123
end

Dado('que el usuario ya está registrado en el sistema') do
  RepositorioUsuarios.new.delete_all
  @chat_id = 123
  @email = 'juan@test.com'
  post '/usuarios', { chat_id: @chat_id, email: @email }.to_json, 'CONTENT_TYPE' => 'application/json'
end

Dado('el bot le pidió que se registre') do
  @esperando_registro = true
end

Cuando('el usuario envía un mensaje') do
  @response = Faraday.get("/usuarios?chat_id=#{@chat_id}")
end

Cuando('ingreso el mail {string}') do |email|
  @email = email
  request_body = { chat_id: @chat_id, email: email }.to_json
  @response = Faraday.post('/usuarios', request_body, { 'Content-Type' => 'application/json' })
end

Entonces(/^el bot responde con el mensaje "Veo que aún no te registraste\..*"$/) do
  expect(@response.status).to eq 404
end

Entonces(/^el bot responde con el mensaje "¡Registrado exitosamente.*"$/) do
  expect(@response.status).to eq 201

  parsed_response = JSON.parse(@response.body)
  expect(parsed_response['email']).to eq @email
  expect(parsed_response['chat_id']).to eq @chat_id
end

Entonces(/^el bot responde con el mensaje "El mail debe tener formato.*"$/) do
  expect(@response.status).to eq 400

  parsed_response = JSON.parse(@response.body)
  expect(parsed_response['error']).to eq "El mail debe tener formato 'usuario@dominio.com'"
end

Entonces('el usuario queda registrado') do
  response = Faraday.get("/usuarios?chat_id=#{@chat_id}")
  expect(response.status).to eq 200

  parsed_response = JSON.parse(response.body)
  expect(parsed_response['email']).to eq @email
  expect(parsed_response['chat_id']).to eq @chat_id
end

Entonces('el usuario no queda registrado') do
  response = Faraday.get("/usuarios?chat_id=#{@chat_id}")
  expect(response.status).to eq 404
end

Entonces(/^el bot responde con el mensaje "¿Qué querés hacer hoy\?"$/) do
  expect(@response.status).to eq 200

  parsed_response = JSON.parse(@response.body)
  expect(parsed_response['email']).to eq @email
  expect(parsed_response['chat_id']).to eq @chat_id
end
