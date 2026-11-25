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
      status, headers, body = @app.call(env)
      contenido = contenido_de(body)
      @logger.info("response: #{status} #{contenido}")
      [status, headers, [contenido]]
    end
  end

  private

  def contenido_de(body)
    partes = []
    body.each { |parte| partes << parte }
    partes.join
  ensure
    body.close if body.respond_to?(:close)
  end
end
