require_relative '../../dominio/contenidos/series/miniserie'

def capitulos_de_la_miniserie(identificador, cantidad)
  (1..cantidad).map do |orden|
    { id_visualizable: "#{identificador}-t1-c#{orden}", titulo: "Capitulo #{orden}" }
  end
end

Dado('una miniserie con identificador {string}, título {string}, año {string} y género {string}') do
|identificador, titulo, anio, genero|
  @identificador_serie = identificador
  @miniserie = { identificador: identificador, titulo: titulo, anio: anio, genero: genero,
                 capitulos: [] }
end

Dado('con {int} capítulo/capítulos') do |cantidad|
  @miniserie[:capitulos] = capitulos_de_la_miniserie(@identificador_serie, cantidad)
end

Dado('que existe la miniserie con identificador {string} que tiene {int} capítulos') do
|identificador, cantidad|
  @identificador_serie = identificador
  post_json '/miniseries', { identificador: identificador, titulo: 'Miniserie existente',
                             anio: '2020', genero: 'Drama',
                             capitulos: capitulos_de_la_miniserie(identificador, cantidad) }
  expect(last_response.status).to eq 201
end

Cuando('envío la miniserie') do
  post_json '/miniseries', @miniserie
end

Entonces('el alta de la miniserie se da exitosamente') do
  expect(last_response.status).to eq 201
end

Entonces('el alta de la miniserie falla por límite de miniserie superado') do
  expect(last_response.status).to eq 400
  cuerpo = JSON.parse(last_response.body)
  expect(cuerpo['motivo']).to eq 'limite_de_miniserie_superado'
end

Entonces('la cantidad de miniseries dadas de alta es {int}') do |cantidad|
  miniseries = RepositorioSeries.new.all.select { |contenido| contenido.is_a?(Miniserie) }
  expect(miniseries.size).to eq cantidad
end

Cuando('agrego a la miniserie {string} un capítulo nuevo') do |identificador|
  @identificador_capitulo = "#{identificador}-t1-c-nuevo"
  post_json "/miniseries/#{identificador}/capitulos",
            { id_visualizable: @identificador_capitulo, titulo: 'Capitulo nuevo' }
end

Entonces('el agregado del capítulo falla por límite de miniserie superado') do
  expect(last_response.status).to eq 409
  cuerpo = JSON.parse(last_response.body)
  expect(cuerpo['motivo']).to eq 'limite_de_miniserie_superado'
end

Entonces('la miniserie {string} tiene {int} capítulos') do |identificador, cantidad|
  miniserie = RepositorioSeries.new.buscar_con_identificador(identificador)
  expect(miniserie.cantidad_de_capitulos).to eq cantidad
end
