require_relative './abstract_repository'

class RepositorioPeliculas < AbstractRepository
  self.table_name = :peliculas
  self.model_class = 'Pelicula'

  def buscar_con_identificador(identificador)
    record = dataset.where(identificador: identificador).first
    return nil if record.nil?

    load_object(record)
  end

  protected

  def load_object(a_hash)
    pelicula = Pelicula.new(a_hash[:titulo],
                            a_hash[:identificador],
                            a_hash[:anio],
                            a_hash[:genero],
                            a_hash[:id])
    pelicula.created_on = a_hash[:created_on]
    pelicula.updated_on = a_hash[:updated_on]
    pelicula
  end

  def insert_changeset(pelicula)
    changeset_with_timestamps(pelicula)
  end

  def changeset(pelicula)
    {
      titulo: pelicula.titulo,
      identificador: pelicula.identificador,
      anio: pelicula.anio,
      genero: pelicula.genero
    }
  end
end
