require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/capitulo'
require_relative '../../../../dominio/contenidos/series/datos_de_capitulo'
require_relative '../../../../dominio/contenidos/contenido_visualizable'
require_relative '../../../../dominio/errores'

describe Capitulo do
  it 'deberia exponer su identificador y su titulo' do
    capitulo = described_class.new('ser-001-t1-c1', 'Capitulo 1')

    expect(capitulo.identificador).to eq 'ser-001-t1-c1'
    expect(capitulo.titulo).to eq 'Capitulo 1'
  end

  it 'deberia ser un contenido visualizable' do
    expect(described_class.new('ser-001-t1-c1', 'Capitulo 1')).to be_a ContenidoVisualizable
  end

  it 'deberia rechazar un identificador vacio' do
    expect { described_class.new('', 'Capitulo 1') }.to raise_error CamposFaltantes
  end

  it 'deberia rechazar un titulo vacio' do
    expect { described_class.new('ser-001-t1-c1', '') }.to raise_error CamposFaltantes
  end

  it 'deberia construirse desde sus datos' do
    datos = DatosDeCapitulo.new('ser-001-t1-c1', 'Secretos')

    capitulo = described_class.desde_datos(datos)

    expect(capitulo.identificador).to eq 'ser-001-t1-c1'
    expect(capitulo.titulo).to eq 'Secretos'
  end
end
