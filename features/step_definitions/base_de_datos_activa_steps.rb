Dado('que la base de datos está disponible') do
  Sinatra::Application.set :estado_de_la_base, EstadoDeLaBase.new(DB)
end

Dado('que la base de datos no está disponible') do
  Sinatra::Application.set :estado_de_la_base, EstadoDeLaBase.new(BaseDeDatosCaida.new)
end

Cuando('pido el estado') do
  get '/health'
end

Entonces('devuelve ok') do
  expect(last_response.status).to eq 200
  expect(last_response.headers['Content-Type']).to eq 'application/json'
  expect(JSON.parse(last_response.body)).to eq('estado' => 'ok')
end

Entonces('devuelve error') do
  expect(last_response.status).to eq 503
  expect(last_response.headers['Content-Type']).to eq 'application/json'
  expect(JSON.parse(last_response.body)).to eq('error' => 'Servicio no disponible')
end
