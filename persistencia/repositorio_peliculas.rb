require_relative './abstract_repository'

class RepositorioPeliculas < AbstractRepository
  TIPO = 'pelicula'.freeze

  self.table_name = :contenidos
  self.model_class = 'Pelicula'

  def buscar_con_identificador(identificador)
    record = dataset.where(identificador: identificador).first
    return nil if record.nil?

    load_object(record)
  end

  protected

  # para que cuando buscas filtre por tipo (ventana abierta para cuando hayan más tipos)
  def dataset
    super.where(tipo: TIPO)
  end

  def load_object(a_hash)
    Pelicula.new(a_hash[:titulo],
                 a_hash[:identificador],
                 a_hash[:anio],
                 a_hash[:genero],
                 a_hash[:id])
  end

  def changeset(pelicula)
    {
      tipo: TIPO,
      titulo: pelicula.titulo,
      identificador: pelicula.identificador,
      anio: pelicula.anio,
      genero: pelicula.genero
    }
  end
end
