require 'integration_helper'
require_relative '../../dominio/contenidos/series/serie'
require_relative '../../dominio/contenidos/series/miniserie'
require_relative '../../dominio/contenidos/series/temporada'
require_relative '../../dominio/contenidos/series/capitulo'
require_relative '../../persistencia/repositorio_series'

describe RepositorioSeries, :integration do
  let(:repositorio) { described_class.new }

  def crear_serie
    primera = Temporada.new(1, [Capitulo.new('ser-001-t1-c1', 'Capitulo 1')])
    segunda = Temporada.new(2, [Capitulo.new('ser-001-t2-c1', 'Capitulo 1')])
    Serie.new('Dark', 'ser-001', '2017', 'Misterio', [primera, segunda])
  end

  it 'guarda una serie asignandole un id y recupera temporadas y capitulos' do
    serie = crear_serie

    repositorio.save(serie)

    expect(serie.id).not_to be_nil

    recuperada = repositorio.find(serie.id)
    expect(recuperada.titulo).to eq 'Dark'
    expect(recuperada.identificador).to eq 'ser-001'
    expect(recuperada.anio).to eq 2017
    expect(recuperada.genero).to eq 'Misterio'
    expect(recuperada.temporadas.size).to eq 2
    expect(recuperada.temporadas.first.numero).to eq 1
    expect(recuperada.temporadas.first.capitulos.first.identificador).to eq 'ser-001-t1-c1'
    expect(recuperada.temporadas.first.capitulos.first.titulo).to eq 'Capitulo 1'
    expect(recuperada.temporadas.last.numero).to eq 2
  end

  it 'recupera como miniserie lo que se guardo como miniserie' do
    miniserie = Miniserie.new('Gambito de dama', 'min-001', '2020', 'Drama',
                              [Capitulo.new('min-001-t1-c1', 'Aperturas')])

    repositorio.save(miniserie)

    recuperada = repositorio.find(miniserie.id)
    expect(recuperada).to be_a Miniserie
    expect(recuperada.tipo).to eq :miniserie
    expect(recuperada.capitulos.first.identificador).to eq 'min-001-t1-c1'
  end

  it 'guarda una serie nueva con la fecha de carga que trae' do
    serie = crear_serie
    serie.cargada_el(Date.new(2026, 11, 1))

    repositorio.save(serie)

    expect(repositorio.find(serie.id).created_on).to eq Date.new(2026, 11, 1)
  end

  it 'busca una serie por su identificador' do
    repositorio.save(crear_serie)

    recuperada = repositorio.buscar_con_identificador('ser-001')

    expect(recuperada.identificador).to eq 'ser-001'
    expect(recuperada.temporadas.size).to eq 2
    expect(recuperada.temporadas.last.capitulos.first.identificador).to eq 'ser-001-t2-c1'
  end

  it 'conserva la fecha de alta de los capitulos viejos al agregar uno nuevo' do
    repositorio.save(crear_serie)
    serie = repositorio.buscar_con_identificador('ser-001')
    serie.temporadas.first.capitulos.first.cargado_el(Date.new(2020, 1, 15))
    repositorio.save(serie)

    capitulo_nuevo = Capitulo.new('ser-001-t1-c2', 'Capitulo 2')
    capitulo_nuevo.cargado_el(Date.new(2026, 11, 10))
    serie.agregar_capitulo_en_temporada(1, capitulo_nuevo)
    repositorio.save(serie)

    capitulos = repositorio.buscar_con_identificador('ser-001').temporadas.first.capitulos
    expect(capitulos.first.created_on).to eq Date.new(2020, 1, 15)
    expect(capitulos.last.created_on).to eq Date.new(2026, 11, 10)
  end

  it 'guarda un capitulo agregado a una serie ya guardada' do
    serie = crear_serie
    repositorio.save(serie)

    serie.agregar_capitulo_en_temporada(1, Capitulo.new('ser-001-t1-c2', 'Capitulo 2'))
    repositorio.save(serie)

    recuperada = repositorio.buscar_con_identificador('ser-001')
    expect(recuperada.temporadas.first.capitulos.map(&:identificador))
      .to eq %w[ser-001-t1-c1 ser-001-t1-c2]
  end

  it 'devuelve nil si no existe una serie con el identificador' do
    expect(repositorio.buscar_con_identificador('ser-inexistente')).to be_nil
  end

  it 'busca un capitulo por su identificador' do
    repositorio.save(crear_serie)

    capitulo = repositorio.buscar_capitulo_con_identificador('ser-001-t2-c1')

    expect(capitulo.identificador).to eq 'ser-001-t2-c1'
    expect(capitulo.titulo).to eq 'Capitulo 1'
  end

  it 'elimina la serie y sus capitulos' do
    serie = crear_serie
    repositorio.save(serie)

    repositorio.destroy(serie)

    expect(repositorio.buscar_con_identificador('ser-001')).to be_nil
    expect(DB[:capitulos].where(serie_id: serie.id).count).to eq 0
  end

  it 'elimina todas las series y sus capitulos' do
    serie = crear_serie
    repositorio.save(serie)

    repositorio.delete_all

    expect(repositorio.all).to be_empty
    expect(DB[:capitulos].where(serie_id: serie.id).count).to eq 0
  end
end
