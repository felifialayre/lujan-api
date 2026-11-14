require 'spec_helper'
require 'webmock/rspec'
require_relative '../../conectores/notificador_telegram'
require_relative '../../dominio/calificaciones/pedido_de_calificacion'
require_relative '../../dominio/visualizaciones/visualizacion'
require_relative '../../dominio/usuarios/usuario'
require_relative '../../dominio/contenidos/peliculas/pelicula'

describe NotificadorTelegram do
  let(:token) { 'fake_token' }
  let(:url_send_message) { "#{described_class::URL_BASE}/bot#{token}/sendMessage" }
  let(:usuario) { Usuario.new('juan@test.com', 123, 1) }
  let(:pelicula) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción', 2) }
  let(:visualizacion) { Visualizacion.new(usuario, pelicula, 10) }
  let(:pedido) { PedidoDeCalificacion.new(visualizacion) }
  let(:notificador) { described_class.new(token) }

  def stub_capturando_el_mensaje
    stub_request(:post, url_send_message).to_return do |request|
      @mensaje_enviado = JSON.parse(request.body)
      { status: 200, body: { ok: true }.to_json }
    end
  end

  def botones_enviados
    @mensaje_enviado.dig('reply_markup', 'inline_keyboard').first
  end

  it 'deberia pedirle la calificacion al chat del usuario que visualizo' do
    stub_request(:post, url_send_message).to_return(status: 200, body: { ok: true }.to_json)

    notificador.pedir_calificacion(pedido)

    expect(a_request(:post, url_send_message)
      .with(body: hash_including({ 'chat_id' => 123 }))).to have_been_made
  end

  it 'deberia preguntar mencionando el titulo de la pelicula' do
    stub_request(:post, url_send_message).to_return(status: 200, body: { ok: true }.to_json)

    notificador.pedir_calificacion(pedido)

    expect(a_request(:post, url_send_message)
      .with(body: hash_including({ 'text' => '¿Qué te pareció lo que viste? 🎬 Matrix' })))
      .to have_been_made
  end

  it 'deberia ofrecer un boton por cada opcion del pedido' do
    stub_capturando_el_mensaje

    notificador.pedir_calificacion(pedido)

    etiquetas = botones_enviados.map { |boton| boton['text'] }
    expect(etiquetas).to eq ['1', '2', '3', '4', '5', 'No calificar']
  end

  it 'deberia identificar en cada boton la visualizacion y el valor elegido' do
    stub_capturando_el_mensaje

    notificador.pedir_calificacion(pedido)

    identificadores = botones_enviados.map { |boton| boton['callback_data'] }
    expect(identificadores).to eq ['cal:10:1', 'cal:10:2', 'cal:10:3',
                                   'cal:10:4', 'cal:10:5', 'cal:10:no']
  end

  it 'deberia avisar cuando Telegram rechaza el mensaje' do
    stub_request(:post, url_send_message).to_return(status: 400, body: { ok: false }.to_json)

    expect { notificador.pedir_calificacion(pedido) }.to raise_error(ErrorAlNotificar)
  end
end
