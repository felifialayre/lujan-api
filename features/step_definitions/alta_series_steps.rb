def agregar_temporada(numero, cantidad_de_capitulos)
  capitulos = (1..cantidad_de_capitulos).map do |orden|
    { identificador: "#{@identificador_base}-t#{numero}-c#{orden}", titulo: "Capitulo #{orden}" }
  end
  @serie[:temporadas] << { numero: numero, capitulos: capitulos }
end

def esperar_tipo(tipo)
  cuerpo = JSON.parse(last_response.body)
  expect(cuerpo['tipo']).to eq tipo
end

Dado('una serie con identificador {string}, título {string}, año {string} y género {string}') do
|identificador, titulo, anio, genero|
  @identificador_base = identificador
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
