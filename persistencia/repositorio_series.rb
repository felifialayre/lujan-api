require_relative './abstract_repository'
require_relative '../dominio/contenidos/series/serie'
require_relative '../dominio/contenidos/series/miniserie'
require_relative '../dominio/contenidos/series/temporada'
require_relative '../dominio/contenidos/series/capitulo'

class RepositorioSeries < AbstractRepository
  TIPO_MINISERIE = 'miniserie'.freeze

  self.table_name = :series
  self.model_class = 'Serie'

  def save(serie)
    super
    guardar_capitulos(serie)
    serie
  end

  def buscar_con_identificador(identificador)
    registro = dataset.where(identificador: identificador).first
    return nil unless registro

    load_object(registro)
  end

  def buscar_capitulo_con_identificador(identificador)
    registro = DB[:capitulos].where(identificador: identificador).first
    return nil unless registro

    cargar_capitulo(registro)
  end

  protected

  def load_object(a_hash)
    contenido = contenido_desde(a_hash)
    contenido.id = a_hash[:id]
    contenido.created_on = a_hash[:created_on]
    contenido.updated_on = a_hash[:updated_on]
    contenido
  end

  def changeset(serie)
    {
      titulo: serie.titulo,
      identificador: serie.identificador,
      anio: serie.anio,
      genero: serie.genero,
      tipo: serie.tipo.to_s
    }
  end

  private

  def contenido_desde(a_hash)
    if a_hash[:tipo] == TIPO_MINISERIE
      return Miniserie.new(a_hash[:titulo], a_hash[:identificador], a_hash[:anio],
                           a_hash[:genero], cargar_capitulos(a_hash[:id]))
    end

    Serie.new(a_hash[:titulo], a_hash[:identificador], a_hash[:anio],
              a_hash[:genero], cargar_temporadas(a_hash[:id]))
  end

  def registros_de_capitulos(serie_id)
    DB[:capitulos].where(serie_id: serie_id).order(:numero_temporada, :id).all
  end

  def cargar_capitulos(serie_id)
    registros_de_capitulos(serie_id).map { |registro| cargar_capitulo(registro) }
  end

  def cargar_temporadas(serie_id)
    registros_de_capitulos(serie_id).group_by { |capitulo| capitulo[:numero_temporada] }
                                    .map do |numero, capitulos|
      Temporada.new(numero, capitulos.map { |capitulo| cargar_capitulo(capitulo) })
    end
  end

  def cargar_capitulo(registro)
    capitulo = Capitulo.new(registro[:identificador], registro[:titulo])
    capitulo.created_on = registro[:created_on]
    capitulo
  end

  def guardar_capitulos(serie)
    DB[:capitulos].where(serie_id: serie.id).delete
    serie.temporadas.each do |temporada|
      temporada.capitulos.each do |capitulo|
        DB[:capitulos].insert(serie_id: serie.id,
                              numero_temporada: temporada.numero,
                              identificador: capitulo.identificador,
                              titulo: capitulo.titulo,
                              created_on: capitulo.created_on)
      end
    end
  end
end
