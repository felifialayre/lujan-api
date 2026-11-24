require_relative './abstract_repository'
require_relative './repositorio_usuarios'
require_relative './repositorio_peliculas'
require_relative './repositorio_series'
require_relative '../dominio/mi_lista/mi_lista'

class RepositorioMiLista < AbstractRepository
  self.table_name = :listas
  self.model_class = 'MiLista'

  def initialize(repositorio_usuarios = RepositorioUsuarios.new,
                 repositorio_peliculas = RepositorioPeliculas.new,
                 repositorio_series = RepositorioSeries.new)
    super()
    @repositorio_usuarios = repositorio_usuarios
    @repositorio_peliculas = repositorio_peliculas
    @repositorio_series = repositorio_series
  end

  def save(mi_lista)
    super
    guardar_contenidos(mi_lista)
    mi_lista
  end

  def de_cliente(cliente)
    registro = dataset.where(usuario_id: cliente.id).first
    return MiLista.new(cliente) if registro.nil?

    load_object(registro)
  end

  protected

  def load_object(a_hash)
    mi_lista = MiLista.new(@repositorio_usuarios.find(a_hash[:usuario_id]),
                           cargar_contenidos(a_hash[:id]), a_hash[:id])
    mi_lista.created_on = a_hash[:created_on]
    mi_lista
  end

  def changeset(mi_lista)
    { usuario_id: mi_lista.cliente.id }
  end

  private

  def contenidos_en_listas
    DB[:contenidos_en_listas]
  end

  def cargar_contenidos(lista_id)
    contenidos_en_listas.where(lista_id: lista_id).select_map(:identificador_contenido)
                        .map { |identificador| buscar_contenido(identificador) }
  end

  def buscar_contenido(identificador)
    @repositorio_peliculas.buscar_con_identificador(identificador) ||
      @repositorio_series.buscar_con_identificador(identificador)
  end

  def guardar_contenidos(mi_lista)
    borrar_sacados(mi_lista)
    guardados = contenidos_en_listas.where(lista_id: mi_lista.id)
                                    .select_map(:identificador_contenido)
    nuevos = mi_lista.contenidos.reject { |contenido| guardados.include?(contenido.identificador) }
    contenidos_en_listas.multi_insert(nuevos.map do |contenido|
      { lista_id: mi_lista.id, identificador_contenido: contenido.identificador,
        created_on: Date.today }
    end)
  end

  def borrar_sacados(mi_lista)
    identificadores = mi_lista.contenidos.map(&:identificador)
    contenidos_en_listas.where(lista_id: mi_lista.id)
                        .exclude(identificador_contenido: identificadores).delete
  end
end
