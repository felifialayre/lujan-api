require 'json'

def dar_likes(titulo, cantidad)
  @otros_clientes ||= 0
  cantidad.times do
    @otros_clientes += 1
    email = "cliente#{@otros_clientes}@test.com"
    registrar_usuario(email, CHAT_ID_DE_PRUEBA + @otros_clientes)
    calificar_contenido(email, identificador_de(titulo), 5)
  end
end

def cargar_contenido(titulo, fecha)
  @cargados ||= []
  return if @cargados.include?(titulo)

  alta_de_pelicula(titulo, 'Drama', fecha)
  @cargados << titulo
end

def cargar_novedades(titulos)
  titulos.each { |titulo| cargar_contenido(titulo, @proveedor_de_fecha.hoy.iso8601) }
end

def ver(titulo)
  post_json '/visualizaciones', { email: 'yo@test.com', id_visualizable: identificador_de(titulo) }
  expect(last_response.status).to eq 201
end

def titulos_sugeridos
  JSON.parse(last_response.body)['sugerencias'].map { |sugerencia| sugerencia['titulo'] }
end

Dado('que soy un cliente registrado') do
  registrar_usuario('yo@test.com')
end

Dado('que {string} es una novedad') do |titulo|
  cargar_contenido(titulo, @proveedor_de_fecha.hoy.iso8601)
end

Dado('que {string} y {string} son novedades') do |primero, segundo|
  cargar_novedades([primero, segundo])
end

Dado('que {string}, {string} y {string} son novedades') do |primero, segundo, tercero|
  cargar_novedades([primero, segundo, tercero])
end

Dado('que no hay calificaciones') do
  expect(RepositorioVisualizaciones.new.calificadas).to be_empty
end

Dado('que no hay calificaciones en la semana') do
  semana = Semana.terminada_el(@proveedor_de_fecha.hoy)
  calificadas = RepositorioVisualizaciones.new.calificadas
  expect(calificadas.select { |una| semana.incluye?(una.fecha_de_calificacion) }).to be_empty
end

Dado('que {string} es el contenido con más likes de la semana') do |titulo|
  cargar_contenido(titulo, (@proveedor_de_fecha.hoy - 30).iso8601)
  dar_likes(titulo, 3)
end

Dado('que {string} es el contenido con más likes histórico') do |titulo|
  hace_un_mes = (@proveedor_de_fecha.hoy - 30).iso8601
  cargar_contenido(titulo, hace_un_mes)
  cargado_el(hace_un_mes) { dar_likes(titulo, 5) }
end

Dado('que {string} es el segundo contenido con más likes de la semana') do |titulo|
  cargar_contenido(titulo, (@proveedor_de_fecha.hoy - 30).iso8601)
  dar_likes(titulo, 2)
end

Dado('que {string} y {string} son los únicos contenidos con likes') do |primero, segundo|
  hace_un_mes = (@proveedor_de_fecha.hoy - 30).iso8601
  [primero, segundo].each do |titulo|
    cargar_contenido(titulo, hace_un_mes)
    cargado_el(hace_un_mes) { dar_likes(titulo, 1) }
  end
end

Dado('que ya vi {string}') do |titulo|
  ver(titulo)
end

Dado('que ya vi {string} y {string}') do |primero, segundo|
  ver(primero)
  ver(segundo)
end

Dado('que ya vi todos los contenidos con likes') do
  hace_un_mes = (@proveedor_de_fecha.hoy - 30).iso8601
  cargar_contenido('Dark', hace_un_mes)
  cargado_el(hace_un_mes) { dar_likes('Dark', 1) }
  ver('Dark')
end

Dado('que ya vi todas las novedades') do
  cargar_novedades(['Stranger'])
  ver('Stranger')
end

Cuando('pido una sugerencia') do
  get "/sugerencias?chat_id=#{CHAT_ID_DE_PRUEBA}"
end

Entonces('recibo las sugerencias {string}, {string} y {string}') do |primero, segundo, tercero|
  expect(last_response.status).to eq 200
  expect(titulos_sugeridos).to match_array [primero, segundo, tercero]
end

Entonces('entre las sugerencias está {string}') do |titulo|
  expect(last_response.status).to eq 200
  expect(titulos_sugeridos).to include titulo
end

Entonces('entre las sugerencias no está {string}') do |titulo|
  expect(titulos_sugeridos).not_to include titulo
end

Entonces('recibo {int} sugerencias distintas') do |cantidad|
  expect(last_response.status).to eq 200
  expect(titulos_sugeridos.size).to eq cantidad
  expect(titulos_sugeridos.uniq.size).to eq cantidad
end

Entonces('entre las sugerencias están {string}, {string} y {string}') do |primero, segundo, tercero|
  [primero, segundo, tercero].each { |titulo| expect(titulos_sugeridos).to include titulo }
end

Entonces('recibo el aviso {string}') do |_aviso|
  expect(last_response.status).to eq 200
  expect(titulos_sugeridos).to be_empty
end
