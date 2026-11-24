require 'integration_helper'
require_relative '../../dominio/mi_lista/mi_lista'
require_relative '../../dominio/visualizaciones/historial_de_visualizaciones'
require_relative '../../dominio/usuarios/usuario'
require_relative '../../dominio/contenidos/peliculas/pelicula'
require_relative '../../dominio/contenidos/series/serie'
require_relative '../../dominio/contenidos/series/temporada'
require_relative '../../dominio/contenidos/series/capitulo'
require_relative '../../persistencia/repositorio_mi_lista'

describe RepositorioMiLista, :integration do
  let(:repositorio) { described_class.new }
  let(:cliente) { RepositorioUsuarios.new.save(Usuario.new('juan@test.com', 123)) }
  let(:pelicula) do
    RepositorioPeliculas.new.save(Pelicula.new('Matrix', 'pel-001', 1999, 'Ciencia ficción'))
  end
  let(:serie) do
    temporada = Temporada.new(1, [Capitulo.new('ser-001-t1-c1', 'Capitulo 1')])
    RepositorioSeries.new.save(Serie.new('Dark', 'ser-001', '2017', 'Misterio', [temporada]))
  end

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

  it 'deberia cargar mi lista con sus peliculas' do
    repositorio.save(MiLista.new(cliente, [pelicula]))

    expect(repositorio.de_cliente(cliente).contenidos).to contain_exactly(
      having_attributes(identificador: 'pel-001', titulo: 'Matrix')
    )
  end

  it 'deberia cargar mi lista con sus series' do
    repositorio.save(MiLista.new(cliente, [serie]))

    expect(repositorio.de_cliente(cliente).contenidos).to contain_exactly(
      having_attributes(identificador: 'ser-001', titulo: 'Dark')
    )
  end

  it 'deberia cargar la lista de cada cliente con sus propios contenidos' do
    otro_cliente = RepositorioUsuarios.new.save(Usuario.new('ana@test.com', 456))
    repositorio.save(MiLista.new(otro_cliente, [serie]))
    repositorio.save(MiLista.new(cliente, [pelicula]))

    expect(repositorio.de_cliente(cliente).contenidos)
      .to contain_exactly(having_attributes(identificador: 'pel-001'))
    expect(repositorio.de_cliente(otro_cliente).contenidos)
      .to contain_exactly(having_attributes(identificador: 'ser-001'))
  end

  it 'deberia cargar una lista vacia para un cliente que nunca agrego nada' do
    mi_lista = repositorio.de_cliente(cliente)

    expect(mi_lista.cliente).to eq cliente
    expect(mi_lista.contenidos).to be_empty
  end

  it 'deberia guardar solo los contenidos agregados desde que se cargo mi lista' do
    repositorio.save(MiLista.new(cliente, [pelicula]))
    mi_lista = repositorio.de_cliente(cliente)
    mi_lista.agregar(serie, HistorialDeVisualizaciones.new([]))

    repositorio.save(mi_lista)

    expect(DB[:contenidos_en_listas].where(lista_id: mi_lista.id)
      .select_map(:identificador_contenido)).to contain_exactly('pel-001', 'ser-001')
  end

  it 'deberia conservar la fecha en que se creo mi lista al guardarla de nuevo' do
    repositorio.save(MiLista.new(cliente))
    creada_el = DB[:listas].where(usuario_id: cliente.id).get(:created_on)

    repositorio.save(repositorio.de_cliente(cliente))

    expect(creada_el).not_to be_nil
    expect(DB[:listas].where(usuario_id: cliente.id).get(:created_on)).to eq creada_el
  end

  it 'deberia borrar los contenidos sacados desde que se cargo mi lista' do
    repositorio.save(MiLista.new(cliente, [pelicula, serie]))
    mi_lista = repositorio.de_cliente(cliente)
    mi_lista.sacar('pel-001')

    repositorio.save(mi_lista)

    expect(DB[:contenidos_en_listas].where(lista_id: mi_lista.id)
      .select_map(:identificador_contenido)).to eq ['ser-001']
  end

  it 'deberia poder guardar de nuevo un contenido que se saco' do
    repositorio.save(MiLista.new(cliente, [pelicula]))
    mi_lista = repositorio.de_cliente(cliente)
    mi_lista.sacar('pel-001')
    repositorio.save(mi_lista)
    mi_lista.agregar(pelicula, HistorialDeVisualizaciones.new([]))

    repositorio.save(mi_lista)

    expect(repositorio.de_cliente(cliente).contenidos)
      .to contain_exactly(having_attributes(identificador: 'pel-001'))
  end
end
