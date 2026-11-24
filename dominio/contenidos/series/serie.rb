require_relative '../contenido_con_temporadas'
require_relative 'temporada'

class Serie < ContenidoConTemporadas
  def self.desde_datos(datos)
    temporadas = datos.datos_de_temporadas.map do |datos_temporada|
      Temporada.desde_datos(datos_temporada)
    end
    new(datos.titulo, datos.identificador, datos.anio, datos.genero, temporadas)
  end

  def tipo
    :serie
  end

  def miniserie?
    false
  end

  def agregar_capitulo_en_temporada(numero_temporada, capitulo)
    incorporar(numero_temporada, capitulo)
  end
end
