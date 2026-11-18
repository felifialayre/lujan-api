def agregar_temporada(numero, cantidad_de_capitulos)
  capitulos = (1..cantidad_de_capitulos).map do |orden|
    { identificador: "#{@identificador_serie}-t#{numero}-c#{orden}", titulo: "Capitulo #{orden}" }
  end
  @serie[:temporadas] << { numero: numero, capitulos: capitulos }
end

def esperar_tipo(tipo)
  serie = RepositorioSeries.new.buscar_con_identificador(@identificador_serie)
  expect(serie.miniserie?).to eq(tipo == 'miniserie')
end

Dado('una serie con identificador {string}, título {string}, año {string} y género {string}') do
|identificador, titulo, anio, genero|
  @identificador_serie = identificador
  @serie = { identificador: identificador, titulo: titulo, anio: anio, genero: genero,
             temporadas: [] }
end

Dado('con la temporada {int}, que tiene {int} capítulos') do |numero, cantidad_de_capitulos|
  agregar_temporada(numero, cantidad_de_capitulos)
end

Dado('con {int} temporadas y {int} capítulos') do |cantidad_de_temporadas, cantidad_de_capitulos|
  por_temporada = cantidad_de_capitulos / cantidad_de_temporadas
  sobrantes = cantidad_de_capitulos % cantidad_de_temporadas
  (1..cantidad_de_temporadas).each do |numero|
    capitulos = por_temporada
    capitulos += 1 if numero <= sobrantes
    agregar_temporada(numero, capitulos)
  end
end

Cuando('envío la serie') do
  post_json '/series', @serie
end

Entonces('el alta de la serie se da exitosamente') do
  expect(last_response.status).to eq 201
end

Entonces('se identifica como {string}') do |tipo|
  esperar_tipo(tipo)
end

Dado('sin el campo {string}') do |campo|
  @serie.delete(campo.to_sym)
end

Entonces('el alta de la serie falla') do
  expect(last_response.status).to eq 400
end

Entonces('el error indica que hay campos faltantes en la serie') do
  cuerpo = JSON.parse(last_response.body)
  expect(cuerpo['motivo']).to eq 'campos_faltantes'
end

Entonces('la cantidad de series dadas de alta es {int}') do |cantidad|
  expect(RepositorioSeries.new.all.size).to eq cantidad
end

Dado('que existe la serie con identificador {string}, título {string}, año {string} y género {string}') do
|identificador, titulo, anio, genero|
  post_json '/series', { identificador: identificador, titulo: titulo, anio: anio,
                         genero: genero, temporadas: [] }
  expect(last_response.status).to eq 201
end

Dado('que existe la serie con identificador {string} que tiene {int} capítulos con identificador {string} en la temporada {int}') do
|identificador, cantidad, identificador_capitulo, numero|
  capitulos = (1..cantidad).map do |orden|
    { identificador: identificador_capitulo, titulo: "Capitulo #{orden}" }
  end
  post_json '/series', { identificador: identificador, titulo: 'Serie existente', anio: '2017',
                         genero: 'Misterio',
                         temporadas: [{ numero: numero, capitulos: capitulos }] }
  expect(last_response.status).to eq 201
end

Dado('que existe la serie/miniserie con identificador {string} que tiene {int} capítulos en la temporada {int}') do
|identificador, cantidad, numero|
  @identificador_serie = identificador
  @serie = { identificador: identificador, titulo: 'Serie existente', anio: '2017',
             genero: 'Misterio', temporadas: [] }
  agregar_temporada(numero, cantidad)
  post_json '/series', @serie
  expect(last_response.status).to eq 201
end

Dado('con la temporada {int}, que tiene {int} capítulos con identificador {string}') do
|numero, cantidad, identificador_capitulo|
  capitulos = (1..cantidad).map do |orden|
    { identificador: identificador_capitulo, titulo: "Capitulo #{orden}" }
  end
  @serie[:temporadas] << { numero: numero, capitulos: capitulos }
end

Dado('con la temporada {int}, que tiene el capitulo con identificador {string}') do
|numero, identificador_capitulo|
  capitulos = [{ identificador: identificador_capitulo, titulo: 'Capitulo 1' }]
  @serie[:temporadas] << { numero: numero, capitulos: capitulos }
end

Entonces('el alta de la serie falla por identificador repetido') do
  expect(last_response.status).to eq 409
  cuerpo = JSON.parse(last_response.body)
  expect(cuerpo['motivo']).to eq 'identificador_existente'
end

Entonces('el alta de la serie falla por identificador de capítulo repetido') do
  expect(last_response.status).to eq 409
  cuerpo = JSON.parse(last_response.body)
  expect(cuerpo['motivo']).to eq 'capitulo_repetido'
end

Entonces('el alta de la serie falla por temporada repetida') do
  expect(last_response.status).to eq 409
  cuerpo = JSON.parse(last_response.body)
  expect(cuerpo['motivo']).to eq 'temporada_repetida'
end

def agregar_capitulo(identificador_serie, identificador_capitulo, numero)
  @identificador_capitulo = identificador_capitulo
  post_json "/series/#{identificador_serie}/temporadas/#{numero}/capitulos",
            { identificador: identificador_capitulo, titulo: 'Capitulo nuevo' }
end

Cuando('agrego a la serie {string} el capítulo {string} en la temporada {int}') do
|identificador_serie, identificador_capitulo, numero|
  agregar_capitulo(identificador_serie, identificador_capitulo, numero)
end

Cuando('agrego a la serie {string} un capitulo nuevo en la temporada {int}') do
|identificador_serie, numero|
  agregar_capitulo(identificador_serie, "#{identificador_serie}-nuevo", numero)
end

Entonces('la operación falla por identificador de capítulo repetido') do
  expect(last_response.status).to eq 409
  cuerpo = JSON.parse(last_response.body)
  expect(cuerpo['motivo']).to eq 'capitulo_repetido'
end

Entonces('la operación falla porque la serie no existe') do
  expect(last_response.status).to eq 404
  cuerpo = JSON.parse(last_response.body)
  expect(cuerpo['motivo']).to eq 'serie_inexistente'
end

Entonces('el capítulo se da de alta exitosamente') do
  expect(last_response.status).to eq 201
  capitulo = RepositorioSeries.new.buscar_capitulo_con_identificador(@identificador_capitulo)
  expect(capitulo).not_to be_nil
end

Entonces('la serie {string} tiene {int} temporadas') do |identificador, cantidad|
  serie = RepositorioSeries.new.buscar_con_identificador(identificador)
  expect(serie.temporadas.size).to eq cantidad
end
