require 'rack'
require 'semantic_logger'
require 'uuid'

class LogMiddleware
  def initialize(app, logger = SemanticLogger['LogMiddleware'])
    @app = app
    @logger = logger
  end

  def call(env)
    correlation_id = Rack::Request.new(env).env['HTTP_CID'] || "cid:#{UUID.new.generate}"
    Thread.current[:cid] = correlation_id
    SemanticLogger.tagged(correlation_id) do
      registrar_request(Rack::Request.new(env))
      status, headers, body = @app.call(env)
      contenido = contenido_de(body)
      @logger.info("response: #{status} #{contenido}")
      [status, headers, [contenido]]
    end
  end

  private

  def registrar_request(request)
    linea = "request: #{request.request_method} #{request.fullpath} #{request.body&.read}"
    @logger.info(linea.strip)
  end

  def contenido_de(body)
    partes = []
    body.each { |parte| partes << parte }
    partes.join
  ensure
    body.close if body.respond_to?(:close)
  end
end
