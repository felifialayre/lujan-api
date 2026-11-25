require 'spec_helper'
require 'logger'
require 'stringio'
require_relative '../../config/middleware'

describe LogMiddleware do
  let(:log) { StringIO.new }
  let(:logger) { Logger.new(log) }
  let(:respuesta) { [200, { 'Content-Type' => 'application/json' }, ['{"version":"1.1.0"}']] }
  let(:app) { ->(_env) { respuesta } }
  let(:middleware) { described_class.new(app, logger) }

  it 'deberia registrar el status y el body de la respuesta' do
    middleware.call(Rack::MockRequest.env_for('/version'))

    expect(log.string).to include('response: 200 {"version":"1.1.0"}')
  end

  it 'deberia registrar el metodo y la ruta con sus parametros del request' do
    middleware.call(Rack::MockRequest.env_for('/contenidos?titulo=matrix&chat_id=1'))

    expect(log.string).to include('request: GET /contenidos?titulo=matrix&chat_id=1')
  end

  it 'deberia registrar el body del request' do
    env = Rack::MockRequest.env_for('/usuarios', method: 'POST', input: '{"email":"juan@test.com"}')

    middleware.call(env)

    expect(log.string).to include('request: POST /usuarios {"email":"juan@test.com"}')
  end

  it 'deberia cerrar el body de la respuesta de la app' do
    body = Rack::BodyProxy.new(['{}']) {}
    described_class.new(->(_env) { [200, {}, body] }, logger).call(Rack::MockRequest.env_for('/'))

    expect(body).to be_closed
  end
end
