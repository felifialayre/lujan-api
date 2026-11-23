require 'integration_helper'
require_relative '../../dominio/mi_lista/mi_lista'
require_relative '../../dominio/usuarios/usuario'
require_relative '../../dominio/contenidos/peliculas/pelicula'
require_relative '../../persistencia/repositorio_mi_lista'

describe RepositorioMiLista, :integration do
  let(:repositorio) { described_class.new }
  let(:cliente) { RepositorioUsuarios.new.save(Usuario.new('juan@test.com', 123)) }
  let(:pelicula) { Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción') }

  it 'deberia guardar mi lista de un cliente asignandole un id' do
    mi_lista = repositorio.save(MiLista.new(cliente))

    expect(mi_lista.id).not_to be_nil
  end

  it 'deberia cargar mi lista guardada de un cliente' do
    guardada = repositorio.save(MiLista.new(cliente))

    cargada = repositorio.de_cliente(cliente)

    expect(cargada.id).to eq guardada.id
    expect(cargada.cliente.id).to eq cliente.id
  end

  it 'deberia guardar los contenidos de mi lista' do
    mi_lista = repositorio.save(MiLista.new(cliente, [pelicula]))

    expect(DB[:contenidos_en_listas].where(lista_id: mi_lista.id)
      .select_map(:identificador_contenido)).to eq ['pel-001']
  end
end
