require 'json'

ETIQUETAS_DE_CALIFICACION = ['1', '2', '3', '4', '5', 'No calificar'].freeze

def buscar_visualizacion(id = @visualizacion['id'])
  RepositorioVisualizaciones.new.find(id)
end

def finalizar_visualizacion(identificador)
  post_json '/visualizaciones', { email: @email, identificador: identificador }
  expect(last_response.status).to eq 201
  JSON.parse(last_response.body)
end

def responder_calificacion(valor)
  post_json "/visualizaciones/#{@visualizacion['id']}/calificacion", { calificacion: valor }
end

def expect_pedido_de_calificacion(pedido)
  expect(pedido).not_to be_nil
  expect_pedido_de_la_visualizacion(pedido)
  expect(pedido.opciones.keys).to eq ETIQUETAS_DE_CALIFICACION
end

def expect_pedido_de_la_visualizacion(pedido)
  expect(pedido.chat_id).to eq CHAT_ID_DE_PRUEBA
  expect(pedido.visualizacion.id).to eq @visualizacion['id']
end

# chat_id es único: el primer cliente usa CHAT_ID_DE_PRUEBA y los siguientes, otros
def siguiente_chat_id
  @clientes_registrados = (@clientes_registrados || 0) + 1
  CHAT_ID_DE_PRUEBA + @clientes_registrados - 1
end

Dado('que el cliente con mail {string} está registrado') do |email|
  @email = email
  registrar_usuario(email, siguiente_chat_id)
end

Dado('que el cliente finalizó la visualización del contenido {string}') do |identificador|
  @visualizacion = finalizar_visualizacion(identificador)
end

Cuando('el cliente finaliza nuevamente la visualización del contenido {string}') do |identificador|
  @cantidad_de_pedidos_previa = @notificador.pedidos.size
  @segunda_visualizacion = finalizar_visualizacion(identificador)
end

Y('se le solicita calificar el contenido del 1 al 5 o no calificar') do
  expect_pedido_de_calificacion(@notificador.ultimo_pedido)
end

Y('se le vuelve a solicitar calificar el contenido del 1 al 5 o no calificar') do
  expect(@notificador.pedidos.size).to eq 2
  expect_pedido_de_calificacion(@notificador.ultimo_pedido)
end

Entonces('no se le vuelve a solicitar calificar el contenido') do
  expect(@notificador.pedidos.size).to eq @cantidad_de_pedidos_previa
end

Cuando('el cliente elige la opción {string}') do |etiqueta|
  @valor_elegido = PedidoDeCalificacion::OPCIONES.fetch(etiqueta)
  responder_calificacion(@valor_elegido)
end

Cuando('el cliente responde con la opción inválida {string}') do |respuesta|
  valor = respuesta.match?(/\A-?\d+\z/) ? respuesta.to_i : respuesta
  responder_calificacion(valor)
end

Entonces('la calificación se registra de forma exitosa') do
  expect(last_response.status).to eq 200
  visualizacion = buscar_visualizacion

  expect(visualizacion.estado).to eq Calificacion::CALIFICADA
  expect(visualizacion.calificacion).to eq @valor_elegido
end

Entonces('la calificación se descarta') do
  expect(last_response.status).to eq 200
  visualizacion = buscar_visualizacion

  expect(visualizacion.estado).to eq Calificacion::DESCARTADA
  expect(visualizacion.calificacion).to be_nil
end

Entonces('la respuesta se registra de forma exitosa') do
  expect(last_response.status).to eq 200
end

Y('queda registrada la opción {string}') do |etiqueta|
  visualizacion = buscar_visualizacion

  if etiqueta == 'No calificar'
    expect(visualizacion.estado).to eq Calificacion::DESCARTADA
    expect(visualizacion.calificacion).to be_nil
  else
    expect(visualizacion.estado).to eq Calificacion::CALIFICADA
    expect(visualizacion.calificacion).to eq PedidoDeCalificacion::OPCIONES.fetch(etiqueta)
  end
end

Entonces('la respuesta es rechazada por opción inválida') do
  expect(last_response.status).to eq 400
end

Y('el contenido sigue pendiente de calificación') do
  visualizacion = buscar_visualizacion

  expect(visualizacion.estado).to eq Calificacion::PENDIENTE
  expect(visualizacion.calificacion).to be_nil
end
