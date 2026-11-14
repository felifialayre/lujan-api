require 'spec_helper'
require_relative '../../../../dominio/contenidos/series/capitulo'

describe Capitulo do
  it 'deberia exponer su identificador' do
    capitulo = described_class.new('ser-001-t1-c1')

    expect(capitulo.identificador).to eq 'ser-001-t1-c1'
  end
end
