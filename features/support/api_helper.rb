HEADERS_JSON = { 'CONTENT_TYPE' => 'application/json' }.freeze
CHAT_ID_DE_PRUEBA = 123

def post_json(path, cuerpo)
  post path, cuerpo.to_json, HEADERS_JSON
end

def registrar_usuario(email, chat_id = CHAT_ID_DE_PRUEBA)
  post_json '/usuarios', { email: email, chat_id: chat_id }
  expect(last_response.status).to eq 201
end

def registrar_pelicula(identificador)
  pelicula = { titulo: "Pelicula #{identificador}", id_contenido_visualizable: identificador,
               anio: 1999, genero: 'Ciencia ficción' }
  post_json '/peliculas', { peliculas: [pelicula] }
  expect(last_response.status).to eq 201
end
