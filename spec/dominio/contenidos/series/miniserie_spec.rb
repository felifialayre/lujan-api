require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/miniserie'
require_relative '../../../../dominio/contenidos/series/capitulo'

describe Miniserie do
  it 'deberia armar una sola temporada con los capitulos que recibe' do
    capitulo = Capitulo.new('min-001-c1', 'Aperturas')

    miniserie = described_class.new('Gambito de dama', 'min-001', '2020', 'Drama', [capitulo])

    expect(miniserie.temporadas.size).to eq 1
    expect(miniserie.capitulos).to eq [capitulo]
  end
end
