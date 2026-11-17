require_relative './abstract_repository'
require_relative '../dominio/contenidos/series/serie'
require_relative '../dominio/contenidos/series/temporada'
require_relative '../dominio/contenidos/series/capitulo'

class RepositorioSeries < AbstractRepository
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
    serie = Serie.new(a_hash[:titulo], a_hash[:identificador], a_hash[:anio],
                      a_hash[:genero], cargar_temporadas(a_hash[:id]))
    serie.id = a_hash[:id]
    serie.created_on = a_hash[:created_on]
    serie.updated_on = a_hash[:updated_on]
    serie
  end

  def insert_changeset(serie)
    changeset_with_timestamps(serie)
  end

  def changeset(serie)
    {
      titulo: serie.titulo,
      identificador: serie.identificador,
      anio: serie.anio,
      genero: serie.genero
    }
  end

  private

  def cargar_temporadas(serie_id)
    registros = DB[:capitulos].where(serie_id: serie_id).order(:numero_temporada, :id).all
    registros.group_by { |capitulo| capitulo[:numero_temporada] }.map do |numero, capitulos|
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
                              created_on: capitulo.created_on || Date.today)
      end
    end
  end
end
