require 'json'

def calificar_contenido(email, identificador, nota)
  post_json '/visualizaciones', { email: email, id_visualizable: identificador }
  expect(last_response.status).to eq 201
  visualizacion_id = JSON.parse(last_response.body)['id_visualizacion']
  post_json "/visualizaciones/#{visualizacion_id}/calificacion", { calificacion: nota }
  expect(last_response.status).to eq 200
end

def informe
  JSON.parse(last_response.body)
end

def registros
  informe['registros']
end

Dado('que existe la película con identificador {string}') do |identificador|
  registrar_pelicula(identificador)
end

Dado('que el cliente {string} calificó con {int} el contenido {string}') do |email, nota, identificador|
  calificar_contenido(email, identificador, nota)
end

Dado('que el cliente {string} calificó con {int} el capítulo {int} de {string}') do |email, nota, capitulo, identificador_serie|
  calificar_contenido(email, "#{identificador_serie}-t1-c#{capitulo}", nota)
end

Dado('que el cliente {string} no calificó el contenido {string}') do |email, identificador|
  calificadas = RepositorioVisualizaciones.new.all.select do |visualizacion|
    visualizacion.usuario.email == email &&
      visualizacion.visualizable.identificador == identificador && visualizacion.respondida?
  end
  expect(calificadas).to be_empty
end

Cuando('Netflix pide los likes y dislikes de la semana') do
  get '/likes-semanales'
end

Entonces('el informe considera el rango desde {string} hasta {string}') do |desde, hasta|
  expect(last_response.status).to eq 200
  expect(informe['desde']).to eq desde
  expect(informe['hasta']).to eq hasta
end

Entonces('el informe tiene exactamente {int} registro/registros') do |cantidad|
  expect(last_response.status).to eq 200
  expect(registros.size).to eq cantidad
end

Entonces('el informe contiene un registro para el contenido {string} con {int} like(s), {int} dislike(s) y {int} neutral(es)') do |contenido, likes, dislikes, neutrales|
  registro = registros.find { |uno| uno['id_contenido'] == contenido }
  expect(registro).to eq({ 'id_contenido' => contenido, 'likes' => likes,
                           'dislikes' => dislikes, 'neutral' => neutrales })
end

Entonces('el informe está vacío') do
  expect(last_response.status).to eq 200
  expect(registros).to be_empty
end
