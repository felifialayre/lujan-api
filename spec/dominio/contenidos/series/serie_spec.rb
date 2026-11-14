require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/serie'
require_relative '../../../../dominio/contenidos/series/temporada'
require_relative '../../../../dominio/contenidos/series/capitulo'
require_relative '../../../../dominio/errores'

describe Serie do
  it 'deberia exponer sus datos y sus temporadas' do
    temporada = Temporada.new(1, [Capitulo.new('ser-001-t1-c1', 'Capitulo 1')])

    serie = described_class.new('Dark', 'ser-001', '2017', 'Misterio', [temporada])

    expect(serie.titulo).to eq 'Dark'
    expect(serie.identificador).to eq 'ser-001'
    expect(serie.anio).to eq 2017
    expect(serie.genero).to eq 'Misterio'
    expect(serie.temporadas).to eq [temporada]
  end

  it 'deberia saber cuantos capitulos tiene en total' do
    primera = Temporada.new(1, [Capitulo.new('ser-001-t1-c1', 'Capitulo 1'),
                                Capitulo.new('ser-001-t1-c2', 'Capitulo 2')])
    segunda = Temporada.new(2, [Capitulo.new('ser-001-t2-c1', 'Capitulo 1')])

    serie = described_class.new('Dark', 'ser-001', '2017', 'Misterio', [primera, segunda])

    expect(serie.cantidad_de_capitulos).to eq 3
  end

  describe 'clasificacion' do
    it 'no deberia ser miniserie si tiene mas de una temporada' do
      primera = Temporada.new(1, [Capitulo.new('ser-001-t1-c1', 'Capitulo 1')])
      segunda = Temporada.new(2, [Capitulo.new('ser-001-t2-c1', 'Capitulo 1')])
      serie = described_class.new('Dark', 'ser-001', '2017', 'Misterio', [primera, segunda])

      expect(serie.miniserie?).to be false
    end
  end

  describe 'validaciones de campos' do
    it 'no permite crear una serie sin titulo' do
      expect { described_class.new(nil, 'ser-001', '2017', 'Misterio', []) }
        .to raise_error(CamposFaltantes)
    end
  end

  describe 'validaciones de temporadas' do
    it 'no permite crear una serie con numeros de temporada repetidos' do
      primera = Temporada.new(1, [Capitulo.new('ser-009-t1-c1', 'Capitulo 1')])
      otra = Temporada.new(1, [Capitulo.new('ser-009-t1-c2', 'Capitulo 2')])

      expect { described_class.new('Dark', 'ser-009', '2017', 'Misterio', [primera, otra]) }
        .to raise_error(TemporadaRepetida)
    end
  end

  describe 'validaciones de capitulos' do
    it 'no permite crear una serie con identificadores de capitulo repetidos en una temporada' do
      capitulos = [Capitulo.new('cap-008-01', 'Capitulo 1'),
                   Capitulo.new('cap-008-01', 'Capitulo 2')]
      temporada = Temporada.new(1, capitulos)

      expect { described_class.new('Dark', 'ser-008', '2017', 'Misterio', [temporada]) }
        .to raise_error(CapituloRepetido)
    end
  end
end
