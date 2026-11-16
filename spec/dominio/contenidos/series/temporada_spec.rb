require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/temporada'
require_relative '../../../../dominio/contenidos/series/capitulo'
require_relative '../../../../dominio/contenidos/series/datos_de_temporada'
require_relative '../../../../dominio/contenidos/series/datos_de_capitulo'
require_relative '../../../../dominio/errores'

describe Temporada do
  let(:cap1) { Capitulo.new('ser-001-t1-c1', 'Capitulo 1') }
  let(:temporada_1_cap) { described_class.new(1, [cap1]) }

  it 'deberia exponer su numero y sus capitulos' do
    expect(temporada_1_cap.numero).to eq 1
    expect(temporada_1_cap.capitulos).to eq [cap1]
  end

  it 'no permite crear una temporada sin numero' do
    expect { described_class.new(nil, [cap1]) }.to raise_error(CamposFaltantes)
    expect { described_class.new('', [cap1]) }.to raise_error(CamposFaltantes)
  end

  it 'no permite crear una temporada sin capitulos' do
    expect { described_class.new(1, nil) }.to raise_error(CamposFaltantes)
  end

  it 'permite crear una temporada que todavia no tiene capitulos' do
    temporada = described_class.new(2, [])

    expect(temporada.numero).to eq 2
    expect(temporada.cant_capitulos).to eq 0
  end

  it 'deberia exponer cantidad de capítulos' do
    expect(temporada_1_cap.cant_capitulos).to eq 1

    cap2 = Capitulo.new('ser-002-t1-c1-2', 'Capitulo 2')
    temp_2_caps = Temporada.new(1, [cap1, cap2])
    expect(temp_2_caps.cant_capitulos).to eq 2
  end

  it 'deberia exponer los identificadores de sus capitulos' do
    cap2 = Capitulo.new('ser-001-t1-c2', 'Capitulo 2')
    temporada = described_class.new(1, [cap1, cap2])

    expect(temporada.identificadores_de_capitulos).to eq %w[ser-001-t1-c1 ser-001-t1-c2]
  end

  it 'deberia agregar un capitulo' do
    cap2 = Capitulo.new('ser-001-t1-c2', 'Capitulo 2')

    temporada_1_cap.agregar_capitulo(cap2)

    expect(temporada_1_cap.capitulos).to eq [cap1, cap2]
  end

  it 'deberia construirse desde sus datos con sus capitulos' do
    datos_de_capitulos = [DatosDeCapitulo.new('ser-001-t1-c1', 'Secretos'),
                          DatosDeCapitulo.new('ser-001-t1-c2', 'Mentiras')]
    datos = DatosDeTemporada.new(1, datos_de_capitulos)

    temporada = described_class.desde_datos(datos)

    expect(temporada.numero).to eq 1
    expect(temporada.identificadores_de_capitulos).to eq %w[ser-001-t1-c1 ser-001-t1-c2]
  end
end
