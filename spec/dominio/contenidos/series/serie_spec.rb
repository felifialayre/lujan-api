require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/serie'
require_relative '../../../../dominio/contenidos/series/temporada'
require_relative '../../../../dominio/contenidos/series/capitulo'

describe Serie do
  it 'deberia exponer sus datos y sus temporadas' do
    temporada = Temporada.new(1, [Capitulo.new('ser-001-t1-c1')])

    serie = described_class.new(titulo: 'Dark', identificador: 'ser-001', anio: '2017',
                                genero: 'Misterio', temporadas: [temporada])

    expect(serie.titulo).to eq 'Dark'
    expect(serie.identificador).to eq 'ser-001'
    expect(serie.anio).to eq 2017
    expect(serie.genero).to eq 'Misterio'
    expect(serie.temporadas).to eq [temporada]
  end
end
