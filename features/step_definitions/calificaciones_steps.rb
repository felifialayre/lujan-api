require 'json'
require_relative '../../doubles/notificador_en_memoria'

ETIQUETAS_DE_CALIFICACION = ['1', '2', '3', '4', '5', 'No calificar'].freeze

def inyectar_notificador(notificador)
  # para testing reemplazo al notificador real por un fake
  Sinatra::Application.set :sistema,
                           Sistema.new(RepositorioUsuarios.new, RepositorioPeliculas.new,
                                       RepositorioVisualizaciones.new, notificador)
end

Dado('que Telegram es avisado que el usuario finalizó la visualización de un contenido') do
  @email = 'juan@gmail.com'
  @identificador = 'pel-001'
  registrar_usuario(@email)
  registrar_pelicula(@identificador)
  @notificador = NotificadorEnMemoria.new
  inyectar_notificador(@notificador)

  post_json '/visualizaciones', { email: @email, identificador: @identificador }
  expect(last_response.status).to eq 201
  @visualizacion = JSON.parse(last_response.body)
end

Cuando('el bot envía el menú con los botones del 1 al 5 y la opción de no calificar') do
  @pedido = @notificador.ultimo_pedido
  expect(@pedido).not_to be_nil

  expect(@pedido.chat_id).to eq CHAT_ID_DE_PRUEBA
  expect(@pedido.visualizacion.id).to eq @visualizacion['id']
  expect(@pedido.opciones.keys).to eq ETIQUETAS_DE_CALIFICACION
end

Y('el usuario presiona el botón correspondiente a la opción {string}') do |etiqueta|
  @valor_elegido = @pedido.opciones.fetch(etiqueta)

  post_json "/visualizaciones/#{@visualizacion['id']}/calificacion",
            { calificacion: @valor_elegido }
end

Entonces(/^el bot responde con el mensaje "¡Calificación guardada! 🌟"$/) do
  expect(last_response.status).to eq 200
end

Y('la calificación se registra de forma exitosa') do
  visualizacion = RepositorioVisualizaciones.new.find(@visualizacion['id'])

  expect(visualizacion.calificacion).to eq @valor_elegido
end
