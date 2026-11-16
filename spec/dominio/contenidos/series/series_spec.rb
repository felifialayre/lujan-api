require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/series'
require_relative '../../../../dominio/contenidos/series/serie'
require_relative '../../../../dominio/contenidos/series/temporada'
require_relative '../../../../dominio/contenidos/series/capitulo'
require_relative '../../../../persistencia/repositorio_series'

describe Series do
  let(:repositorio) { instance_double(RepositorioSeries) }
  let(:series) { described_class.new(repositorio) }
  let(:dark) do
    Serie.new('Dark', 'ser-001', '2017', 'Misterio',
              [Temporada.new(1, [Capitulo.new('ser-001-t1-c1', 'Capitulo 1')])])
  end

  it 'deberia guardar una serie' do
    allow(repositorio).to receive(:save).with(dark).and_return(dark)

    series.guardar(dark)

    expect(repositorio).to have_received(:save).with(dark)
  end

  it 'deberia buscar una serie por su identificador' do
    allow(repositorio).to receive(:buscar_con_identificador).with('ser-001').and_return(dark)

    expect(series.serie_con_identificador('ser-001')).to eq dark
  end

  it 'deberia devolver nil si no existe una serie con ese identificador' do
    allow(repositorio).to receive(:buscar_con_identificador).with('ser-999').and_return(nil)

    expect(series.serie_con_identificador('ser-999')).to be_nil
  end

  it 'deberia devolver todas las series' do
    allow(repositorio).to receive(:all).and_return([dark])

    expect(series.todas).to eq [dark]
  end
end
