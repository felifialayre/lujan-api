require 'json'

def url_send_message_telegram
  "https://api.telegram.org/bot#{ENV['TELEGRAM_TOKEN']}/sendMessage"
end

def crear_contexto_para_calificar
  @email = 'juan@gmail.com'
  @identificador = 'pel-001'
  @chat_id = 123
  crear_usuario_visualizacion(@email)
  crear_pelicula_visualizacion(@identificador)
end

Dado('que Telegram es avisado que el usuario finalizó la visualización de un contenido') do
  crear_contexto_para_calificar
  @pedido_telegram = nil
  stub_request(:post, url_send_message_telegram).to_return do |request|
    @pedido_telegram = request
    { status: 200, body: { ok: true }.to_json, headers: { 'Content-Type' => 'application/json' } }
  end

  request_body = { email: @email, identificador: @identificador }.to_json
  @response = Faraday.post('/visualizaciones', request_body, { 'Content-Type' => 'application/json' })
  expect(@response.status).to eq 201
  @visualizacion = JSON.parse(@response.body)
end

Cuando('el bot envía el menú con los botones del 1 al 5 y la opción de no calificar') do
  expect(@pedido_telegram).not_to be_nil

  body = JSON.parse(@pedido_telegram.body)
  expect(body['chat_id']).to eq @chat_id
  expect(body['text']).to include(@identificador)

  opciones = body.dig('reply_markup', 'inline_keyboard').flatten
  expect(opciones.map { |opcion| opcion['text'] })
    .to eq ['1', '2', '3', '4', '5', 'No calificar']
  expect(opciones.map { |opcion| opcion['callback_data'] })
    .to eq (1..5).map { |valor| "cal:#{@visualizacion['id']}:#{valor}" }
                 .append("cal:#{@visualizacion['id']}:no")
end

Y('el usuario presiona el botón correspondiente a la opción {int}') do |opcion|
  @calificacion = opcion
  request_body = { calificacion: @calificacion }.to_json
  @response_calificacion = Faraday.post("/visualizaciones/#{@visualizacion['id']}/calificacion",
                                        request_body,
                                        { 'Content-Type' => 'application/json' })
end

Entonces(/^el bot responde con el mensaje "¡Calificación guardada! 🌟"$/) do
  expect(@response_calificacion.status).to eq 200
end

Y('la calificación se registra de forma exitosa') do
  # Buscar la calificacion en la BD y revisar si @calificacion == calificacion_persistida
end
