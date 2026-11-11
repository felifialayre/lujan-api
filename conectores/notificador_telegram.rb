require 'faraday'
require 'json'
require_relative '../dominio/calificaciones/notificador'
require_relative '../dominio/calificaciones/pedido_de_calificacion'

class NotificadorTelegram < Notificador
  URL_BASE = 'https://api.telegram.org'.freeze
  MENSAJE_PEDIDO_CALIFICACION = '¿Qué te pareció lo que viste?'.freeze

  def initialize(token, url_base = URL_BASE)
    super()
    @token = token
    @url_base = url_base
  end

  def pedir_calificacion(pedido)
    Faraday.post("#{@url_base}/bot#{@token}/sendMessage") do |request|
      request.headers['Content-Type'] = 'application/json'
      request.body = { chat_id: pedido.chat_id, text: MENSAJE_PEDIDO_CALIFICACION }.to_json
    end
  end
end
