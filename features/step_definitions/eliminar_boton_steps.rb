PUNTAJES_DE_CALIFICACION = %w[1 2 3 4 5].freeze

Cuando('el cliente finaliza la visualización del contenido {string}') do |identificador|
  @visualizacion = finalizar_visualizacion(identificador)
end

Cuando('el cliente no responde el pedido de calificación') do
  expect(@notificador.ultimo_pedido).not_to be_nil
  @cantidad_de_pedidos_previa = @notificador.pedidos.size
end

Entonces('se le solicita calificar el contenido del 1 al 5') do
  pedido = @notificador.ultimo_pedido

  expect(pedido).not_to be_nil
  expect_pedido_de_la_visualizacion(pedido)
  expect(pedido.opciones.map(&:etiqueta)).to eq PUNTAJES_DE_CALIFICACION
end
