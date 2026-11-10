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
    Pelicula.new(a_hash[:titulo],
                 a_hash[:identificador],
                 a_hash[:anio],
                 a_hash[:genero],
                 a_hash[:id])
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
