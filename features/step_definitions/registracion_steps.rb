FORMATO_MAIL = /\A[^\s@]+@[^\s@]+\.[^\s@]+\z/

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

Cuando('el usuario envía un mensaje') do
  @response = Faraday.get("/usuarios?chat_id=#{@chat_id}")
end

Entonces('el bot responde con el mensaje ' \
           '"Veo que aún no te registraste. Por favor antes de seguir, decime tu mail 👋 ✨"') do
  expect(@response.status).to eq 404
end
