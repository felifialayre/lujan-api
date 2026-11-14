require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/capitulo'
require_relative '../../../../dominio/errores'

describe Capitulo do
  it 'deberia exponer su identificador' do
    capitulo = described_class.new('ser-001-t1-c1')

    expect(capitulo.identificador).to eq 'ser-001-t1-c1'
  end

  it 'deberia rechazar un identificador vacio' do
    expect { described_class.new('') }.to raise_error CamposFaltantes
  end
end
