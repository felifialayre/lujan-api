require 'faraday'
require 'json'
require 'semantic_logger'
require_relative '../dominio/errores'
require_relative '../dominio/calificaciones/notificador'
require_relative '../dominio/calificaciones/pedido_de_calificacion'

class NotificadorTelegram < Notificador
  URL_BASE = 'https://api.telegram.org'.freeze
  PREFIJO_CALIFICACION = 'cal'.freeze
  MENSAJE_PEDIDO_CALIFICACION = '¿Qué te pareció lo que viste?'.freeze

  def initialize(token, url_base = URL_BASE, logger: SemanticLogger['NotificadorTelegram'])
    super()
    @token = token
    @url_base = url_base
    @conexion = Faraday.new do |faraday|
      faraday.response :logger, logger, headers: false, bodies: true, log_level: :info do |log|
        log.filter(%r{(/bot)[^/]+}, '\1[FILTRADO]')
      end
    end
  end

  def pedir_calificacion(pedido)
    respuesta = enviar_mensaje(pedido)
    raise ErrorAlNotificar unless respuesta.success?
  end

  private

  def enviar_mensaje(pedido)
    @conexion.post("#{@url_base}/bot#{@token}/sendMessage") do |request|
      request.headers['Content-Type'] = 'application/json'
      request.body = cuerpo(pedido).to_json
    end
  end

  def cuerpo(pedido)
    { chat_id: pedido.chat_id, text: texto(pedido), reply_markup: teclado(pedido) }
  end

  def texto(pedido)
    "#{MENSAJE_PEDIDO_CALIFICACION} 🎬 #{pedido.titulo}"
  end

  def teclado(pedido)
    { inline_keyboard: [botones(pedido)] }
  end

  def botones(pedido)
    pedido.opciones.map do |puntaje|
      { text: puntaje.etiqueta, callback_data: identificador_de(pedido, puntaje.valor) }
    end
  end

  def identificador_de(pedido, valor)
    "#{PREFIJO_CALIFICACION}:#{pedido.visualizacion_id}:#{valor}"
  end
end
