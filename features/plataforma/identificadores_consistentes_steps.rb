require 'json'

Cuando('envío la película {string} con id_contenido_visualizable {string}, año {string} y género {string}') do
|titulo, id_contenido_visualizable, anio, genero|
  pelicula = { titulo: titulo, id_contenido_visualizable: id_contenido_visualizable,
               anio: anio, genero: genero }
  @response = enviar_lote([pelicula])
end

Entonces('la respuesta informa la película registrada con id_contenido_visualizable {string}') do
|id_contenido_visualizable|
  registradas = JSON.parse(@response.body)['registradas']
  expect(registradas).to include({ 'id_contenido_visualizable' => id_contenido_visualizable })
end

Entonces('la respuesta no informa el campo {string}') do |campo|
  cuerpo = JSON.parse(@response.body)
  informados = cuerpo.fetch('registradas', [cuerpo])
  campos = informados.flat_map(&:keys)
  expect(campos).not_to include(campo)
end
