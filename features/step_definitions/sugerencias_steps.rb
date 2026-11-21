require 'json'

ParameterType(
  name: 'titulos',
  regexp: /"[^"]+"(?:(?:, | y )"[^"]+")*/,
  transformer: ->(texto) { texto.scan(/"([^"]+)"/).flatten }
)

def dar_likes(titulo, cantidad)
  @otros_clientes ||= 0
  cantidad.times do
    @otros_clientes += 1
    email = "cliente#{@otros_clientes}@test.com"
    registrar_usuario(email, CHAT_ID_DE_PRUEBA + @otros_clientes)
    calificar_contenido(email, identificador_de(titulo), 5)
  end
end

Dado('que soy un cliente registrado') do
  registrar_usuario('yo@test.com')
end

Dado('que {string} es una novedad') do |titulo|
  alta_de_pelicula(titulo, 'Drama', @proveedor_de_fecha.hoy.iso8601)
end

Dado('que {string} es el contenido con más likes de la semana') do |titulo|
  alta_de_pelicula(titulo, 'Drama', (@proveedor_de_fecha.hoy - 30).iso8601)
  dar_likes(titulo, 1)
end

Dado('que {string} es el contenido con más likes histórico') do |titulo|
  hace_un_mes = (@proveedor_de_fecha.hoy - 30).iso8601
  alta_de_pelicula(titulo, 'Drama', hace_un_mes)
  cargado_el(hace_un_mes) { dar_likes(titulo, 2) }
end

Cuando('pido una sugerencia') do
  get "/sugerencias?chat_id=#{CHAT_ID_DE_PRUEBA}"
end

Entonces('recibo las sugerencias {titulos}') do |titulos|
  expect(last_response.status).to eq 200
  recibidas = JSON.parse(last_response.body)['sugerencias'].map { |una| una['titulo'] }
  expect(recibidas).to match_array titulos
end
