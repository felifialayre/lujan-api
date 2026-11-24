require 'json'

# contrato a codear:
# InformacionDeOmdb.new(director, idioma_original, duracion, temporadas, episodios)
CAMPOS_DE_OMDB = %w[director idioma_original duracion temporadas episodios].freeze

def detalle
  JSON.parse(last_response.body)
end

def alta_de_contenido(titulo, genero, temporadas = nil, capitulos = nil)
  fecha = @proveedor_de_fecha.hoy.to_s
  return alta_de_pelicula(titulo, genero, fecha) if temporadas.nil?

  alta_de_serie(titulo, genero, fecha, temporadas, capitulos)
end

def omdb_tiene(titulo, informacion)
  @proveedor_de_detalles.informacion_para(titulo, informacion)
end

Dado('que existe la película {string} de género {string}') do |titulo, genero|
  alta_de_contenido(titulo, genero)
end

Dado('que existe la serie {string} de género {string}') do |titulo, genero|
  alta_de_contenido(titulo, genero, 2, 5)
end

Dado('que existe la miniserie {string} de género {string}') do |titulo, genero|
  alta_de_miniserie(titulo, genero, @proveedor_de_fecha.hoy.to_s, 7)
end

Dado('que OMDB tiene para {string} el director {string}, el idioma original {string} y la duración {string}') do |titulo, director, idioma, duracion|
  omdb_tiene(titulo, InformacionDeOmdb.new(director, idioma, duracion, nil, nil))
end

Dado('que OMDB tiene para {string} el director {string}, el idioma original {string}, {int} temporada/temporadas y {int} episodios') do |titulo, director, idioma, temporadas, episodios|
  omdb_tiene(titulo, InformacionDeOmdb.new(director, idioma, nil, temporadas, episodios))
end

Dado('que OMDB tiene para {string} solamente el director {string}') do |titulo, director|
  omdb_tiene(titulo, InformacionDeOmdb.new(director, nil, nil, nil, nil))
end

Dado('que OMDB tiene para {string} solamente {int} temporadas') do |titulo, temporadas|
  omdb_tiene(titulo, InformacionDeOmdb.new(nil, nil, nil, temporadas, nil))
end

Dado('que OMDB no tiene información de {string}') do |titulo|
  omdb_tiene(titulo, InformacionDeOmdb.vacia)
end

Dado('que OMDB no está disponible') do
  @proveedor_de_detalles.caerse
end

Cuando('el cliente pide los detalles de {string}') do |titulo|
  get "/contenidos/#{identificador_de(titulo)}"
end

Entonces('se le muestran los detalles de {string} de tipo {string} y género {string}') do |titulo, tipo, genero|
  expect(last_response.status).to eq 200
  expect(detalle['titulo']).to eq titulo
  expect(detalle['tipo']).to eq tipo
  expect(detalle['genero']).to eq genero
end

Entonces('se le muestra el director {string}') do |director|
  expect(detalle['director']).to eq director
end

Entonces('se le muestra el idioma original {string}') do |idioma|
  expect(detalle['idioma_original']).to eq idioma
end

Entonces('se le muestra la duración {string}') do |duracion|
  expect(detalle['duracion']).to eq duracion
end

Entonces('se le muestran {int} temporada/temporadas y {int} episodios') do |temporadas, episodios|
  expect(detalle['temporadas']).to eq temporadas
  expect(detalle['episodios']).to eq episodios
end

Entonces('se le muestran {int} temporada/temporadas') do |temporadas|
  expect(detalle['temporadas']).to eq temporadas
end

Entonces('no se le muestra el idioma original') do
  expect(detalle).not_to have_key 'idioma_original'
end

Entonces('no se le muestra la duración') do
  expect(detalle).not_to have_key 'duracion'
end

Entonces('no se le muestra la cantidad de episodios') do
  expect(detalle).not_to have_key 'episodios'
end

Entonces('se le avisa {string}') do |_mensaje|
  expect(detalle.keys).not_to include(*CAMPOS_DE_OMDB)
end
