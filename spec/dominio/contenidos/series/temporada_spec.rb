require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/temporada'
require_relative '../../../../dominio/contenidos/series/capitulo'

describe Temporada do
  it 'deberia exponer su numero y sus capitulos' do
    capitulo = Capitulo.new('ser-001-t1-c1')

    temporada = described_class.new(1, [capitulo])

    expect(temporada.numero).to eq 1
    expect(temporada.capitulos).to eq [capitulo]
  end
end
